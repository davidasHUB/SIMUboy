from __future__ import annotations

import argparse
import re
from dataclasses import dataclass
from pathlib import Path

from PIL import Image

IMAGE_EXTS = {".png", ".jpg", ".jpeg"}


class _Node:
    __slots__ = ("x", "y", "w", "h", "used", "right", "down")

    def __init__(self, x, y, w, h):
        self.x, self.y, self.w, self.h = x, y, w, h
        self.used = False
        self.right: _Node | None = None
        self.down: _Node | None = None


def _find_node(root: _Node, w: int, h: int) -> _Node | None:
    stack = [root]
    while stack:
        node = stack.pop()
        if node.used:
            stack.append(node.down)
            stack.append(node.right)
        elif w <= node.w and h <= node.h:
            return node
    return None


def _split_node(node: _Node, w: int, h: int) -> None:
    node.used = True
    node.right = _Node(node.x + w, node.y, node.w - w, h)
    node.down = _Node(node.x, node.y + h, node.w, node.h - h)


def _grow_right(node: _Node, w: int, h: int) -> _Node:
    grown = _Node(node.x, node.y, node.w + w, node.h)
    grown.used = True
    grown.down = node
    grown.right = _Node(node.x + node.w, node.y, w, node.h)
    return grown


def _grow_down(node: _Node, w: int, h: int) -> _Node:
    grown = _Node(node.x, node.y, node.w, node.h + h)
    grown.used = True
    grown.down = _Node(node.x, node.y + node.h, node.w, h)
    grown.right = node
    return grown


def _grow_node(node: _Node, w: int, h: int) -> _Node:
    can_right = h <= node.h
    can_down = w <= node.w
    if can_right and node.h >= node.w + w:
        return _grow_right(node, w, h)
    if can_down and node.w >= node.h + h:
        return _grow_down(node, w, h)
    if can_right:
        return _grow_right(node, w, h)
    if can_down:
        return _grow_down(node, w, h)
    raise RuntimeError("nao foi possivel expandir o atlas")



_TRAILING_NUMBER = re.compile(r"^(.*\D)(\d+)$")


def _lua_str(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


@dataclass
class Block:
    image: Image.Image
    w: int
    h: int
    x: int = 0
    y: int = 0


class Packer:
    def __init__(self, padding: int = 0) -> None:
        if padding < 0:
            raise ValueError("padding nao pode ser negativo")
        self.padding = int(padding)
        self.blocks: list[Block] = []
        self.dictionary: dict[str, Block] = {}
        self.atlas: Image.Image | None = None

    def add(self, image: Image.Image, tag: str | None = None) -> None:
        if tag is not None and tag in self.dictionary:
            raise ValueError(f"tag duplicada: {tag!r}")
        image = image.convert("RGBA")
        block = Block(image=image, w=image.width, h=image.height)
        self.blocks.append(block)
        if tag is not None:
            self.dictionary[tag] = block

    def add_file(self, path: str | Path, tag: str | None = None) -> None:
        path = Path(path)
        with Image.open(path) as im:
            self.add(im, tag if tag is not None else path.stem)

    def add_folder(self, folder: str | Path) -> None:
        for f in sorted(Path(folder).iterdir()):
            if f.suffix.lower() in IMAGE_EXTS:
                self.add_file(f)

    def gen_atlas(self) -> Image.Image:
        if not self.blocks:
            raise ValueError("[ERR]: missing imagens")

        pad = self.padding
        self.blocks.sort(key=lambda b: min(b.w, b.h), reverse=True)

        root = _Node(0, 0, self.blocks[0].w + pad, self.blocks[0].h + pad)
        for block in self.blocks:
            pw, ph = block.w + pad, block.h + pad
            node = _find_node(root, pw, ph)
            if node is None:
                root = _grow_node(root, pw, ph)
                node = _find_node(root, pw, ph)
            _split_node(node, pw, ph)
            block.x, block.y = node.x, node.y

        atlas = Image.new("RGBA", (root.w - pad, root.h - pad), (0, 0, 0, 0))
        for block in self.blocks:
            atlas.paste(block.image, (block.x, block.y))
        self.atlas = atlas
        return atlas

    def get_block(self, tag: str) -> Block:
        try:
            return self.dictionary[tag]
        except KeyError:
            raise KeyError(f"tag invalida: {tag!r}") from None

    def get_rect(self, tag: str) -> tuple[int, int, int, int]:
        b = self.get_block(tag)
        return b.x, b.y, b.w, b.h

    def serialize(self) -> str:
        if self.atlas is None:
            raise RuntimeError("[ERR]: gen atlas before the serial")

        singles: dict[str, Block] = {}
        groups: dict[str, list[tuple[int, str, Block]]] = {}

        for tag, block in self.dictionary.items():
            m = _TRAILING_NUMBER.match(tag)
            if m:
                groups.setdefault(m.group(1), []).append((int(m.group(2)), tag, block))
            else:
                singles[tag] = block

        def rect(tag, b):
            return f'\t["{_lua_str(tag)}"] = {{ x = {b.x}, y = {b.y}, w = {b.w}, h = {b.h}  }},\n'

        def frame(tag, n, b):
            return (f'\t\t{{ frame_name = "{_lua_str(tag)}", number = {n} , '
                    f'x = {b.x}, y = {b.y}, w = {b.w}, h = {b.h} }},\n')

        out = "return {\n"
        for base in sorted(set(singles) | set(groups)):
            if base in singles and base in groups:
                raise ValueError(
                    f"[ERR]-> name conflict {base!r} exits alone but with a animation base")
            

            if base in singles:
                out += rect(base, singles[base])
                continue

            frames = sorted(groups[base], key=lambda t: (t[0], t[1]))
            run = 0
            while run < len(frames) and frames[run][0] == run + 1:
                run += 1

            if run >= 2:
                out += f'\t["{_lua_str(base)}"] = {{\n'
                for n, tag, b in frames[:run]:
                    out += frame(tag, n, b)
                out += "\t},\n"
                rest = frames[run:]
            else:
                rest = frames

            for _, tag, b in rest:
                out += rect(tag, b)

        return out + "}"

    def save_atlas(self, path: str | Path) -> None:
        if self.atlas is None:
            raise RuntimeError("gere o atlas antes de salvar")
        path = Path(path)
        path.parent.mkdir(parents=True, exist_ok=True)
        self.atlas.save(path)

    def save_serial(self, path: str | Path) -> None:
        path = Path(path)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(self.serialize(), encoding="utf-8", newline="\n")


def pack_folder(folder, atlas_path="atlas.png", serial_path="serial.lua",
                padding: int = 0) -> Packer:
    p = Packer(padding)
    p.add_folder(folder)
    p.gen_atlas()
    p.save_atlas(atlas_path)
    p.save_serial(serial_path)
    return p


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description="Gera atlas + posicoes em Lua")
    ap.add_argument("folder", help="pasta com as imagens")
    ap.add_argument("-a", "--atlas", default="atlas.png")
    ap.add_argument("-s", "--serial", default="serial.lua")
    ap.add_argument("-p", "--padding", type=int, default=0, help="pixels entre sprites")
    args = ap.parse_args()

    packed = pack_folder(args.folder, args.atlas, args.serial, args.padding)
    print(f"{len(packed.blocks)} imagens -> {packed.atlas.size[0]}x{packed.atlas.size[1]}")
