Para=Class{}

function Para:new(_num)
    self.boxes={}

    for i=1,_num do 
        add(self.boxes,Box(rnd(1,10000),rnd(1,10000),16,16))
    end 
end 

---comment
---@param _cam {x:integer,y:integer}
function Para:draw(_cam)
    
    for i=1,#self.boxes do 
        local _x,_y=_cam.x,_cam.y
        local react=Box(_x,_y,0,0)
        Box.render(react,"line",{1.0,1.0,1.0})
    end 
end 