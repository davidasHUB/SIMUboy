---@class OBJ_SPACE
local OBJ_SPACE={}

---@type table<Base>
OBJ_SPACE.objects={}

---@type table
OBJ_SPACE.SPAWNERS={}


---@type table<Base>
OBJ_SPACE.draw_objects={}

---@type table<Base>
OBJ_SPACE.bullets={}

---@type table<Base>
OBJ_SPACE.draw_bullets={}

---add object to space 
---@param _obj Base
function OBJ_SPACE:add_object(_obj)
    add(self.objects,_obj)
    return _obj
end





---add bullet to space 
---@param _bul Base
function OBJ_SPACE:add_bullet(_bul)
    add(self.bullets,_bul)
end

---@param _obj Base
---@param _camera_box Box
function OBJ_SPACE:add_to_draw_obj(_obj,_camera_box)
    local shadow_plus_box=Box(_obj.x,_obj.y,_obj.w+Global.shadow_offset,_obj.h+Global.shadow_offset)
    if _camera_box:collide(shadow_plus_box) then 
        add(self.draw_objects,_obj)
    end
    
end

---@param _obj Base
---@param _camera_box Box
function OBJ_SPACE:add_to_draw_bullet(_obj,_camera_box)

    if _camera_box:collide(_obj.box) then
        add(self.draw_bullets,_obj)
    end
end

---draw objects....
---duh
---@param _cam {x:number,y:number}
function OBJ_SPACE:draw(_cam)

    for i=1,#self.draw_objects do 
        self.draw_objects[i]:draw(_cam)
    end 

    for i=1,#self.draw_bullets do 
        self.draw_bullets[i]:draw(_cam)
    end
	
	
        
end


---draw objects shadow ....
---faker 
---@param _cam {x:number,y:number}
function OBJ_SPACE:draw_shadows(_cam)

    for i=1,#self.draw_objects do 
        self.draw_objects[i]:draw_shadow(_cam)
    end 

    for i=1,#self.draw_bullets do 
        self.draw_bullets[i]:draw_shadow(_cam)
    end 
        
end


function OBJ_SPACE:update_particles()

end


function OBJ_SPACE:jump_if_alive(v,player)
	if v.state=="dead" then
		return 
	end
	
	player:negate_jump_and_bounce()
	v:die()
	UI:show_score(player.x,player.y)
	
end


function OBJ_SPACE:kill_player_if_alive(v,player)
	if v.state=="dead" then
		return 
	end
	
	player:die()
end


---@param camera_box Box
---@param _map MAP
---@param delta number
---@param player PLAYER
function OBJ_SPACE:update(camera_box,_map,delta,player)
    
	local alive_list={}
	
    self.draw_objects={}
    player.bounce=false
    for k,v in ipairs(self.objects) do 
        v:update(_map,delta)
        self:add_to_draw_obj(v,camera_box)
        local col=player:test_for_col(v.box)
        if col and v.type=="enemy" then   
            
			
			
			if Behavior.in_air(player) and player.state=="alive" then 
				self:jump_if_alive(v,player)
				
			else
				self:kill_player_if_alive(v,player)
            end
			

			
        elseif col and v.type=="item" then
            v.dead=true  
        end
        if not v.dead then 
            add(alive_list,v)
        end
    end

	
	self.objects=alive_list
	alive_list={}

    self.draw_bullets={}
    for k,v in ipairs(self.bullets) do 
        v:update(_map,delta)
        self:add_to_draw_bullet(v,camera_box)
        if not v.dead then 
            add(alive_list,v)
        end
    end 

	self.bullets=alive_list

end

function OBJ_SPACE:spawn_machine(obj_name,spawn_func)
    self.SPAWNERS[obj_name]=spawn_func
end

function OBJ_SPACE:clear()
    self.objects={}
    self.bullets={}
    self.draw_objects={}
    self.draw_bullets={}
end

return OBJ_SPACE

