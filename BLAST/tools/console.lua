---@class CONSOLE
local CONSOLE = {}

local color_poison_green = { 64, 253, 20 }

local TYPE_ERROR = {
    LOW_ARGS = "expected more args"
}


CONSOLE.text = ""
---@type nil|integer
CONSOLE.selection = nil
CONSOLE.blink = 0
CONSOLE.index = 1
CONSOLE.stack = {}
CONSOLE.functions = {
    ---save map file from level editor
    ---@param _args string[]
    ["save"] = function(_args)
        if #_args == 0 then
            if STATE_MANAGER.current_state.name ~= "editor" then
                CONSOLE:catch_error(TYPE_ERROR.LOW_ARGS)
            else
                local name = EDITOR.map.name
                local str = EDITOR.map:write_map()
                local file_path = "map_files/" ..name.. ".lua"
                local f = FILE_WRITER:open(file_path)
                f:write(str)
                f:close()
                
            end
            return 
        end


        local str = EDITOR.map:write_map()
        local file_path = "map_files/" .. _args[1] .. ".lua"

        local f = FILE_WRITER:open(file_path)
        f:write(str)
        f:close()
    end,

    ---load map file
    ---@param _args string[]
    ["load"] = function(_args)
        if #_args == 0 then
            CONSOLE:catch_error(TYPE_ERROR.LOW_ARGS)
            return
        end
        
        GAME.map:load_a_map_module(_args[1])
        GAME:init()
        STATE_MANAGER.cmd_active = false
        CONSOLE:all_clear()
        STATE_MANAGER:push_state(GAME)
    end,
    ---print to the cmd
    ---@param _args string[]
    ["print"] = function(_args)
        if #_args == 0 then
            CONSOLE:catch_error(TYPE_ERROR.LOW_ARGS)
            return
        end

        print(table.concat(_args, " "))
    end,

    ---load and a map file
    ---@param _args string[]
    ["edit"] = function(_args)
        if #_args == 0 then
            CONSOLE:catch_error(TYPE_ERROR.LOW_ARGS)
            return
        end
        STATE_MANAGER.cmd_active = false
        EDITOR:force_map_load(_args[1])
        STATE_MANAGER:push_state(EDITOR)
    end


}

function CONSOLE:all_clear()
    self.text = ""
    self.index = #self.text
    self.selection = nil
end

function CONSOLE:catch_error(_type)
    add(self.stack, "[error]:" .. _type)
end

function CONSOLE:blink(dt)
    self.blink = self.blink + dt
    if self.blink > 0.53 then
        self.blink = 0
    end
end

---execute the command
function CONSOLE:parse()
    ---@type string[]
    local args = {}
    local cmd_name = ""

    for i in string.gmatch(self.text, "%S+") do
        if cmd_name == "" then
            cmd_name = i
        else
            add(args, i)
        end
    end

    if self.functions[cmd_name] then
        self.functions[cmd_name](args)
    end
    self:all_clear()
end

---draw a line in the console interface
---@param _text string
---@param _y number
function CONSOLE:draw_console_line(_text, _y)
    love.graphics.setColor({ 0.0, 0.0, 0.0 })
    love.graphics.rectangle("fill", 0, 0, Global.screen.limit_x, 12)
    love.graphics.setColor({ 1.0, 1.0, 1.0 })
    TEXT:print(_text, 0, _y)
    love.graphics.setColor(color_poison_green)

    local cursor_x = TEXT.normal_font:getWidth(self.text:sub(1, self.index))
    love.graphics.rectangle("fill", cursor_x, 0, 1, 12)


    love.graphics.setColor({ 1.0, 1.0, 1.0 })
end

---return the range based on index and selection if not nil
---@param obj CONSOLE
local function section_range(obj)
    if obj.selection == nil then return end
    local a, b = obj.selection, obj.index
    if a > b then
        a, b = b, a
    end
    return a, b
end

---delected selection buffer
---@param obj CONSOLE
---@return boolean
local function delete_selection(obj)
    local a, b = section_range(obj)
    if not a or a == b then return false end
    obj.index = a
    obj.selection = nil
    return true
end

---receive text input
---@param text string
function CONSOLE:text_input(text)
    local byte = text:byte(1)
    if not byte or byte < 32 or byte > 126 then return end
    delete_selection(self)
    self.text = self.text:sub(1, self.index) .. text .. self.text:sub(self.index + 1)
    self.index = self.index + #text
    self.blink = 0
end

---move cursor pointer
---@param _key string
function CONSOLE:move_cursor(_key)
    --local crtl = love.keyboard.isDown("lctrl", "rctrl")
    local shift = love.keyboard.isDown("lshift", "rshift")
    --self.blink = 0

    if _key == "left" then
        if shift then
            self.selection = (self.selection == nil) and self.index or self.selection
            self.index = clamp(self.index - 1, 0, #self.text)
        else
            local a, b = section_range(self)
            if a and a ~= b then
                self.index = a
                self.selection = nil
            else
                self.selection = nil
                self.index = clamp(self.index - 1, 0, #self.text)
            end
        end
    elseif _key == "right" then
        if shift then
            self.selection = (self.selection == nil) and self.index or self.selection
            self.index = clamp(self.index + 1, 0, #self.text)
        else
            local a, b = section_range(self)
            if a and a ~= b then
                self.index = b
                self.selection = nil
            else
                self.selection = nil
                self.index = clamp(self.index + 1, 0, #self.text)
            end
        end
    elseif _key == "backspace" then
        if not delete_selection(self) then
            if self.index > 0 then
                self.text = self.text:sub(1, self.index - 1) .. self.text:sub(self.index + 1)
                self.index = self.index - 1
            end
        end
    elseif _key == "return" then
        CONSOLE:parse()
    end
end

function CONSOLE:draw()
    self:draw_console_line(self.text, 0)
end

---add a char
---@param _stri string
function CONSOLE:write_text(_stri)
    self.text = self.text .. _stri
end

return CONSOLE
