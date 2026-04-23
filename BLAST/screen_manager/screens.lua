---@class Screens
local Screens={}


---@type Box
Screens.clear=Box(0,0,Global.screen.limit_x,Global.screen.limit_y)




---shadow engine
---@param self table
function Screens.draw_shadows(self)
    self.Game.map:render_shadow(self.Game.cam)
    self.Game.player:draw_shadow(self.Game.cam)
    OBJ_SPACE:draw_shadows(self.Game.cam)
end

---normal game draw
---@param self table
function Screens.draw_game(self)
    self.Game.map:render(self.Game.cam)
    self.Game.player:draw(self.Game.cam)
    OBJ_SPACE:draw(self.Game.cam)
    UI:draw_lifes(self.Game.player)    
	UI:draw_score(self.Game.cam)
end 

---normal game update
---@param self table
---@parem dt number
function Screens.update_game(self,dt)
    
    local cords={x=(self.Game.player.x+self.Game.player.w/2)+1,y=self.Game.player.y+self.Game.player.h/2}
    self.Game.player:update(self.Game.input,self.Game.map,dt)
        
    self.Game.cam:follow(cords,dt)
	self.Game.cam:update_camera_box()

    OBJ_SPACE:update(self.Game.cam.camera_box,self.Game.map,dt,self.Game.player)
    self.Game.cam:limit(self.Game.map)
    UI:update(dt)
end 


---draws guess how many, (...) extacly...
---@param self table
function Screens.draw_none(self)

end


local function reset_scene(self)
	OBJ_SPACE:clear()
	UI:reset()
    self.Game.map:objects_load(self.Game.player,OBJ_SPACE,self.Game.cam) 
end 



function Screens.press_game(self,key,_scancode,_isrepeat)
    
    if key=="z" then 
        if self.Game.player.state=="alive" then
			self.Game.player:jump()
		elseif self.Game.player.state=="death" then 
			if self.Game.player:can_reset() then 
				reset_scene(self)
			end
		end
    end

    if key=="r" then 
        reset_scene(self)
    end

    if key=="c" then 
        STATE_MANAGER:push_state(EDITOR)
    end

end


function Screens.un_press_game(self,key,_scancode)
    if key=="z" then
        self.Game.player:jumped_relesead()
    end
end




---update none basicly pause
---@param self table
---@param dt number
function Screens.update_none(self,dt)
   
end 
---init state game mannager
---@param _game Game_Class
function Screens:init(_game)
    self.Game=_game
    
    self.color_run={0, 153/255, 255/255}
    self.color_none={0,0,0}
    self.colo=self.color_run

    self.update=self.update_game
    self.draw=self.draw_game
    self.draw_shadow=self.draw_shadows

    self.press=self.press_game
    self.un_press=self.un_press_game
end 

function Screens:render()
    self:draw()
end 

function Screens:render_shadow()
    self:draw_shadow()
end 


function Screens:run(dt)
    self.update(self,dt)
end 

return Screens