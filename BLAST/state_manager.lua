local STATE={}

--[[
    STATE_MANAGER
]]--

STATE.current_state=GAME
STATE.cmd_active=false
STATE.Console=require("BLAST.tools.console")
---@type Display
STATE.image=Display("Background")

---comment push a state in the main game draw and update 
---@param _state STATE_CLASS
function STATE:push_state(_state)
    self.current_state=_state
    self.current_state:init()
end

---updating the current state
---@param delta number 
function STATE:update(delta)
    self.current_state:update(delta)
end

---drawing the current state shadows
function STATE:draw_shadow()
    
end


function STATE:cls()
    
end

function STATE:type()
    
end


function STATE:draw()
    --Maid64.start_shadow()
        --self.current_state:draw_shadow()
    --Maid64.finish_shadow(self.image)

    Maid64:apply("start")
        self.image:draw(0,0,1)
        self.current_state:draw()
        if self.cmd_active then 
            self.Console:draw()
        end 
    Maid64:apply("end")
    
end

function STATE:press(_key,_scancode,_isrepeat)
    self.current_state:press(_key,_scancode,_isrepeat)
end

function STATE:un_press(_key,_scancode)
    self.current_state:un_press(_key,_scancode)
end

function STATE:mouse_press(_x,_y,_btn)
    self.current_state:mouse_press(_x,_y,_btn)    
end

function STATE:cmd_text_input(text)
    if not self.cmd_active then return end 

end

function STATE:mouse_unpress(_x,_y,_btn)
    self.current_state:mouse_unpress(_x,_y,_btn)    
end

function STATE:mouse_scroll(_x,_y)
	self.current_state:mouse_scroll(_x,_y)
end 

return STATE