
---@class PARTICLES 
local PARTICLES={}

function PARTICLES:add(_x,_y)
    add(self,{
        x=_x,
        y=_y,
        timer=rnd(10,20),
        dx=choose({-1,1}),
        dy=choose({-1,1})
    })
end

function PARTICLES:update(dt)
    for k,v in ipairs(self) do
        v.x=v.x+v.dx
        v.y=v.y+v.dy
        v.timer=v.timer-dt 
    end 
end

function PARTICLES:draw()
    for i=1,#self do 
        local v=self[i]
        love.graphics.rectangle(v.x,v.y,10,10)
    end 
end

return PARTICLES