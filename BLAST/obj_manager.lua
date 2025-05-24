local OBJ_MAIN={}

---add obj to list 
---@param _name string
---@param _obj table
function OBJ_MAIN:add_obj(_name,_obj)
    self[_name]=_obj
end

---get obj by name
---@param _name string
---@return table|nil
function OBJ_MAIN:get_obj(_name)
    return self[_name]
end

return OBJ_MAIN