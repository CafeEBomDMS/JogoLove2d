-- Hyper Light Drifter-style RPG in LÖVE
-- Main entry point

local Game = require 'src.game'
local Settings = require 'src.settings'
local AssetManager = require 'src.asset_manager'

function love.load()
    math.randomseed(os.time())
    love.graphics.setDefaultFilter('nearest', 'nearest')

    Settings:load()
    AssetManager:load()
    Game:init()
end

function love.update(dt)
    Game:update(dt)
end

function love.draw()
    Game:draw()
end

function love.keypressed(key, scancode, isrepeat)
    Game:keypressed(key, scancode, isrepeat)
end

function love.keyreleased(key, scancode)
    Game:keyreleased(key, scancode)
end

function love.gamepadpressed(joystick, button)
    Game:gamepadpressed(joystick, button)
end

function love.gamepadreleased(joystick, button)
    Game:gamepadreleased(joystick, button)
end

function love.joystickadded(joystick)
    Game.joystick = joystick
end

function love.joystickremoved(joystick)
    Game:joystickremoved(joystick)
end

function love.mousepressed(x, y, button, istouch, presses)
    Game.input:mousepressed(x, y, button, istouch, presses)
end

function love.mousereleased(x, y, button, istouch, presses)
    Game.input:mousereleased(x, y, button, istouch, presses)
end

function love.resize(w, h)
    Game:resize(w, h)
end

function love.quit()
    Settings:save()
    return false
end