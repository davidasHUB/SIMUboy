
---@class Box 
Box=Class{}

function Box:new(_x,_y,_w,_h)
    self.x=math.floor(_x)
    self.y=math.floor(_y)
    
    self.w=_w
    self.h=_h

    self.half_w=math.floor(_w/2)
    self.half_h=math.floor(_h/2)
    
end 

function Box:update(other)
    self.x,self.y=math.floor(other.x),math.floor(other.y)
end

---return the center of the box 
---@return integer
---@return integer
function Box:get_center()
    return math.floor(self.x+self.half_w),math.floor(self.y+self.half_h)
end 
---collide with a box 
---@param other Box 
---@return boolean
function Box:collide(other)
    return not(
    (self.x>other.x+other.w-1) or 
    (other.x>self.x+self.w-1)  or 
    (self.y>other.y+other.h-1) or 
    (other.y>self.y+self.h-1)
    )
end 
function Box:point_col(_x,_y)
	return not(
    (self.x>_x) or 
    (_x>self.x+self.w-1)  or 
    (self.y>_y) or 
    (_y>self.y+self.h-1)
    )
end



function Box.render(_box,type,color)
    love.graphics.setColor(color)
    love.graphics.rectangle(type,_box.x,_box.y,_box.w,_box.h)
    love.graphics.setColor(1.0,1.0,1.0)
end 
