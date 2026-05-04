

--#region requires


require("BLAST.libs.tick")
require("BLAST.Global")
require("BLAST.functions")
require("BLAST.tools")
FILE_WRITER=require("BLAST.tools.file_writer")
LOADER=require("BLAST.load_game")
STATE_MANAGER=require("BLAST.state_manager")

require("BLAST/state_class")

PARTICLES=require("BLAST/particles") 
OBJ_SPACE=require("BLAST/obj_space")
OBJ_TYPES=require("BLAST/obj_manager")

require("BLAST/objects")
require("BLAST/enemies/Enemy")


require("BLAST/game")
require("BLAST/menu")
require("BLAST/level_editor")

---@type Game_Class
GAME=Game_Class()
---@type Menu_Class
MENU=Menu_Class()
---@type Level_Editor_Class
EDITOR=Level_Editor_Class()


--#endregion


local function init_rng(_seed)
    Global.seed=os.clock()*10000
    math.randomseed(Global.seed)
    RNG_MANAGER:init(Global.seed)
end


local function setup()
    love.graphics.setLineWidth(1)
    love.graphics.setLineStyle("rough")
    love.graphics.setDefaultFilter("nearest", "nearest")
    --Maid64:setupScreen(Global.screen.limit_x,Global.screen.limit_y,Global.screen.limit_x*3,Global.screen.limit_y*3,{
    --    fullscreen=false,
    --    resizable = false,
    --    pixelperfect = true
    --})
    --Maid64:setBorderColor({0,0,0})
	Maid64.load(3)
    FILE_WRITER:set_directory('')
    --love.window.setFullscreen(true,"desktop")
end

---the most powefull game engine made by man kind
---THE BLAST ENGINE!!!!!!!
---@class BLAST
BLAST=STATE_CLASS:extend()

---apply the args
---@param arg table<string>
local function verify_args(arg)
    
	local get_sub_imagens=false
    

    for i=1,#arg do 
        local str=arg[i]
        if str=="-debug_mode" then 
            Global.console=true 
        end 
    end
    
    
end

---GETTING READY FOR ACTION !!!!
---@param arg table<string>
function BLAST:init(arg)
    if #arg>0 then 
        verify_args(arg)
    end 

    setup()
    init_rng()
    STATE_MANAGER:push_state(GAME)
end


---TICKING THE CLOCK
---@param dt number
function BLAST:update(dt)
    STATE_MANAGER:update(dt)
end

---BLASTINGGGGG!!!!
function BLAST:draw()
    STATE_MANAGER:draw()
end

function BLAST:press(key, scancode, isrepeat)
    STATE_MANAGER:press(key, scancode, isrepeat)
end

function BLAST:un_press(key, scancode)
    STATE_MANAGER:un_press(key, scancode)
end

function BLAST:mouse_press(_x,_y,_btn)
    STATE_MANAGER:mouse_press(_x,_y,_btn)
end

function BLAST:mouse_unpress(_x,_y,_btn)
    STATE_MANAGER:mouse_unpress(_x,_y,_btn)
end


function BLAST:mouse_scroll(_x,_y)
    STATE_MANAGER:mouse_scroll(_x,_y)
end

function BLAST:text_input(t)
    STATE_MANAGER:cmd_text_input(t)
end