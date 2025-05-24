Engine={}

---collide with thw block_list of the maps
---@param obj Base
---@param block_list table
---@param _dx number
---@param _dy number
function Engine.map_collide(obj,block_list,_dx,_dy)
    for i=1,#block_list do 
        if obj.box:collide(block_list[i]) then
            
            if _dy>0 then 
                obj.box.y=flr(block_list[i].y-obj.h)
                obj.sides["down"]=true
            elseif _dy<0 then 
                obj.box.y=flr(block_list[i].y+block_list[i].h)
                obj.sides["up"]=true
            end 

            if _dx>0 then 
                obj.box.x=flr(block_list[i].x-obj.w)
                obj.sides["right"]=true
            elseif _dx<0 then 
                obj.box.x=flr(block_list[i].x+block_list[i].w)
                obj.sides["left"]=true
            end 

            if obj.y~=obj.box.y and _dy~=0 then 
                obj.y=obj.box.y
            end 

            if obj.x~=obj.box.x and _dx~=0 then 
                obj.x=obj.box.x
            end 

            break
        end

    end
end 

---reset the sides to the defalt value false to use in collision interations
---@param obj Base
function Engine.reset_sides(obj)
    obj.sides={
        ["up"]=false,
        ["down"]=false,
        ["left"]=false,
        ["right"]=false,
    }
end

---if is colliding so stop the velocity in the respect axis
---@param obj Base
function Engine.sides_resolve(obj)
    if obj.sides["up"] or obj.sides["down"] then 
        obj.dy=0
    end 
    if obj.sides["left"] or obj.sides["right"] then 
        obj.dx=0
    end 
end

---convert to tile space
---@param _x number
---@param _y number
---@return integer
---@return integer
function Engine.in_tile_space(_x,_y)
    return flr(_x/Global.block_size),flr(_y/Global.block_size)
end