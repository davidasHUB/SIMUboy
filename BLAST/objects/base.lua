---@class Base : Object  
Base=Class{}
Base.animations=nil 

--Base.sheet=IMAGES["base_spr"].anim

function Base:new(_x,_y)
    
    self.x=_x or 0
    self.y=_y or 0
    
    self.dx=0
    self.dy=0

    self.w=0
    self.h=0
    
    self.air=0
    self.flip=1

    ---@type Box
    self.box=Box(self.x,self.y,self.w,self.h)
    self.sides={
        ["up"]=false,
        ["down"]=false,
        ["left"]=false,
        ["right"]=false,
    }

    self.type="none"

    self.debug=false
    self.hide=false 
    self.dead=false 

    self.state="none"
    self.timer=0
    
    self.other_color={0.0,0.0,0.0}
    self.color={1.0,1.0,1.0}
    self.colo=self.color
    
    ---@type Animation_machine
    self.display=Animation_machine("heart")
    self.display:play("beat")

end


function Base:get_map(_map)
    local block_list_array={}
    local cx,cy=self.box:get_center()
    local xx,yy=Engine.in_tile_space(cx,cy)
    
    for ii=-2,2 do
        for i=-2,2 do 
            if _map:exist(xx+i,yy+ii) then 
                table.insert(block_list_array,Box((xx+i)*Global.block_size,(yy+ii)*Global.block_size,Global.block_size,Global.block_size))
            end 
        end
    end
    
    return block_list_array
end 

---collide with map ... duh
---@param _map MAP
---@param _dx number
---@param _dy number
function Base:map_collide(_map,_dx,_dy)
    local list=self:get_map(_map)
    self.box:update(self)
    Engine.map_collide(self,list,_dx,_dy)
end 

---to something be fun this something needs a function 
---@param delta number
---@param _map table
function Base:fun(delta,_map)
end 

function Base:test_for_col(other)
   return self.box:collide(other)
end 

---well... physics
---@param delta number
---@param _map MAP
function Base:physics(delta,_map)
    local dir_x=self.dx*delta
    self.x=self.x+dir_x
    self:map_collide(_map,dir_x,0)
    local dir_y=self.dy*delta
    self.y=self.y+dir_y
    self:map_collide(_map,0,dir_y)
    Engine.sides_resolve(self)
    Behavior.limit(self,_map)
end 

function Base:update(_map,delta)
    self:fun(delta,_map)
    Engine.reset_sides(self)
    self:physics(delta,_map)
    self.display:update(delta)
end 

--- dead state
function Base:die()
end


---draw a custom draw to the given object
---@param _x number
---@param _y number
function Base:custom_draw(_x,_y)
end 

function Base:draw(_cam)
    local _x,_y=_cam:in_world(self.x,self.y)
   
    self.display:draw(_x,_y,self.flip)

    if self.debug then 
        love.graphics.setColor(self.colo)
		-- the draw box "line" function is offcenter by on pixel  
        love.graphics.rectangle("line",(_x-1),_y,self.box.w,self.box.h)
        love.graphics.setColor(1.0,1.0,1.0)
    end 
    self:custom_draw(_x,_y)
end



function Base:draw_shadow(_cam)
    local _x,_y=_cam:in_world(self.x,self.y)
    love.graphics.setColor(0,0,0,1)
	self.display:draw(_x+Global.shadow_offset,_y+Global.shadow_offset,self.flip)
    love.graphics.setColor(1,1,1,1)
end
