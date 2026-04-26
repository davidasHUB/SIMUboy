

---@class Display
Display=Class{}
--- new display
---@param _name string
function Display:new(_name)
	self.name=_name
end

---draw a static image
---@param _x number
---@param _y number
---@param flip integer
function Display:draw(_x,_y,flip)
	ATLAS:draw_quad(self.name,_x,_y,flip)
end


---@class Frame_picker
Frame_picker=Class{}

--- make a new frame_picker instance 
---@param _name string
function Frame_picker:new(_name)
	self.name=_name
    self.frame=1
end


function Frame_picker:next_frame()
    self:set_frame(self.frame+1)
end

function Frame_picker:back_frame()
    self:set_frame(self.frame-1)
end

function Frame_picker:set_frame(_frame)
    
    self.frame=_frame 
	local sub_len=ATLAS:sub_image_len(self.name)
    if _frame<1 then 
        self.frame=1
    elseif _frame>sub_len then 
        self.frame=sub_len
    end 

end

function Frame_picker:draw(_x,_y,flip)
    ATLAS:draw_quad_frame(self.name,self.frame,_x,_y,flip)
end

---@class Animation_machine 
Animation_machine=Class{}

---new animation machine obj
---@param _name string
function Animation_machine:new(_name)

	self.name=_name
    self.animation_obj=ANIM_DATA[self.name]
	self.sub_image_name=self.animation_obj.name
    self.current_animation={}
    self.current_animation_name=""
    self.timer=1
    self.spd=100
	self.off=self.animation_obj.off or {0,0}
    self.loop=true 
    self.playing=false
	self.last_frame=false
end 

function Animation_machine:get_animation_name()
	return self.current_animation_name
end 


function Animation_machine:play(animation)
    
	if self.animation_obj.animations[animation] then 
        if not self:current_animation_is(animation) then 
			local anim=self.animation_obj.animations[animation]
            self.timer=1
            self.current_animation=anim.frames
            self.spd=anim.speed or 100
            self.current_animation_name=animation
            self.loop=anim.loop
            self.playing=true 
			self.last_frame=false
        end 
    end
	
end 

function Animation_machine:stop()
    self.playing=false
end

function Animation_machine:current_animation_is(animation)
    if animation==self.current_animation_name then 
        return true 
    end 
    return false
end

function Animation_machine:overide_speed(spd)
    self.spd=spd
end


function Animation_machine:resume()
    self.playing=true
end

function Animation_machine:toggle()
    self.playing=not self.playing
end 

---@param delta number
function Animation_machine:update(delta)
    if self.playing then 
        self.timer=self.timer+(self.spd*delta)
        if flr(self.timer)>#self.current_animation then 
			self.last_frame=true 
            if self.loop then  
                self.timer=1
            else
                self.timer=#self.current_animation
                self.playing=false
            end 
        end 
    end 
end 


---
---@param _x number
---@param _y number
---@param flip number
function Animation_machine:draw(_x,_y,flip)
	ATLAS:draw_quad_frame(self.sub_image_name,self.current_animation[flr(self.timer)],_x-self.off[1],_y-self.off[2],flip)
end 



