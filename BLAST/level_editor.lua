Level_Editor_Class=STATE_CLASS:extend()


local STATE_ENUM={
	block_select="{select}",
	move_camera="move camera",
	load_level="level play"
}



function Level_Editor_Class:new()
	self.cam=CAMERA_CLASS()
	self.target_camera={x=Global.screen.real_center_x,y=Global.screen.real_center_y}
	self.cam:set_pos(self.target_camera)
	self.cursor=Frame_picker(IMAGES["map"].image)

	self.map=MAP()
	self.map:set_defalt_limit()
	
	self.mode=STATE_ENUM.block_select
	
end

function Level_Editor_Class:init()
	self.cursor:set_frame(1)
	self.mode=STATE_ENUM.block_select

end

function Level_Editor_Class:load_level()
	GAME:give_map(self.map)
	
	self.map:set_player_cords(Global.screen.real_center_x,Global.screen.real_center_y)
	
	OBJ_SPACE:clear()
	STATE_MANAGER:push_state(GAME)
end 





---return the position in tile/MAP space
---@param _x number
---@param _y number
---@return integer
---@return integer
function Level_Editor_Class.to_map(_x,_y)
    return flr(_x/Global.block_size),flr(_y/Global.block_size)
end 

function Level_Editor_Class:render_map()
   self.map:render(self.cam,true)
end 


function Level_Editor_Class:draw()
	local mx,my=Maid64.mouse.getPosition()
	self:render_map()
	
	self.cursor:draw(mx,my,1)
	TEXT:draw(self.mode,0,0)
	
	TEXT:draw("{"..self.map.limit_x.."}",0,10)
	TEXT:draw("{"..self.map.limit_y.."}",0,20)
	
end


function Level_Editor_Class:add_block()
	local xx,yy=self:get_mouse_pos()

	local mpx,mpy=self.to_map(xx,yy)
	
	if mpx<0 or mpy<0 then
		return 
	end
	
	
	if mpx>self.map.limit_x then
		self.map.limit_x=mpx+1
	end 
	
	if mpy>self.map.limit_y then
		self.map.limit_y=mpy+1
	end 
	
	
    self.map.limit_y=mpy>self.map.limit_y and mpy or self.map.limit_y
	
	self.map:add_block(mpx,mpy,self.cursor.frame)
end


function Level_Editor_Class:rem_block()
	local xx,yy=self:get_mouse_pos()
	local mpx,mpy=self.to_map(xx,yy)
	
	if not self.map:exist(mpx,mpy) then
		return 
	end
	
	
	if mpx<0 or mpy<0 then
		return 
	end
	
	if mpx<self.map.limit_x then
		local can_be_small=true
		
		
		for i=0,self.map.limit_y do
			if self.map:exist(self.map.limit_x,i) then
				can_be_small=false
				break
			end
		end 
		
		if can_be_small then
			self.map:set_limit_x_by_defalt(self.map.limit_x-abs(self.map.limit_x-mpx))
		end
		
		self.map:rem_block(mpx,mpy)
	end
	
	if mpy<self.map.limit_y then
		local can_be_small=true
		
		for i=0,self.map.limit_x do
			if self.map:exist(i,self.map.limit_y) then
				can_be_small=false
				break
			end
		end 
		
		if can_be_small then 
			self.map:set_limit_y_by_defalt(self.map.limit_y-abs(self.map.limit_y-mpy))
		end
		self.map:rem_block(mpx,mpy)
	end 
	
	
end


local function move_cam(self,dt)
	local dir_x=bool_to_num(self.input:btn("right"))-bool_to_num(self.input:btn("left"))
	local dir_y=bool_to_num(self.input:btn("down"))-bool_to_num(self.input:btn("up"))
	
	if dir_x>0 then 
		self.target_camera.x=self.target_camera.x+100*dt
	elseif dir_x<0 then 
		self.target_camera.x=self.target_camera.x-100*dt
	end 
	
	if dir_y>0 then 
		self.target_camera.y=self.target_camera.y+100*dt
	elseif dir_y<0 then 
		self.target_camera.y=self.target_camera.y-100*dt
	end 
	
	self.cam:follow(self.target_camera,dt)
end 



function Level_Editor_Class:update(dt)
	
	if self.mode==STATE_ENUM.move_camera then 
		move_cam(self,dt)
	end 
	
end

function Level_Editor_Class:create_file()
	
end

local function keyboard_mode(self,key)

	
	if key=="return" then 
		self.mode=STATE_ENUM.move_camera
	end 

	if key=="right" then
		self.cursor:next_frame()
		if self.cursor.frame==11 then
			self.cursor:next_frame()	
		end 
	end

	if key=="left" then
		self.cursor:back_frame()
		if self.cursor.frame==11 then
			self.cursor:back_frame()	
		end 
	end

end 



function Level_Editor_Class:press(key, scancode, isrepeat)
	

	if self.mode==STATE_ENUM.block_select then
		keyboard_mode(self,key)
	elseif key=="return" then 
		self.mode=STATE_ENUM.block_select
	end 
	
	if key=="c" then
		self:load_level()
	end
	
	if key=="p" then 
		STATE_MANAGER:push_state(GAME)
	end 
	
end


function Level_Editor_Class:get_mouse_pos()
	local xx,yy=Maid64.mouse.getPosition()
	local cx,cy=xx+self.cam.x,yy+self.cam.y
	
	return cx,cy
end



function Level_Editor_Class:mouse_press(_x,_y,_btn)
	if _btn==1 then
		self:add_block()
	end

	if _btn==2 then
		self:rem_block()
	end 

end

