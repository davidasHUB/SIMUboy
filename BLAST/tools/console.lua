local CONSOLE={}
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

---execute the command 
---@param _string string
function CONSOLE:parse(_string)
    ---@type string[]
    local list={}

    for i in string.gmatch(_string,"%S+") do
        add(list,i)
    end

    if #list>1 then
        local fun_name=list[1]
        self.functions[fun_name](list[2])
    end
end

return CONSOLE