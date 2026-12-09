-- Input Manager
-- Handles keyboard, gamepad input with buffering and remapping support

local Input = {}
Input.__index = Input

local Settings = require 'src.settings'

function Input:new()
    local self = setmetatable({}, Input)
    self.keys = {}
    self.keysPressed = {}
    self.keysReleased = {}
    self.mouseButtons = {}
    self.mousePressed = {}
    self.mouseReleased = {}
    self.gamepads = {}
    self.joystick = nil
    self.buffer = {}
    self.bufferTime = 0.1
    return self
end

function Input:update(dt)
    -- Update buffer timers
    for action, timer in pairs(self.buffer) do
        self.buffer[action] = timer - dt
        if self.buffer[action] <= 0 then
            self.buffer[action] = nil
        end
    end
end

function Input:clearTransientState()
    self.keysPressed = {}
    self.keysReleased = {}
    self.mousePressed = {}
    self.mouseReleased = {}

    for _, gamepad in pairs(self.gamepads) do
        gamepad.pressed = {}
        gamepad.released = {}
    end
end

function Input:keypressed(key, scancode, isrepeat)
    if not isrepeat then
        self.keys[key] = true
        self.keysPressed[key] = true
    end
end

function Input:keyreleased(key, scancode)
    self.keys[key] = false
    self.keysReleased[key] = true
end

function Input:mousepressed(x, y, button, istouch, presses)
    self.mouseButtons[button] = true
    self.mousePressed[button] = true
end

function Input:mousereleased(x, y, button, istouch, presses)
    self.mouseButtons[button] = false
    self.mouseReleased[button] = true
end

function Input:gamepadpressed(joystick, button)
    self.gamepads[joystick] = self.gamepads[joystick] or {}
    self.gamepads[joystick][button] = true
    self.gamepads[joystick].pressed = self.gamepads[joystick].pressed or {}
    self.gamepads[joystick].pressed[button] = true
    self.joystick = joystick
end

function Input:gamepadreleased(joystick, button)
    if self.gamepads[joystick] then
        self.gamepads[joystick][button] = false
        self.gamepads[joystick].released = self.gamepads[joystick].released or {}
        self.gamepads[joystick].released[button] = true
    end
end

function Input:joystickadded(joystick)
    self.joystick = joystick
    self.gamepads[joystick] = {}
end

function Input:joystickremoved(joystick)
    self.gamepads[joystick] = nil
    if self.joystick == joystick then
        self.joystick = next(self.gamepads)
    end
end

function Input:down(key)
    return self.keys[key] == true
end

function Input:pressed(key)
    return self.keysPressed[key] == true
end

function Input:released(key)
    return self.keysReleased[key] == true
end

function Input:mouseDown(button)
    return self.mouseButtons[button] == true
end

function Input:mousePressed(button)
    return self.mousePressed[button] == true
end

function Input:gamepadDown(button)
    if self.joystick and self.gamepads[self.joystick] then
        return self.gamepads[self.joystick][button] == true
    end
    return false
end

function Input:gamepadPressed(button)
    if self.joystick and self.gamepads[self.joystick] and self.gamepads[self.joystick].pressed then
        return self.gamepads[self.joystick].pressed[button] == true
    end
    return false
end

function Input:gamepadReleased(button)
    if self.joystick and self.gamepads[self.joystick] and self.gamepads[self.joystick].released then
        return self.gamepads[self.joystick].released[button] == true
    end
    return false
end

function Input:getGamepadAxis(axis)
    if self.joystick then
        return self.joystick:getGamepadAxis(axis) or 0
    end
    return 0
end

function Input:bufferAction(action)
    self.buffer[action] = self.bufferTime
end

function Input:isBuffered(action)
    return self.buffer[action] ~= nil
end

function Input:consumeBuffer(action)
    self.buffer[action] = nil
end

-- Get action state using settings mapping
function Input:actionDown(action)
    local kb = Settings.data.controls.keyboard[action]
    local gp = Settings.data.controls.gamepad[action]

    if kb and self:down(kb) then return true end
    if gp and self:gamepadDown(gp) then return true end

    return false
end

function Input:actionPressed(action)
    local kb = Settings.data.controls.keyboard[action]
    local gp = Settings.data.controls.gamepad[action]

    if kb and self:pressed(kb) then return true end
    if gp and self:gamepadPressed(gp) then return true end

    return false
end

function Input:actionReleased(action)
    local kb = Settings.data.controls.keyboard[action]
    local gp = Settings.data.controls.gamepad[action]

    if kb and self:released(kb) then return true end
    if gp and self:gamepadReleased(gp) then return true end

    return false
end

function Input:getMousePosition()
    return love.mouse.getPosition()
end

function Input:getMouseWorldPosition(camera)
    local mx, my = love.mouse.getPosition()
    return camera:screenToWorld(mx, my)
end

function Input:setJoystick(joystick)
    self.joystick = joystick
end

return Input