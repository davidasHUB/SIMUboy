
echo "[GENERATING-THE-ATLAS]"
if set -q VIRTUAL_ENV
    python packer.py resources -p 2 -a external/atlas.png -s serial.lua
else
    echo "[ERR]: No venv found :("
end 