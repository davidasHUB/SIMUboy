
---@class RNG_CALL resposible for making rng calls in the Game 
local RNG_CALL={}

RNG_CALL.itens=love.math.newRandomGenerator()
RNG_CALL.map_gen=love.math.newRandomGenerator()

---Call the next map ID
---@param _low integer
---@param _high integer
---@return integer
function RNG_CALL:get_next_map(_low,_high)
	return self.map_gen:random(_low,_high)
end

function RNG_CALL:init(_seed)
	--RNG_CALL.rules:setSeed(_seed)
	RNG_CALL.itens:setSeed(_seed)
end

-- function RNG_CALL:rng_rule(_low,_high)
-- 	return self.rules:random(_low,_high)
-- end


---get next map itemID
---@param _low integer
---@param _high integer
---@return integer
function RNG_CALL:rng_itens(_low,_high)
	return self.itens:random(_low,_high)
end

return RNG_CALL 