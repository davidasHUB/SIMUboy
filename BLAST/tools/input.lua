local input={}

input.type={up="dpup",down="dpdown",left="dpleft",right="dpright",z="a",x="b"}

function input:init(_joy)
	self.joy=_joy
end

function input:btn(_input)

	if self.joy then
		return self.joy:isGamepadDown(input.type[_input]) or love.keyboard.isDown(_input)
	end
	return love.keyboard.isDown(_input)
end



return input