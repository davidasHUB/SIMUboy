---@class Enemy:Base
Enemy=Base:extend()

OBJ_TYPES:add_obj("enemy",Enemy)

function Enemy:new(_x,_y)
    Enemy.super.new(self,_x,_y)
    self.w=16
    self.h=16
    
    self.state="wait"
    self.type="enemy"
    self.timer=0
    self.dead=false
    self.dx=choose({-1,1})*20
    self.dy=Global.gravity
    
    ---@type Box
    self.box=Box(self.x,self.y,self.w,self.h)
    
    self.color={0.0,1.0,0.0}
    self.colo=self.color
   
end

function Enemy:die()
	self.state="dead"
	self.debug=true 
	self.display:stop()
	self.color={1.0,0.0,0.0}
	self.dx=0
	self.dy=0
end 


---update enemy
---@param delta number
---@param _map MAP
function Enemy:fun(delta,_map)
    
    --[[
    if self.sides["down"] then 
        self.dy=-choose({100,300,200})
    else 
        self.dy=math.min(500,self.dy+Global.gravity*delta)
    end 
    ]]--
	
	if self.state=="dead" then
		return 
	end
	
    
    if self.state=="wait" then 
        self.timer=self.timer-delta

        if self.timer<0 then 
            self.timer=rnd(4,5)
            self.state="walk"
            self.dx=choose({-20,20})
        end 

    elseif self.state=="walk" then
        self.timer=self.timer-delta
        if self.timer<0 then 
            self.timer=rnd(1,3)
            self.state="wait"
            self.dx=0
        end 
    end

    local cx,cy=self.box:get_center()
    local tx,ty=Engine.in_tile_space(cx,cy)

    if not _map:exist(tx+sign(self.dx),ty+1) then 
        self.dx=-self.dx
    end 


    if self.sides["left"] then 
        self.dx=50
    elseif self.sides["right"] then 
        self.dx=-50
    end 

end
