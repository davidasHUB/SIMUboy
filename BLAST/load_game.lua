local obj_load={}

local function setup_input()
    local joystick=love.joystick.getJoysticks()
    return joystick[1]
end

function obj_load.give_input()
    return setup_input()
end

function obj_load.set_up()
    --setup()
end


return obj_load