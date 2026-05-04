---@class STATE_CLASS:Object
STATE_CLASS=Class{}
STATE_CLASS.name="NONE"
STATE_CLASS.input=INPUT
STATE_CLASS.input:init(LOADER.give_input())


function STATE_CLASS:init()

end

--- @param dt number
function STATE_CLASS:update(dt)

end

--- draw the normal render pass
function STATE_CLASS:draw()

end

--- draw the shadow from objects 
function STATE_CLASS:draw_shadow()

end

--- @param key string
--- @param scancode integer
--- @param isrepeat boolean
function STATE_CLASS:press(key, scancode, isrepeat)

end


--- @param key string
--- @param scancode integer
function STATE_CLASS:un_press(key,scancode)

end



--- @param _x number
--- @param _y number
--- @param _btn integer
function  STATE_CLASS:mouse_press(_x, _y, _btn)

end



--- @param _x number
--- @param _y number
--- @param _btn integer
function  STATE_CLASS:mouse_unpress(_x, _y, _btn)

end


--- @param _x number
--- @param _y number
function STATE_CLASS:mouse_scroll(_x,_y)

end

