local STATE={}

--[[
    STATE_MANAGER
]]--


local full=false

--local screens_sizes={[true]={1920,1080},[false]={1272,720}}


local function to_full_screen()
    full=not full 
    Maid64.toggle_fullscreen()
    --love.window.setFullscreen(full,"desktop")
    local window_w, window_h = love.graphics.getDimensions()
    --print(Global.screen.x,Global.screen.y)
    --Maid64.resize(Global.screen.x*3, Global.screen.y*3)
end


STATE.current_state=GAME
STATE.cmd_active=false
STATE.new_cmd=false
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
	Maid64.update(delta)
    if self.cmd_active then return end 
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
	Maid64.start()
    --Maid64:apply("start")
        self.image:draw(0,0,1)
        self.current_state:draw()
        if self.cmd_active then 
            self.Console:draw()
        end 
	Maid64.stop()
    --Maid64:apply("end")
    
end

function STATE:press(_key,_scancode,_isrepeat)

    if _key=="kp1" and Global.console then
        self.Console.text=""
        self.cmd_active=not self.cmd_active 

        if self.cmd_active then
            self.new_cmd=true 
        end
    end

    if self.cmd_active then 
        self.Console:move_cursor(_key)
        return 
    end 

    if _key=="f" then
        to_full_screen()
    end 

    self.current_state:press(_key,_scancode,_isrepeat)
end

function STATE:un_press(_key,_scancode)
    if self.cmd_active then return end 
    self.current_state:un_press(_key,_scancode)
end

function STATE:mouse_press(_x,_y,_btn)
    if self.cmd_active then return end 
    self.current_state:mouse_press(_x,_y,_btn)    
end

function STATE:cmd_text_input(text)
    if not self.cmd_active then return end
    if self.new_cmd then
        self.new_cmd=false
        return
    end
    self.Console:text_input(text)
end

function STATE:mouse_unpress(_x,_y,_btn)
    if self.cmd_active then return end 
    self.current_state:mouse_unpress(_x,_y,_btn)    
end

function STATE:mouse_scroll(_x,_y)
    if self.cmd_active then return end 
	self.current_state:mouse_scroll(_x,_y)
end 

return STATE