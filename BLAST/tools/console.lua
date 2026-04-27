local CONSOLE={}
CONSOLE.text=""
CONSOLE.blink=0
CONSOLE.index=1
CONSOLE.stack={}
CONSOLE.functions={
    ---save map file from level editor
    ---@param _arg string
    ["save"]=function(_arg)
        local str=Level_Editor_Class.map:write_map()
        local f=FILE_WRITER:open("map_files/".._arg..".lua")
        f:write(str)
        f:close()
    end,

    ---load map file
    ---@param _arg string
    ["load"]=function(_arg)
        Game_Class.map:load_a_map_module("map_files/".._arg)
        STATE_MANAGER:push_state(Game_Class)
    end
}


function CONSOLE:blink(dt)
    self.blink=self.blink+dt
    if self.blink> 0.53 then
        self.blink=0
    end
end

---execute the command 
function CONSOLE:parse()
    ---@type string[]
    local list={}

    for i in string.gmatch(self.text,"%S+") do
        add(list,i)
    end

    if #list>1 then
        local fun_name=list[1]
        self.functions[fun_name](list[2])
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

function CONSOLE:text_input()
    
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