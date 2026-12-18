TEXT={}
TEXT.no_font_ref=love.graphics.getFont()
TEXT.normal_font=love.graphics.newFont("external/Salmon_Typewriter_9_Regular.ttf",9)
TEXT.normal_font:setFilter("nearest", "nearest")
TEXT.letter_number={}
TEXT.control_letter=Frame_picker("font")


---print with the pixel font 
---@param _text string
---@param _x number
---@param _y number
function TEXT:print(_text,_x,_y)
    love.graphics.setFont(self.normal_font)
        love.graphics.print(_text,_x,_y)
    love.graphics.setFont(self.no_font_ref)
end


---draw with the normal font in the world
---@param text string
---@param cam CAMERA_CLASS
---@param _x number
---@param _y number
function TEXT:draw_in_world(text,cam,_x,_y)
    local real_x,real_y = cam:in_world(_x,_y)
    self:print(text,real_x,real_y)
end
