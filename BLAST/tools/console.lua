local CONSOLE={}
CONSOLE.functions={}


function CONSOLE:init()
    
end

---hook a new function 
---@param name string
---@param fun function
function CONSOLE:hook(name,fun)
    self.functions[name]=fun
end

---execute the command 
---@param _string string
function CONSOLE:parse(_string)
    local list=split(_string," ",false)
    local base=list[1]
end

return CONSOLE