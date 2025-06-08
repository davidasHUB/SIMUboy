---@class PLAYER : Base
PLAYER=Base:extend()





--- init PLAYERayer method 
---@param _x number
---@param _y number 
function PLAYER:new(_x,_y)
    PLAYER.super.new(self,_x,_y)
    
	
    self.type="player"
    self.w=16
    self.h=19
	

    self.box=Box(self.x,self.y,self.w,self.h)
    
    
    --self.debug=true
    self.max_spd=150
    self.acceleration=550
    self.currect_acc=self.acceleration
    
    self.jump_force=-300
    self.jumped=false
    self.bounce=false 

    self.air_fric=300
    self.fric=500
    self.currect_fric=self.fric

    self.flip=1
   
    self.color={1.0,0.0,0.0,1.0}
    self.colo=self.color
    
    --self.display:play("idle")
    self.anim_spd=1
    
    self.air=0
    self.coyote=0.0
    self.buffer=0.0 
	self.state="alive"
    
    self.coyote_max=0.10
    self.buffer_max=0.2
	self.display=Animation_machine("player")
	self.display:play("idle")
	self.score_timer=0
    
end 


function PLAYER:reset_player()
    
    self.dx=0
    self.dy=0
	
	self.score_timer=0
    
	self.state="alive"
    self.display:play("idle")
    self.jumped=false
    self.bounce=false 
    self.anim_spd=1
    
    self.flip=1
    self.air=0
    self.coyote=0.0
    self.buffer=0.0 
  
end



function PLAYER:animation_change()
   
    if Behavior.in_air(self) and self.jumped then 
        self.display:play("jump")
    elseif Behavior.in_air(self) and not self.jumped then
        self.display:play("fall")
    elseif Behavior.is_walking(self) then
        self.display:play("walk")
    else
        self.display:play("idle")
    end 

end 

function PLAYER:can_reset()
	return self.display.last_frame and self.display:get_animation_name()=="death"
end 


function PLAYER:die()
	self.display:play("death")
	self.state="death"
end


function PLAYER:fun(delta,input)
   
  
    self.buffer=max(-10,self.buffer-delta)
    self.coyote=max(-10,self.coyote-delta) 
    
    local dir_x=bool_to_num(input:btn("right"))-bool_to_num(input:btn("left"))

    if dir_x<0 then 
        --self.flip=-1    
        self.dx=math.max(-self.max_spd,self.dx-self.currect_acc*delta)
    elseif dir_x>0 then 
        --self.flip=1
        self.dx=math.min(self.max_spd,self.dx+self.currect_acc*delta)
    elseif self.dx>0 then 
        self.dx=math.max(0,self.dx-self.currect_fric*delta)
    elseif self.dx<0 then 
        self.dx=math.min(0,self.dx+self.currect_fric*delta)
    end 
	
	if self.state=="alive" then 
		if dir_x<0 then 
			self.flip=-1    
		elseif dir_x>0 then
			self.flip=1
		end 
		
	end 
	

    if (self.buffer>0 and self.coyote>0) and not self.jumped then 
        self.dy=self.jump_force
        self.jumped=true 
        self.sides["down"]=false 
        self.coyote=0
        self.buffer=0
    end 
    
    
    self.air=math.min(1.0,self.air+delta)

    if self.sides["down"] then 
        self.jumped=false
        self.bounce=false 
        self.air=0
    else
        self.dy=math.min(500,self.dy+Global.gravity*delta)
    end
 
    if Behavior.in_ground(self) then 
        self.coyote=self.coyote_max
    end 

end 

function PLAYER:jump()
    self.buffer=self.buffer_max
   
end

function PLAYER:negate_jump_and_bounce()
    self.dy=-300
    self.jumped=false
    self.bounce=true 
end 


function PLAYER:custom_draw(_x,_y)
	--self.display:draw(_x,_y,self.flip)
end


function PLAYER:jumped_relesead()
    
    if self.bounce and not self.jumped then 
        return 
    end
   
    if self.dy<0 and self.jumped then 
        self.dy=self.dy*0.5
    end 
    
end

function PLAYER:update(input,_map,delta)
    
	
	if self.state=="alive" then 
		Engine.reset_sides(self)
		self:animation_change()
		self:physics(delta,_map)
	end 
	self:fun(delta,input)		
	
	self.display:update(delta)
end
