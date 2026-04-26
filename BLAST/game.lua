
local Screens= require "BLAST/screen_manager/screens"

---@class Game_Class
Game_Class=STATE_CLASS:extend()


function Game_Class:new()
     ---@class PLAYER
    self.player=PLAYER(0,0)
    self.paralax=Para(10)

    ---@type MAP
	self.map=MAP()

	self.cam=CAMERA_CLASS()
	self.map:load_a_map_module("map_files/main_map")
    --local f=FILE_WRITER:open("map_file/main_map.lua")
    --f:write(self.map:write_map())
    --f:close()
    
	self.custom_map=false
	
	OBJ_SPACE:clear()
	
	self.map:objects_load(self.player,OBJ_SPACE,self.cam)
	
    
    self:init()
end

function Game_Class:give_map(_map)
	self.map=_map
	self.custom_map=true
end 


function Game_Class:init()
    Screens:init(self)
   
    --self.map:load_map("maps/map_1.png")
    --self.map:set_player_axis(self.player)
    --self.cam=CAMERA_CLASS()
	
    OBJ_SPACE:clear()
    self.map:objects_load(self.player,OBJ_SPACE,self.cam)
end 

function Game_Class:draw()
    Screens:render()
end 

function Game_Class:draw_shadow()
    Screens:render_shadow()
end 

function Game_Class:press(_key,_scancode,_isrepeat)
    Screens:press(_key,_scancode,_isrepeat)
end

function Game_Class:un_press(_key,_scancode)
    Screens:un_press(_key,_scancode)
end


function Game_Class:update(dt)
    Screens:run(dt)
end 
