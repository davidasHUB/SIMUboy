Behavior={}


local MinTimeOnGround=0.06


---sides difine...
---@param other Base
function Behavior.sides(other)
    
    if other.sides["up"]then 
        other.dy=math.abs(other.dy)
    end 
    
    if other.sides["down"]then 
        other.dy=-math.abs(other.dy)
    end 

    if other.sides["left"]then 
        other.dx=math.abs(other.dx)
    end 
    
    if other.sides["right"]then 
        other.dx=-math.abs(other.dx)
    end 
    
end 

---limit camera
---@param other table
---@param _map MAP
function Behavior.limit(other,_map)
	other.x=math.max(0,other.x)
	other.x=math.min((_map.limit_x-1)*Global.block_size,other.x)

	other.y=math.max(0,other.y)
	other.y=math.min((_map.limit_y-1)*Global.block_size,other.y)
end
---collide with the map
---@param other {collide:function}
---@param list table
---@return boolean
function Behavior.map_collide(other,list)
    
    for i=1,#list do 
        if other:collide(list[i]) then
            return true 
        end
    end 

    return false
end

---is the object on the ground ?
---@param obj Base
---@return boolean
function Behavior.in_ground(obj)
    return obj.air<=MinTimeOnGround
end

---is the object on the air ?
---@param obj Base
---@return boolean
function Behavior.in_air(obj)
    return obj.air>MinTimeOnGround
end

---is the object walking ?
---@param obj Base
---@return boolean
function Behavior.is_walking(obj)
    return flr(obj.dx)~=0
end

