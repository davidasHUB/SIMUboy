TEXT={}

TEXT.letter=IMAGES["txt"].image
TEXT.letter_number={}
TEXT.control_letter=Frame_picker(TEXT.letter)

function TEXT:init_txt()
    local array="abcdefghijklmnopqrstuvwxyz0123456789.{}:/,"
    for i=1,#array do
        self.letter_number[array:sub(i,i)]=i
    end
end

TEXT:init_txt()

function TEXT:draw(text,_x,_y)

    for i=1,#text do
        local char=text:sub(i,i)
        if char~=" " then
            self.control_letter:set_frame((self.letter_number[char] or 47))
            self.control_letter:draw((_x)+(i-1)*9,_y,1)
        end
    end

end
