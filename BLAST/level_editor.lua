---@class Level_Editor_Class:STATE_CLASS
Level_Editor_Class=STATE_CLASS:extend()
Level_Editor_Class.name="editor"

local STATE_ENUM={
	block_select="{select}",
	add_obj="{add obj}",
	player_pos="set player",
	change_level_size="change size"
}

---get the mouse pos
---@return integer
---@return integer
local function get_mouse_pos()
	local mouseX, mouseY = Maid64.mouse.x,Maid64.mouse.y
	return flr(mouseX or 0),flr(mouseY or 0)
end

function Level_Editor_Class:new()
	self.cam=CAMERA_CLASS()
	self.target_camera={x=Global.screen.real_center_x,y=Global.screen.real_center_y}
	self.cam:set_pos(self.target_camera)
	self.cursor=Frame_picker("wall")
	
	---@type MAP
	self.map=MAP()

	self.map:set_defalt_limit()
	
	self.mode=STATE_ENUM.block_select
	self.pl={x=0,y=0}
end

function Level_Editor_Class:change_mode(_mode)
	self.mode=_mode
end

function Level_Editor_Class:force_map_load(_map_name)
	self.map:load_a_map_module(_map_name)
	self.map.name=_map_name
	--print(self.map)
	self.pl.x=self.map.player.x
	self.pl.y=self.map.player.y
end


function Level_Editor_Class:init()
	self.cursor:set_frame(1)
	self.mode=STATE_ENUM.block_select

end

function Level_Editor_Class:load_level()
	GAME:give_map(self.map)
	
	self.map:set_player_cords(self.pl.x,self.pl.y)
	
	OBJ_SPACE:clear()
	STATE_MANAGER:push_state(GAME)
end 

function Level_Editor_Class:set_pl(_x,_y)
	self.pl.x=_x
	self.pl.y=_y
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
	local mx,my=get_mouse_pos()
	self:render_map()
	
	if self.mode~=STATE_ENUM.set_player then
		self.cursor:draw(mx,my,1)
	else
		TEXT:print("x",mx,my)
	end
	
	TEXT:print(self.mode,0,0)
	
	
	if self.mode==STATE_ENUM.change_level_size then
		TEXT:print("{0/"..self.map.limit_x.."}",0,15)
		TEXT:print("{0/"..self.map.limit_y.."}",0,25)
	end 
	
	TEXT:draw_in_world("x",self.cam,self.pl.x,self.pl.y)
	local xx,yy=self:get_mouse_pos()
	local mpx,mpy=self.to_map(xx,yy)
	
	TEXT:print("x:"..(mpx)..".y:"..(mpy),mx,my)
	
end




function Level_Editor_Class:add_block()
	local xx,yy=self:get_mouse_pos()

	local mpx,mpy=self.to_map(xx,yy)
	
	if mpx<-1 or mpy<0 then
		return 
	end
	
	local lx,ly=self.map:get_limit()
	
	if mpx>=lx or mpy>=ly then
		return 
	end

	self.map:add_block(mpx,mpy,self.cursor.frame)
end


function Level_Editor_Class:rem_block()
	local xx,yy=self:get_mouse_pos()
	local mpx,mpy=self.to_map(xx,yy)
	
	if not self.map:exist(mpx,mpy) then
		return 
	end
	
	
	if mpx<-1 or mpy<0 then
		return 
	end
	
	local lx,ly=self.map:get_limit()
	
	if mpx>=lx or mpy>=ly then
		return 
	end
	
	self.map:rem_block(mpx,mpy)
end


local function move_cam(self,dt)
	local dir_x=bool_to_num(self.input:WASD("right"))-bool_to_num(self.input:WASD("left"))
	local dir_y=bool_to_num(self.input:WASD("down"))-bool_to_num(self.input:WASD("up"))
	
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
	self.cam:update_camera_box()
end 



function Level_Editor_Class:update(dt)
	move_cam(self,dt)
end

-- function Level_Editor_Class:create_file()
-- 	local file_writer=FILE_WRITER:open(self.map_name)
-- 	file_writer.write()
-- end


local function back(self,key)
	
	
	if key=="return" then 
		self:change_mode(STATE_ENUM.block_select)
		return
	end
	
end 

local function change_level_size(self,key)
	
	
	if key=="return" then 
		self:change_mode(STATE_ENUM.block_select)
		love.keyboard.setKeyRepeat(false)
		return
	end 

	if key=="right" then
		self.map:add_limit_x_by_defalt(1)
	end

	if key=="left" then
		self.map:add_limit_x_by_defalt(-1)
	end
	
	if key=="up" then
		self.map:add_limit_y_by_defalt(-1)
	end

	if key=="down" then
		self.map:add_limit_y_by_defalt(1)
	end
	
end







function Level_Editor_Class:press(key, _scancode, _isrepeat)
	

	if self.mode==STATE_ENUM.change_level_size then
		change_level_size(self,key)
	elseif self.mode==STATE_ENUM.player_pos then
		back(self,key)
	end 
	
	if key=="c" then
		self:load_level()
	end
	
	if key=="p" then 
		self:change_mode(STATE_ENUM.player_pos)
	end 
	
	if key=="r" then
		self:change_mode(STATE_ENUM.change_level_size)
		love.keyboard.setKeyRepeat(true)
	end
	
end


function Level_Editor_Class:get_mouse_pos()
	local xx,yy=get_mouse_pos()
	local cx,cy=xx+self.cam.x,yy+self.cam.y
	
	return cx,cy
end



local function left_Click_action(self)
	if self.mode~=STATE_ENUM.player_pos then
		self:add_block()
		return
	end 
	
	
	local xx,yy=self:get_mouse_pos()
	self:set_pl(xx,yy)
	
end 


local function Right_Click_action(self)
	if self.mode~=STATE_ENUM.player_pos then
		self:rem_block()
		return 
	end
	
	
end 


function Level_Editor_Class:mouse_press(_x,_y,_btn)
	if _btn==1 then
		left_Click_action(self)
	end

	if _btn==2 then
		Right_Click_action(self)
	end 

end

function Level_Editor_Class:mouse_unpress(_x,_y,_btn)
	if _btn==1 then
		--left_Click_action(self)
		--print("mouse_unpressed")
	end


end



function Level_Editor_Class:mouse_scroll(_x,_y)
	
	if _y>0 then 
		if self.mode~=STATE_ENUM.player_pos then
			self.cursor:next_frame()
		end
	end 
	
	if _y<0 then
		if self.mode~=STATE_ENUM.player_pos then
			self.cursor:back_frame()
		end
	end 
	
end 