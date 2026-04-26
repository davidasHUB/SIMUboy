---@class MAP
MAP=Class{}

local limit_in_blocks={26,15}

-- CONSTANTS
---@alias obj_type {x:integer,y:integer,type:string}
---@alias module_map {player:vector2,enemys:table<obj_type>,map_len:vector2,block_data:integer[][]}

local vector_txt="{ x = %s, y = %s},"
local enemy_txt='{ x = %s, y = %s, type="enemy"},'

local block_txt="\t{ %s, %s, %s },"

local tile_type={}
local block_type={
    ["1/1/1"]="wall",
    ["1/0/0"]="player",
    ["0/1/0"]="enemy",
    ["0/0/1"]="item",
	["1/1/0"]="pipe",
}





function MAP:new()
    
    self.player={x=0,y=0}
    self.limit_x=0
    self.limit_y=0

    self.block=Frame_picker("wall")
    self.block:set_frame(1)



    ---@alias map_obj {type:string,x:number,y:number} 
    ---@type map_obj[]
    self.spawns={}
    self.BLOCK_DATA={}

end

function MAP:get_limit()
	return self.limit_x,self.limit_y
end


function MAP:add_limit_x_by_defalt(_x)
	
	if (self.limit_x+_x)<limit_in_blocks[1] then
		self.limit_x=limit_in_blocks[1]
		return
	end
	
	
	self.limit_x=self.limit_x+_x
end

function MAP:set_limit(_len)
	self.limit_x=_len.x
	self.limit_y=_len.y
end 



function MAP:add_limit_y_by_defalt(_y)
	
	if (self.limit_y+_y)<limit_in_blocks[2] then
		self.limit_y=limit_in_blocks[2]
		return
	end
	
	self.limit_y=self.limit_y+_y
end

function MAP:set_defalt_limit()
	self.limit_x=limit_in_blocks[1]
	self.limit_y=limit_in_blocks[2]
end 



---@param _x integer
---@param _y integer
---@param _map MAP
local function out_bounds(_x,_y,_map)
    return (
        (_x<0) or 
        (_x>_map.limit_x) or
        (_y<0) or 
        (_y>_map.limit_y) 
    )
end



---@param _x integer
---@param _y integer
---@param _map MAP
local function get_tiles_around(_x, _y,_map)
  

end


---@param _map MAP
local function auto_tile(_map)

end

---add value to block data
---@param _x integer
---@param _y integer
---@param value integer
function MAP:add_block(_x,_y,value)
    self.BLOCK_DATA[_x.."/".._y]=(value or 1)
end 


---remove value from block data
---@param _x integer
---@param _y integer
function MAP:rem_block(_x,_y)
    self.BLOCK_DATA[_x.."/".._y]=nil
end 


function MAP:clear()
    self.player={x=0,y=0}
    self.BLOCK_DATA={}
    self.spawns={}
end


function MAP:objects_load(_player,_space,_camera)
    local camera_Box=Box(_camera.x,_camera.y,Global.screen.limit_x,Global.screen.limit_y)

    _player.x=self.player.x
    _player.y=self.player.y
    _player:reset_player()
    
    _camera:set_pos(_player)

    ---@type Box
    

    for i=1,#self.spawns do 
        local obj=self.spawns[i]
        local en=_space:add_object(OBJ_TYPES[obj.type](obj.x,obj.y))
        _space:add_to_draw_obj(en,camera_Box)
    end

end


function MAP:exist(_x,_y) 
    return self.BLOCK_DATA[_x.."/".._y]
end 

function MAP:set_player_axis(other)
    other.x=self.player.x
    other.y=self.player.y
end


function MAP:set_player_cords(_x,_y)
	self.player.x=_x
	self.player.y=_y
end




---return the position in tile/MAP space
---@param _x number
---@param _y number
---@return integer
---@return integer
function MAP.to_map(_x,_y)
    return flr(_x/Global.block_size),flr(_y/Global.block_size)
end 

local function out_image(_x,_y,_w,_h)
	return(_x<0 or _y<0 or _x>_w or _y>_h)
end 


local function pipe_enum(_data,_x,_y,_w,_h)
	
	local right=false
	local down=false
	
	local enum=2
	
	if not out_image(_x-1,_y,_w,_h) then
		local r, g, b = _data:getPixel(_x-1,_y)
        local pixel=block_type[r.."/"..g.."/"..b]
		
		if pixel=="pipe" then
			right=true
		end 
	end 
	
	if not out_image(_x,_y-1,_w,_h) then
		local r, g, b = _data:getPixel(_x,_y-1)
        local pixel=block_type[r.."/"..g.."/"..b]
		
		if pixel=="pipe" then
			down=true
		end 
	end
	
	if down and right then
		enum=5
	elseif right then
		enum=3
	elseif down then 
		enum=4
	end 
	
	
	
	
	return enum
end 



---load a the map from a module path
---@param lua_module string
function MAP:load_map_module(lua_module)
    ---@type module_map
	local data=require(lua_module)
	
	self:set_player_cords(data.player.x,data.player.y)
	self:set_limit(data.map_len)
	
	for i=1,#data.enemys do
		local enemy=data.enemys[i]
		table.insert(self.spawns,{ x = enemy.x, y = enemy.y,type=enemy.type})
	end 
	
	for i=1,#data.block_data do
		local block=data.block_data[i]
		self:add_block(block[1],block[2],block[3])
	end
	
end
---load a map from A lua module
---@param lua_module string
function MAP:load_a_map_module(lua_module)
    local data=require(lua_module)
	
	self:set_player_cords(data.player.x,data.player.y)
	self:set_limit(data.map_len)
	
	for i=1,#data.enemys do
		local enemy=data.enemys[i]
		table.insert(self.spawns,{ x = enemy.x, y = enemy.y,type=enemy.type})
	end 
	
    local w,h=self.limit_x,self.limit_y
	
    for x=1,w do
        for y=1,h do
            local block=data.block_data[x][y]
            if block ~= 0 then
                self:add_block(x-1,y,block) 
            end

        end
    end
    
end




--[[

---load a the map from a image path
---@param image string
function MAP:load_map(image)
    local imageData=love.image.newImageData(image)
    local width,height=imageData:getDimensions()
	
	local _text="return{\n"
	local _player="\tplayer="
	local _map="\tblock_data={\n"
	local _limit="\tmap_len="..string.format(vector_txt,width,height) 
	local _enemy="\tenemys={\n"
	
    self.spawns={}

    self.limit_x=width
    self.limit_y=height
    
    for y = 1, height do
        for x = 1, width do
			local true_x,true_y=x-1, y-1
            local r, g, b = imageData:getPixel(true_x,true_y)
            local pixel=block_type[r.."/"..g.."/"..b]
            if pixel then
				
				
				
				
                if pixel=="wall" then 
					_map=_map.."\t\t"..string.format(block_txt,x-1,y-1,1)
					_map=_map.."\n"
					
                    self:add_block(x-1,y-1)
                elseif pixel=="player" then
					_player=_player..string.format(vector_txt,(x-1)*Global.block_size,(y-1)*Global.block_size)
                    self:set_player_cords((x-1)*Global.block_size,(y-1)*Global.block_size)
                elseif pixel=="pipe" then 
					local block_enum=pipe_enum(imageData,true_x,true_y,width,height)
					_map=_map.."\t\t"..string.format(block_txt,x-1,y-1,block_enum)
					_map=_map.."\n"
						
					self:add_block(x-1,y-1,block_enum)
					
					
				elseif pixel~=nil then 

                    ---@type map_obj
                    local obj={x=(x-1)*Global.block_size,y=(y-1)*Global.block_size,type=pixel}
                    _enemy=_enemy.."\t\t"..string.format(enemy_txt,obj.x,obj.y) 
					_enemy=_enemy.."\n"
					
                    table.insert(self.spawns,obj)
                end

            end 
        end
    end
	
	_map=_map.."\t},"
	_enemy=_enemy.."\t},"
	
	_text=_text.._player.."\n"
	_text=_text.._enemy.."\n"
	_text=_text.._limit.."\n"
	_text=_text.._map.."\n"
	_text=_text.."}"
	
	love.system.setClipboardText(_text)
	
end

]]--

---return map data on raw text
---@return string
function MAP:write_map()
   

	local _text="return{\n"
	local _player="\tplayer="
	local _map="\tblock_data={\n"
	local _limit="\tmap_len="..string.format(vector_txt,self.limit_x,self.limit_y) 
	local _enemy="\tenemys={\n"
	
    -- for x = 1, self.limit_x do
    --     for y = 1, self.limit_y do
    --         local value=self:exist(x,y)
    --         if value ~= nil then 
    --             _map=_map.."\t\t"..string.format(block_txt,x-1,y-1,value)
	--             _map=_map.."\n"
    --         end
    --     end
    -- end

    for x = 1, self.limit_x do 
        local _line_table="\t\t{"
        for y = 1, self.limit_y do
            
            local value=self:exist(x,y)
            _line_table=_line_table..(value==nil and 0 or value)
            if y ~= self.limit_y then
                _line_table=_line_table..","
            end
        end
        _line_table=_line_table.."},\n"
        _map=_map.._line_table
    end 

    
    for i=1,#self.spawns do 
        local v=self.spawns[i]
        local _type,_x,_y=v.type,v.x,v.y
        _enemy=_enemy.."\t\t"..string.format(enemy_txt,_x,_y,_type).."\n"
    end 
    
    _player=_player..string.format(vector_txt,self.player.x,self.player.y)
	
	_map=_map.."\t},"
	_enemy=_enemy.."\t},"
	
	_text=_text.._player.."\n"
	_text=_text.._enemy.."\n"
	_text=_text.._limit.."\n"
	_text=_text.._map.."\n"
	_text=_text.."}"
	
	return _text
	
end



local function shadow_draw(_x,_y)
    love.graphics.setColor(0,0,0,1)
    love.graphics.rectangle("fill",_x,_y,Global.block_size,Global.block_size)
    love.graphics.setColor(1,1,1,1)
end


local function draw_marker(_x,_y,can)
    love.graphics.setColor(can and {1,1,1,1} or {1,0,0,1})
	
    love.graphics.rectangle("line",_x,_y,Global.block_size,Global.block_size)
	love.graphics.line(_x,_y,_x+Global.block_size,_y+Global.block_size)
    love.graphics.setColor(1,1,1,1)
end




function MAP:render(_cam,flag)
    local be={x=0,y=0}
    local en={x=0,y=0}

    be.x,be.y=self.to_map(_cam.x,_cam.y)
    en.x,en.y=self.to_map(_cam.x+Global.screen.limit_x,_cam.y+Global.screen.limit_y)
    

    for i=be.x,en.x do 
        for ii=be.y,en.y do 
			local bv=self.BLOCK_DATA[i.."/"..ii]
			local _x,_y=_cam:in_world((i*Global.block_size),(ii*Global.block_size))
			
            if bv then 
                
                
				
				
				self.block:set_frame(bv)
				
				
				self.block:draw(_x,_y,1)
				
				
				
            end 
			
			if flag then
				if  ii<=0 or i<=0  or i>=self.limit_x or ii>=self.limit_y then
					draw_marker(_x,_y,(ii==0 and i>-2 and i<self.limit_x) or (i<=0 and i>-2 and ii<self.limit_y and ii>0))
				end 
			end
        end 
    end 

end 


function MAP:render_shadow(_cam)
    local be={x=0,y=0}
    local en={x=0,y=0}

    be.x,be.y=self.to_map(_cam.x,_cam.y)
    en.x,en.y=self.to_map(_cam.x+Global.screen.limit_x,_cam.y+Global.screen.limit_y)
    

    for i=be.x-1,en.x do 
        for ii=be.y-1,en.y do 
            if self.BLOCK_DATA[i.."/"..ii] then 
                local _x,_y=_cam:in_world((i*Global.block_size),(ii*Global.block_size))
                shadow_draw(_x+Global.shadow_offset,_y+Global.shadow_offset)
            end 
        end 
    end 

end 
