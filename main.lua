io.stdout:setvbuf('no')
require "BLAST"

---@param arg table<string>
function love.load(arg)
	BLAST:init(arg)
end

function love.draw()
	BLAST:draw()
end

function love.update(dt)
	BLAST:update(dt)
end

function love.keypressed(_key, _scancode, _isrepeat)
	BLAST:press(_key,_scancode,_isrepeat)
end

function love.keyreleased(_key,_scancode)
	BLAST:un_press(_key,_scancode)
end

function love.mousepressed(_x, _y, _btn, _istouch)
	BLAST:mouse_press(_x,_y,_btn)
end

function love.mousereleased(_x,_y, _btn)
	BLAST:mouse_unpress(_x,_y,_btn)
end

function love.wheelmoved(x, y)
	BLAST:mouse_scroll(x,y)
end

function love.textinput(t)
	BLAST:text_input(t)
end 