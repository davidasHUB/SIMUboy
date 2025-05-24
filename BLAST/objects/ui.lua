
UI={}

UI.sheet=IMAGES["base_spr"].anim
UI.anime=Animation_machine(UI.sheet)
UI.anime:play("base")




---@param delta number
function UI:update(delta)
    self.anime:update(delta)
end

function UI:draw()
    
    self.anime:draw(0,0,1)
end