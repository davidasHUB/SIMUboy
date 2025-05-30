---@class ITEM:Base
ITEM=Base:extend()
--ITEM.sheet=IMAGES["itens"].image
OBJ_TYPES:add_obj("item",ITEM)

function ITEM:new(_x,_y)
    ITEM.super.new(self,_x,_y)
    
    self.w=16
    self.h=16
    self.box=Box(self.x,self.y,self.w,self.h)

    self.type="item"

    self.effect=function()
        
    end

    ---@type Frame_picker
    self.display=Frame_picker(self.sheet)
    self.display:set_frame(rnd(1,5))
end

---@param delta number
---@param _map MAP
function ITEM:fun(delta,_map)
    self.dx=-10
end


---@param delta number
---@param _map MAP
function ITEM:update(_map,delta)
    self:fun(delta,_map)
    Engine.reset_sides(self)
    self:physics(delta,_map)
end 