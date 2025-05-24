IMAGES={}

--#region methods

---load a new sheet
---@param _name string
---@param _path string
---@param _rows integer
---@param _columns integer
---@return self
function IMAGES:newImage(_name,_path,_rows,_columns)
    self[_name]={}
    self[_name].image=SPRITE_LOADER.sheet(_path,_rows,_columns)
    return self
end

---bind a animation machine to the table
---@param _name string
---@param _offset? [number,number] 
function IMAGES:bind_animation_machine(_name,_offset)
---@class Animation_data
    self[_name].anim=Animation_data(self[_name].image,_offset)
end

---add animation to animation machine 
---[animation_name, selected_frames, collum, speed] 
---@param _name string
---@param _table [string,string,number,number,boolean]
function IMAGES:add_animation(_name,_table) 
    self[_name].anim:add(_table)
end


--#endregion

IMAGES:newImage("player","images/paper_boy.png",18,1):bind_animation_machine("player",{1,0})
IMAGES:add_animation("player",{"walk","1-4",1,8,true})
IMAGES:add_animation("player",{"idle","6-16",1,4,true})
IMAGES:add_animation("player",{"jump","17-17",1,5,false})
IMAGES:add_animation("player",{"fall","18-18",1,5,false})

IMAGES:newImage("map","images/wall.png",11,1)

IMAGES:newImage("base_spr","images/base_spr.png",5,2):bind_animation_machine("base_spr")
IMAGES:add_animation("base_spr",{"base","1-5",1,10})
IMAGES:add_animation("base_spr",{"based","1-5",2,5})
IMAGES:newImage("itens","images/itens.png",23,3)

IMAGES:newImage("txt","images/font.png",12,4)
