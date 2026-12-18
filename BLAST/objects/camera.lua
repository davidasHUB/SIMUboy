---@class CAMERA_CLASS
CAMERA_CLASS=Class{}

CAMERA_CLASS.x=0
CAMERA_CLASS.y=0

function CAMERA_CLASS:new()
	self.x=0
	self.y=0
	
	self.camera_box=Box(self.x,self.y,Global.screen.limit_x,Global.screen.limit_y)
end 

function CAMERA_CLASS:reset()
	self.x=0
	self.y=0
end

function CAMERA_CLASS:update_camera_box()
	self.camera_box:update(self)
end



local function lerp(a, b, x, dt) return a + (b - a) * (1.0 - math.exp(-x * dt)) end

---follow the provided target 
---@param target table
---@param dt number
function CAMERA_CLASS:follow(target,dt)

	local dir_x=flr(target.x-self.x-Global.screen.real_center_x)
	local dir_y=flr(target.y-self.y-Global.screen.real_center_y)
	
	self.x=lerp(self.x,self.x+dir_x,10,dt)
	self.y=lerp(self.y,self.y+dir_y,10,dt)
	
end


---set the position for the camera
---@param target table
function CAMERA_CLASS:set_pos(target)
	local dir_x=flr(target.x-self.x-Global.screen.real_center_x)
	local dir_y=flr(target.y-self.y-Global.screen.real_center_y)

	self.x,self.y=self.x+dir_x,self.y+dir_y
end 

--set a limit where the camera can travel
---@param _map table
function CAMERA_CLASS:limit(_map)
	self.x=math.max(0,self.x)
	self.x=math.min(((_map.limit_x+1)*Global.block_size)-Global.screen.limit_x-(Global.block_size),self.x)
	self.y=math.max(0,self.y)
	self.y=math.min(((_map.limit_y+1)*Global.block_size)-Global.screen.limit_y-(Global.block_size),self.y)
end

function CAMERA_CLASS:shake()
	
end 



---returns the position in camera space
---@param _x number
---@param _y number
---@return number
---@return number
function CAMERA_CLASS:in_world(_x,_y)
	local xx,yy=int(self.x),int(self.y)
	return int(_x-xx) or 0,int(_y-yy) or 0
end

