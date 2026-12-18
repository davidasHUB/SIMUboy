---@diagnostic disable: lowercase-global

---@alias vector2 {x:integer,y:integer}
local SCREEN_W, SCREEN_H = 424, 300

Global={}
Global.block_size=16
Global.gravity=750
Global.seed=0

Global.console=false

Global.screen={
    x=SCREEN_W,
    y=SCREEN_H,
    limit_x=SCREEN_W,
    limit_y=SCREEN_H,
    real_center_x=SCREEN_W/2,
    real_center_y=SCREEN_H/2   -- agora 135
}

Global.args={}

Global.shadow_offset=4



add=table.insert
remove=table.remove

ceil=math.ceil
flr=math.floor 
max=math.max 
min=math.min 
abs=math.abs
rnd=math.random

--- transforms a bool in to a number 1 if true 0 if false 
---@param bool boolean
---@return integer
bool_to_num=function(bool)
	return bool and 1 or 0
end

--- traforms a number in to a interger
---@param num number
---@return number?
int=function(num)
	local formatted = string.format("%d", num)
	local n = tonumber(formatted)
	return n
end
---if a number is greater than 0, returns 1, if is lower so is -1, if zero so is 0
---@param num number
---@return integer
sign=function(num)
	return num>0 and 1 or num<0 and -1 or 0
end

---clamp a value to a certain range
---@param value number
---@param min_value number
---@param max_value number
---@return number
clamp=function(value,min_value,max_value)
	return math.max(min_value,math.min(max_value,value))
end

---split a text into a table
---@param txt string
---@param sep string
---@param to_number boolean
---@return table<string|number>
split=function(txt,sep,to_number)
	local tab={}
	local add=""
	for i=1,#txt do 
		local sb=txt:sub(i,i)
		if sb~=sep then 
			add=add..sb
		else 
			if not to_number then 
				table.insert(tab,add)
			else 
				table.insert(tab,tonumber(add))
			end 
			add=""
		end 

		if i==#txt then 
			if not to_number then 
				table.insert(tab,add)
			else 
				table.insert(tab,tonumber(add))
			end 
		end 

	end 
	return tab 

end 

--- a luck calculator used for every luck interaction in 
--- the game.
--- inspired by mewgenics a game made by Edmund mcmiller and Tyler glaniel :) 
---@param luck integer the amount of luck
---@param chance number the chance of this event happend
---@return number
Luck=function(luck,chance)
	local factor=1.0-chance
	local base_chance=math.abs(luck-5)/10
	local average=base_chance-math.floor(base_chance) 
	local dice_rools=1+math.floor(base_chance)
	return 1-((factor ^ dice_rools )*(1-average*chance))
end

---pick a random value from the table provided
---@param list table
---@return any
choose=function(list)
	return list[rnd(1,#list)]
end


function load_img(source)
    local image = love.graphics.newImage(source)
    image:setFilter("nearest")
    return image
end

Maid64=require "BLAST.libs.pixel" 
local class=require "BLAST/libs/classic"

--- @param table table
function Class(table)
	return class:extend(table)
end

---returns a lua module data
---@param path string
---@return nil|table
---@return string|nil
function load_lua_module(path)
	local data,err=love.filesystem.load(path)
	if not data then return nil,err end 
	return data(),nil
end