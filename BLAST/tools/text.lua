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

function TEXT:init_txt()
    local array="abcdefghijklmnopqrstuvwxyz0123456789.{}:/,"
    for i=1,#array do
        self.letter_number[array:sub(i,i)]=i
    end
end


TEXT:init_txt()


function TEXT:draw_center(text,_x,_y)
	local of_x=flr(#text/2)*16
	
	
	self:draw(text,_x-of_x,_y)
end 


function TEXT:draw(text,_x,_y)

    for i=1,#text do
        local char=text:sub(i,i)
        if char~=" " then
            self.control_letter:set_frame((self.letter_number[char] or 47))
            self.control_letter:draw((_x)+(i-1)*9,_y,1)
        end
    end

end

function TEXT:draw_in_world(text,_cam,_x,_y)
	local text_box=Box(_x-4,_y-4,#text*16,16)
	
	
	if _cam.camera_box:collide(text_box) then
		local xx,yy=_cam:in_world(_x,_y)

		TEXT:draw(text,xx-4,yy-4)
	end
end 

