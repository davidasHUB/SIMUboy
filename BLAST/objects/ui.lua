
UI={}

UI.anime=Animation_machine("heart")
UI.anime:play("beat")




---@param delta number
function UI:update(delta)
    self.anime:update(delta)
end

function UI:draw(player)
    if player.state=="alive" then
		self.anime:draw(0,0,1)
	end
end