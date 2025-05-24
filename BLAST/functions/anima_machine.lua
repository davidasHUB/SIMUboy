
SPRITE_LOADER={}

SPRITE_LOADER.sheet=function(image,row,coluns)
    local sub_images={}
   
    local new=Maid64.newImage(image)
    sub_images.image=new

    local _w,_h=new:getDimensions()
    local adder_x,adder_y=int(_w/row),int(_h/coluns)

    sub_images.sheet_size={w=row,h=coluns}
    sub_images.len=row*coluns

    sub_images.block_size={w=adder_x,h=adder_y}
    sub_images.grind_size={w=int(_w/adder_x),h=int(_h/adder_y)}
    sub_images.quad=love.graphics.newQuad(0,0,adder_x,adder_y,new)

    return sub_images
end


local function get_frame_size(_frame,_w,_h,cell_size)
    local conv_frame=_frame-1
    local _x,_y=conv_frame%_w,flr(conv_frame/_w)
    return {x=_x*cell_size.w,y=_y*cell_size.h}
end


---draw a quad
---@param pos integer
---@param drawable table
---@param _x number
---@param _y number
---@param flip integer
local function Draw_quad(pos,drawable,_x,_y,flip)
    ---@type {x:number,y:number}
    local anim=get_frame_size(pos,drawable.sheet_size.w,drawable.sheet_size.h,drawable.block_size)

    ---@type integer, integer
    local image_w,image_h=drawable.image:getDimensions()

    drawable.quad:setViewport(anim.x,anim.y,drawable.block_size.w,drawable.block_size.h,image_w,image_h)
    local fac=sign((-flip)+1)

    love.graphics.draw(drawable.image,drawable.quad,_x,_y,0,flip,1,(drawable.block_size.w*fac),0)
end


--data for animation or i dunno 
---@class Animation_data
Animation_data=Class{}



---load animation frames data 
---@param info table 
---@return table
local function load_frames(info)
    local compact_table={}
    
    local he=info[2]
    local loop_tab=split(info[1],"-",true)
   
    for i=loop_tab[1],loop_tab[2] do 
        add(compact_table,i+he)
    end

    return compact_table
end

---new animation data obj 
---@param _SPRITE table
---@param _offset? [number,number]
function Animation_data:new(_SPRITE,_offset)
    self.data={}
    self.drawable=_SPRITE
    self.offset= _offset or {0,0}
end

---add_animation data based on the current quad data
---@param info table 
function Animation_data:add(info)
    self.data[info[1]]={}
    self.data[info[1]].spd=info[4]
    self.data[info[1]].loop=info[5] or true 
    self.data[info[1]].frames=load_frames({info[2],(info[3]-1)*self.drawable.grind_size.w})
end



--#region Frame_picker

---@class Frame_picker
Frame_picker=Class{}

---new frame picker
---@param _SPRITE table
function Frame_picker:new(_SPRITE)
    self.drawable=_SPRITE
    self.frame=1
end


--- +1 to the frame counter
function Frame_picker:next_frame()
    self:set_frame(self.frame+1)
end

--- -1 to the frame counter
function Frame_picker:back_frame()
    self:set_frame(self.frame-1)
end

---set current frame based on the quad data
---@param _frame integer 
function Frame_picker:set_frame(_frame)
    
    self.frame=_frame 

    if _frame<1 then 
        self.frame=1
    elseif _frame>self.drawable.len then 
        self.frame=self.drawable.len
    end 

end

---draw a especif frame
---@param _x integer
---@param _y integer
---@param flip integer
function Frame_picker:draw(_x,_y,flip)
    Draw_quad(self.frame,self.drawable,_x,_y,flip)
end

--#endregion Frame_picker

--#region animation machine 

---@class Animation_machine 
Animation_machine=Class{}

---new animation machine obj
---@param _animations Animation_data
function Animation_machine:new(_animations)
    self.animation_obj=_animations
    self.current_animation={}
    self.current_animation_name=""
    self.timer=1
    self.spd=100
    self.loop=true 
    self.playing=false
end 

function Animation_machine:play(animation)
    if self.animation_obj.data[animation] then 
        if not self:current_animation_is(animation) then 
            self.current_animation=self.animation_obj.data[animation].frames
            self.spd=self.animation_obj.data[animation].spd
            self.current_animation_name=animation
            self.timer=1
            self.loop=self.animation_obj.data[animation].loop
            self.playing=true 
        end 
    end 
end 

function Animation_machine:stop()
    self.playing=false
end

function Animation_machine:current_animation_is(animation)
    if animation==self.current_animation_name then 
        return true 
    end 
    return false
end

function Animation_machine:overide_speed(spd)
    self.spd=spd
end


function Animation_machine:resume()
    self.playing=true
end

function Animation_machine:toggle()
    self.playing=not self.playing
end 


function Animation_machine:update(delta)
    if self.playing then 
        self.timer=self.timer+(self.spd*delta)
        if flr(self.timer)>#self.current_animation then 
            if self.loop then  
                self.timer=1
            else
                self.timer=#self.current_animation
                self.playing=false
            end 
        end 
    end 
end 


---
---@param _x number
---@param _y number
---@param flip number
function Animation_machine:draw(_x,_y,flip)
    Draw_quad(self.current_animation[flr(self.timer)],self.animation_obj.drawable,_x-self.animation_obj.offset[1],_y+self.animation_obj.offset[2],flip)
end 


--#endregion animation machine



