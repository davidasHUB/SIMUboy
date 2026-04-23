
ATLAS={}


function ATLAS:start(image)
	self.anim={}
	self.serial=require("serial")
    self.image=Maid64.newImage(image)
	self.quad=love.graphics.newQuad(0,0,32,32,self.image)

end


function ATLAS:sub_image_len(_name)
	return #self.serial[_name]
end 

function ATLAS:extract()
    
end


---draw a quad
--- flip must be 1 or -1 
---@param name string
---@param _x number
---@param _y number
---@param flip integer
function ATLAS:draw_quad(name,_x,_y,flip)
    
    local anim=self.serial[name]
    local image_w,image_h=self.image:getDimensions()
    local fac=sign((-flip)+1)
	
	self.quad:setViewport(anim.x,anim.y,anim.w,anim.h,image_w,image_h)
    love.graphics.draw(self.image,self.quad,_x,_y,0,flip,1,(anim.w*fac),0)
end

---draw a quad
--- flip must be 1 or -1 
---@param name string
---@param frame integer
---@param _x number
---@param _y number
---@param flip integer
function ATLAS:draw_quad_frame(name,frame,_x,_y,flip)
    
    local anim=self.serial[name][frame]
    local image_w,image_h=self.image:getDimensions()
    local fac=sign((-flip)+1)
	
	self.quad:setViewport(anim.x,anim.y,anim.w,anim.h,image_w,image_h)
    love.graphics.draw(self.image,self.quad,_x,_y,0,flip,1,(anim.w*fac),0)
end

ATLAS:start("images/atlas.png")

