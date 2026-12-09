-- Main Game Module
-- Coordinates all game systems: player, world, camera, menu, input

local Game = {}
Game.__index = Game

local Player = require 'src.player'
local World = require 'src.world'
local Camera = require 'src.camera'
local Menu = require 'src.menu'
local Input = require 'src.input'
local Settings = require 'src.settings'
local AssetManager = require 'src.asset_manager'
local Particles = require 'src.particles'
local I18n = require 'src.i18n'

function Game:init()
    self.input = Input:new()
    self.menu = Menu:new()
    self.camera = Camera:new(Settings.data.video.game_width, Settings.data.video.game_height)
    self.camera.scale = Settings.data.video.scale

    self.world = World:new()
    self.particles = Particles:new()
    self.world.particles = self.particles
    self.player = Player:new(400, 300)

    -- Link joystick
    self.input.joystick = love.joystick.getJoysticks()[1]
    if self.input.joystick then
        self.player.joystick = self.input.joystick
    end

    -- Game state
    self.state = 'menu' -- menu, playing, paused
    self.paused = false

    -- UI
    self.showDebug = false

    -- Camera follows player
    self.camera:snapToTarget(self.player.x, self.player.y)
    self.camera:setTarget(self.player.x, self.player.y)

    -- World bounds for camera
    self.camera:setBounds(0, 0, self.world.width, self.world.height)

    -- Add player to world
    self.world:addEntity(self.player)
    self.player.world = self.world
    self.player.particles = self.particles
end

function Game:update(dt)
    self.input:update(dt)

    -- A escala pode mudar no menu de vídeo durante a execução.
    self.camera.scale = Settings.data.video.scale

    -- Handle menu input
    if self.menu:isOpen() then
        self.menu:update(dt)
        self.input:clearTransientState()
        return
    end

    -- Gameplay update
    if self.state == 'playing' and not self.paused then
        -- World updates all entities, including the player.
        self.world:update(dt, self.input)
        self.particles:update(dt)

        -- Update camera target
        self.camera:setTarget(self.player.x, self.player.y)
    end

    self.camera:update(dt)

    -- Check for pause (P key or Escape)
    if self.input:actionPressed('pause') or self.input:actionPressed('menu') then
        self:togglePause()
    end

    -- Pressed states belong to this frame only and must be cleared after gameplay/menu processing.
    self.input:clearTransientState()
end

function Game:draw()
    local gw, gh = Settings.data.video.game_width, Settings.data.video.game_height

    -- Set up render target for pixel-perfect scaling
    love.graphics.push()
    love.graphics.scale(self.camera.scale)

    self.camera:attach()

    -- Draw world
    self.world:draw(self.camera)

    -- Draw particles (with camera)
    self.particles:draw()

    self.camera:detach()

    -- Draw UI (HUD) - not affected by camera
    love.graphics.origin()
    love.graphics.scale(self.camera.scale)
    self:drawHUD()

    love.graphics.pop()

    -- Draw menu on top (full screen, no camera)
    if self.menu:isOpen() then
        self.menu:draw()
    end

    -- Debug info
    if self.showDebug or Settings.data.gameplay.show_fps then
        self:drawDebug()
    end
end

function Game:drawHUD()
    local gw, gh = Settings.data.video.game_width, Settings.data.video.game_height
    local padding = 10

    -- Health
    love.graphics.setFont(AssetManager.fonts.small)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(I18n:t('hud_health'), padding, padding)

    for i = 1, self.player.maxHealth do
        local img = i <= self.player.health and AssetManager.images.health_full or AssetManager.images.health_empty
        love.graphics.draw(img, padding + 45 + (i - 1) * 10, padding - 2)
    end

    -- Energy
    love.graphics.setColor(0.3, 0.7, 1, 1)
    love.graphics.print(I18n:t('hud_energy'), padding, padding + 16)

    for i = 1, self.player.maxEnergy do
        local img = i <= self.player.energy and AssetManager.images.energy_full or AssetManager.images.energy_empty
        love.graphics.draw(img, padding + 45 + (i - 1) * 10, padding + 14)
    end

    -- Weapon indicator
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(I18n:t('hud_weapon') .. ': ' .. self.player.weapon:upper(), gw - 120, padding)

    -- Dash cooldown indicator
    if self.player.dashCooldownTimer > 0 then
        love.graphics.setColor(0.9, 0.3, 0.5, 0.7)
        local barW = 60 * (1 - self.player.dashCooldownTimer / self.player.dashCooldown)
        love.graphics.rectangle('fill', padding + 45, padding + 30, barW, 4)
    end

    -- State indicator (for debugging)
    if Settings.data.gameplay.show_hitboxes then
        love.graphics.setColor(1, 1, 1, 0.7)
        love.graphics.print(I18n:t('debug_state') .. ': ' .. self.player.state, padding, gh - 40)
        love.graphics.print(I18n:t('debug_position') .. ': ' .. string.format('%.0f, %.0f', self.player.x, self.player.y), padding, gh - 28)
        love.graphics.print(I18n:t('debug_velocity') .. ': ' .. string.format('%.0f, %.0f', self.player.velX, self.player.velY), padding, gh - 16)
    end
end

function Game:drawDebug()
    love.graphics.setFont(AssetManager.fonts.small)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print('FPS: ' .. love.timer.getFPS(), 10, 10)
    love.graphics.print(I18n:t('debug_entities') .. ': ' .. #self.world.entities, 10, 22)
    love.graphics.print(I18n:t('debug_projectiles') .. ': ' .. #self.world.projectiles, 10, 34)
    love.graphics.print(I18n:t('debug_particles') .. ': ' .. #self.world.particles, 10, 46)
    love.graphics.print(I18n:t('debug_camera') .. ': ' .. math.floor(self.camera.x) .. ', ' .. math.floor(self.camera.y), 10, 58)
end

function Game:keypressed(key, scancode, isrepeat)
    -- ALWAYS forward to Input system first (for key state tracking)
    self.input:keypressed(key, scancode, isrepeat)

    -- Handle menu input first
    if self.menu:isOpen() then
        local result = self.menu:keypressed(key)
        if result == 'start_game' then
            self.state = 'playing'
            self.paused = false
        elseif result == 'resume' then
            self.paused = false
        elseif result == 'main_menu' then
            self:resetGame()
        elseif result == 'quit' then
            love.event.quit()
        end
        return
    end

    -- Global keys
    if key == 'f3' then
        self.showDebug = not self.showDebug
    end

    if key == 'f11' then
        Settings:set('video', 'fullscreen', not Settings.data.video.fullscreen)
    end
end

function Game:keyreleased(key, scancode)
    -- ALWAYS forward to Input system first (for key state tracking)
    self.input:keyreleased(key, scancode)

    -- Forward to menu if open
    -- Menu handles its own keyrelease if needed
end

function Game:gamepadpressed(joystick, button)
    -- ALWAYS forward to Input system first
    self.input:gamepadpressed(joystick, button)

    if self.menu:isOpen() then
        local result = self.menu:gamepadpressed(joystick, button)
        if result == 'start_game' then
            self.state = 'playing'
            self.paused = false
        elseif result == 'resume' then
            self.paused = false
        elseif result == 'main_menu' then
            self:resetGame()
        elseif result == 'quit' then
            love.event.quit()
        end
        return
    end

    -- Update joystick reference
    self.input.joystick = joystick
    self.player.joystick = joystick
end

function Game:gamepadreleased(joystick, button)
    -- ALWAYS forward to Input system first
    self.input:gamepadreleased(joystick, button)
end

function Game:joystickadded(joystick)
    self.input:joystickadded(joystick)
    self.player.joystick = joystick
end

function Game:joystickremoved(joystick)
    self.input:joystickremoved(joystick)
    if self.player.joystick == joystick then
        self.player.joystick = nil
    end
end

function Game:resize(w, h)
    -- Camera handles scaling automatically
end

function Game:togglePause()
    if self.state == 'playing' then
        self.paused = not self.paused
        if self.paused then
            self.menu:openPause()
        end
    end
end

function Game:resetGame()
    -- Reinitialize everything
    self:init()
    self.state = 'menu'
    self.menu:setState('main')
    self.menu:buildMainMenu()
end

return Game