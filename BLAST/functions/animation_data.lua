
return{
	--[[
		["name"]={
			name="base_spr",
			animations={
				["generic"]={
					frames={},
					speed=100,
					loop=true,
				}
			}
		}
	]]--
	
	["player"]={
		name="paper_boy",
		off={1,0},
		animations={
			["walk"]={
				frames={1,2,3,4},
				loop=true,
				speed=8
			},
			["idle"]={
				frames={6,7,8,9,10,11,12,13,14,15,16},
				speed=4,
				loop=true
			},
			["jump"]={
				frames={17},
				speed=5,
				loop=false
			},
			
			
			["death"]={
				frames={19,20,21,22,23,24,25,26,27,28,29,30},
				speed=5,
				loop=false
			},
			
			["fall"]={
				frames={18},
				speed=5,
				loop=false
			}
		}
	},
	
	["heart"]={
		name="base_spr",
		
		animations={
			["beat"]={
				frames={1,2,3,4,5},
				speed=10,
				loop=true
			},
		}
	},
	
	["enemy"]={
		name="base_spr",
		off={1,0},
		animations={
			["walk"]={
				frames={6,7,8,9,10},
				speed=5,
				loop=true,
			}
		}
	}
}