
UI={}

UI.anime=Animation_machine("heart")
UI.anime:play("beat")

UI.score_timer=0
UI.score_pos={x=0,y=0}

function UI:reset()
	self.score_timer=0
	self.score_pos={x=0,y=0}
	self.anime:play("beat")
end 



---@param delta number
function UI:update(delta)
	
	if self.score_timer>0 then
		self.score_timer=self.score_timer-100*delta
		self.score_pos.y=self.score_pos.y-100*delta
	end
	
    self.anime:update(delta)
end

function UI:show_score(_x,_y)
	self.score_timer=200
	self.score_pos.x=_x
	self.score_pos.y=_y
	self.score_off=0
end


function UI:draw_score(_cam)
	if self.score_timer>0 then
		TEXT:draw_in_world("100",_cam,self.score_pos.x,self.score_pos.y)
	end
end


function UI:draw_lifes(player)
    if player.state=="alive" then
		self.anime:draw(0,0,1)
	end
	
	
end