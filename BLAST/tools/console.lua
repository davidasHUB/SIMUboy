local CONSOLE={}

local TYPE_ERROR={
    LOW_ARGS="expected more args"
}


CONSOLE.text=""
CONSOLE.blink=0
CONSOLE.index=1
CONSOLE.stack={}
CONSOLE.functions={
    ---save map file from level editor
    ---@param _args string[]
    ["save"]=function(_args)

        if #_args==0 then
            CONSOLE:catch_error(TYPE_ERROR.LOW_ARGS)
            return
        end

        local str=Level_Editor_Class.map:write_map()
        local f=FILE_WRITER:open("map_files/".._args[1]..".lua")
        f:write(str)
        f:close()
    end,

    ---load map file
    ---@param _args string[]
    ["load"]=function(_args)
        
        if #_args==0 then
            CONSOLE:catch_error(TYPE_ERROR.LOW_ARGS)
            return
        end

        Game_Class.map:load_a_map_module("map_files/".._args[1])
        STATE_MANAGER:push_state(Game_Class)
    end
}

function CONSOLE:catch_error(_type)
    add(self.stack,"[error]:".._type)
end

function CONSOLE:blink(dt)
    self.blink=self.blink+dt
    if self.blink> 0.53 then
        self.blink=0
    end
end

---execute the command 
function CONSOLE:parse()
    ---@type string[]
    local args={}
    local cmd_name=""
    
    for i in string.gmatch(self.text,"%S+") do
        if cmd_name=="" then
            cmd_name=i
        else
            add(args,i)
        end
    end

    if self.functions[cmd_name] then
        self.functions[cmd_name](args)
    end

    self.text=""
end

---draw a line in the console interface
---@param _text string
---@param _y number
function CONSOLE:draw_console_line(_text,_y)
    love.graphics.setColor({0.0,0.0,0.0})
    love.graphics.rectangle("fill",0,0,Global.screen.limit_x,12)
    love.graphics.setColor({1.0,1.0,1.0})
    TEXT:print(_text,0,_y)
end

---receive text input 
---@param text string
function CONSOLE:text_input(text)
    local byte=text:byte(1)
    if not byte or byte<32 or byte>126 then return end 
    self.text=self.text..text

end

---move cursor pointer
---@param _key string
function CONSOLE:move_cursor(_key)

end

function CONSOLE:draw()
    self:draw_console_line(self.text,0)
end

---add a char
---@param _stri string
function CONSOLE:write_text(_stri)
    self.text=self.text.._stri
end

return CONSOLE