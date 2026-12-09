-- Menu System
-- Handles main menu, pause menu, settings menu with controls and audio

local Menu = {}
Menu.__index = Menu

local Settings = require 'src.settings'
local AssetManager = require 'src.asset_manager'
local I18n = require 'src.i18n'

local MENU_STATES = {
    MAIN = 'main',
    SETTINGS = 'settings',
    CONTROLS = 'controls',
    AUDIO = 'audio',
    VIDEO = 'video',
    GAMEPLAY = 'gameplay',
    PAUSE = 'pause',
    KEY_BINDING = 'key_binding',
}

function Menu:new()
    local self = setmetatable({}, Menu)
    self.state = MENU_STATES.MAIN
    self.previousState = MENU_STATES.MAIN
    self.selectedIndex = 1
    self.options = {}
    self.keyBindingAction = nil
    self.keyBindingDevice = 'keyboard'
    self.waitingForKey = false
    self.transitionAlpha = 0
    self.transitionSpeed = 5
    self:buildMainMenu()
    return self
end

function Menu:t(key)
    return I18n:t(key)
end

function Menu:buildMainMenu()
    self.options = {
        {text = self:t('menu_start'), action = 'start_game'},
        {text = self:t('menu_settings'), action = 'settings'},
        {text = self:t('menu_quit'), action = 'quit'},
    }
    self.selectedIndex = 1
end

function Menu:buildSettingsMenu()
    self.options = {
        {text = self:t('settings_controls'), action = 'controls'},
        {text = self:t('settings_audio'), action = 'audio'},
        {text = self:t('settings_video'), action = 'video'},
        {text = self:t('settings_gameplay'), action = 'gameplay'},
        {text = self:t('settings_back'), action = 'back'},
    }
    self.selectedIndex = 1
end

function Menu:buildControlsMenu()
    local kb = Settings.data.controls.keyboard
    local gp = Settings.data.controls.gamepad
    self.options = {
        {text = self:t('controls_keyboard'), isHeader = true},
        {text = self:t('controls_up') .. ': ' .. kb.up, action = 'bind', value = 'up', device = 'keyboard'},
        {text = self:t('controls_down') .. ': ' .. kb.down, action = 'bind', value = 'down', device = 'keyboard'},
        {text = self:t('controls_left') .. ': ' .. kb.left, action = 'bind', value = 'left', device = 'keyboard'},
        {text = self:t('controls_right') .. ': ' .. kb.right, action = 'bind', value = 'right', device = 'keyboard'},
        {text = self:t('controls_dash') .. ': ' .. kb.dash, action = 'bind', value = 'dash', device = 'keyboard'},
        {text = self:t('controls_attack') .. ': ' .. kb.attack, action = 'bind', value = 'attack', device = 'keyboard'},
        {text = self:t('controls_interact') .. ': ' .. kb.interact, action = 'bind', value = 'interact', device = 'keyboard'},
        {text = self:t('controls_menu') .. ': ' .. kb.menu, action = 'bind', value = 'menu', device = 'keyboard'},
        {text = self:t('controls_pause') .. ': ' .. kb.pause, action = 'bind', value = 'pause', device = 'keyboard'},
        {text = '', isSeparator = true},
        {text = self:t('controls_gamepad'), isHeader = true},
        {text = self:t('controls_up') .. ': ' .. gp.up, action = 'bind', value = 'up', device = 'gamepad'},
        {text = self:t('controls_down') .. ': ' .. gp.down, action = 'bind', value = 'down', device = 'gamepad'},
        {text = self:t('controls_left') .. ': ' .. gp.left, action = 'bind', value = 'left', device = 'gamepad'},
        {text = self:t('controls_right') .. ': ' .. gp.right, action = 'bind', value = 'right', device = 'gamepad'},
        {text = self:t('controls_dash') .. ': ' .. gp.dash, action = 'bind', value = 'dash', device = 'gamepad'},
        {text = self:t('controls_attack') .. ': ' .. gp.attack, action = 'bind', value = 'attack', device = 'gamepad'},
        {text = self:t('controls_interact') .. ': ' .. gp.interact, action = 'bind', value = 'interact', device = 'gamepad'},
        {text = self:t('controls_menu') .. ': ' .. gp.menu, action = 'bind', value = 'menu', device = 'gamepad'},
        {text = self:t('controls_pause') .. ': ' .. gp.pause, action = 'bind', value = 'pause', device = 'gamepad'},
        {text = '', isSeparator = true},
        {text = self:t('settings_back'), action = 'back'},
    }
    self.selectedIndex = 1
    self:findFirstSelectable()
end

function Menu:buildAudioMenu()
    local a = Settings.data.audio
    self.options = {
        {text = self:t('audio_master') .. ': ' .. math.floor(a.master_volume * 100) .. '%', action = 'slider', value = 'master_volume', min = 0, max = 1, step = 0.05},
        {text = self:t('audio_music') .. ': ' .. math.floor(a.music_volume * 100) .. '%', action = 'slider', value = 'music_volume', min = 0, max = 1, step = 0.05},
        {text = self:t('audio_sfx') .. ': ' .. math.floor(a.sfx_volume * 100) .. '%', action = 'slider', value = 'sfx_volume', min = 0, max = 1, step = 0.05},
        {text = '', isSeparator = true},
        {text = self:t('settings_back'), action = 'back'},
    }
    self.selectedIndex = 1
end

function Menu:buildVideoMenu()
    local v = Settings.data.video
    self.options = {
        {text = self:t('video_fullscreen') .. ': ' .. (v.fullscreen and self:t('general_yes') or self:t('general_no')), action = 'toggle', value = 'fullscreen', category = 'video'},
        {text = self:t('video_vsync') .. ': ' .. (v.vsync and self:t('general_yes') or self:t('general_no')), action = 'toggle', value = 'vsync', category = 'video'},
        {text = self:t('video_scale') .. ': ' .. v.scale .. 'x', action = 'slider', value = 'scale', min = 1, max = 5, step = 1, category = 'video'},
        {text = '', isSeparator = true},
        {text = self:t('settings_back'), action = 'back'},
    }
    self.selectedIndex = 1
end

function Menu:buildGameplayMenu()
    local g = Settings.data.gameplay
    local langOptions = I18n:getAvailableLanguages()
    local langDisplay = {}
    for _, lang in ipairs(langOptions) do
        table.insert(langDisplay, I18n:t('language_' .. lang:gsub('%-', '_')))
    end
    self.options = {
        {text = self:t('gameplay_hitboxes') .. ': ' .. (g.show_hitboxes and self:t('general_yes') or self:t('general_no')), action = 'toggle', value = 'show_hitboxes', category = 'gameplay'},
        {text = self:t('gameplay_fps') .. ': ' .. (g.show_fps and self:t('general_yes') or self:t('general_no')), action = 'toggle', value = 'show_fps', category = 'gameplay'},
        {text = self:t('gameplay_language') .. ': ' .. I18n:t('language_' .. g.language:gsub('%-', '_')), action = 'cycle', value = 'language', options = langOptions, displayOptions = langDisplay, category = 'gameplay'},
        {text = '', isSeparator = true},
        {text = self:t('settings_back'), action = 'back'},
    }
    self.selectedIndex = 1
end

function Menu:buildPauseMenu()
    self.options = {
        {text = self:t('menu_resume'), action = 'resume'},
        {text = self:t('menu_settings'), action = 'settings'},
        {text = self:t('menu_main_menu'), action = 'main_menu'},
        {text = self:t('menu_quit_game'), action = 'quit'},
    }
    self.selectedIndex = 1
end

function Menu:findFirstSelectable()
    for i, opt in ipairs(self.options) do
        if not opt.isHeader and not opt.isSeparator then
            self.selectedIndex = i
            break
        end
    end
end

function Menu:update(dt)
    -- Transition animation
    if self.transitionAlpha > 0 then
        self.transitionAlpha = math.max(0, self.transitionAlpha - dt * self.transitionSpeed)
    end
end

function Menu:navigate(direction)
    local newIndex = self.selectedIndex
    repeat
        newIndex = newIndex + direction
        if newIndex < 1 then newIndex = #self.options end
        if newIndex > #self.options then newIndex = 1 end
    until not self.options[newIndex].isHeader and not self.options[newIndex].isSeparator
    self.selectedIndex = newIndex
end

function Menu:select()
    local opt = self.options[self.selectedIndex]
    if not opt then return end

    if opt.action == 'start_game' then
        self.state = 'playing'
        return 'start_game'
    elseif opt.action == 'settings' then
        self.previousState = self.state
        self.state = MENU_STATES.SETTINGS
        self:buildSettingsMenu()
    elseif opt.action == 'controls' then
        self.state = MENU_STATES.CONTROLS
        self:buildControlsMenu()
    elseif opt.action == 'audio' then
        self.state = MENU_STATES.AUDIO
        self:buildAudioMenu()
    elseif opt.action == 'video' then
        self.state = MENU_STATES.VIDEO
        self:buildVideoMenu()
    elseif opt.action == 'gameplay' then
        self.state = MENU_STATES.GAMEPLAY
        self:buildGameplayMenu()
    elseif opt.action == 'back' then
        if self.state == MENU_STATES.SETTINGS then
            self.state = self.previousState
            if self.state == MENU_STATES.PAUSE then
                self:buildPauseMenu()
            else
                self:buildMainMenu()
            end
        elseif self.state == MENU_STATES.PAUSE then
            self.state = 'playing'
            return 'resume'
        else
            self.state = MENU_STATES.SETTINGS
            self:buildSettingsMenu()
        end
    elseif opt.action == 'resume' then
        self.state = 'playing'
        return 'resume'
    elseif opt.action == 'main_menu' then
        self.state = MENU_STATES.MAIN
        self:buildMainMenu()
        return 'main_menu'
    elseif opt.action == 'quit' then
        return 'quit'
    elseif opt.action == 'bind' then
        self:startKeyBinding(opt.value, opt.device)
    elseif opt.action == 'toggle' then
        local cat = opt.category or 'video'
        local current = Settings.data[cat][opt.value]
        Settings:set(cat, opt.value, not current)
        self:rebuildCurrentMenu()
    elseif opt.action == 'slider' then
        -- Handled in keypressed
    elseif opt.action == 'cycle' then
        local cat = opt.category or 'gameplay'
        local options = opt.options
        local current = Settings.data[cat][opt.value]
        local idx = 1
        for i, v in ipairs(options) do
            if v == current then idx = i break end
        end
        idx = idx + 1
        if idx > #options then idx = 1 end
        Settings:set(cat, opt.value, options[idx])
        I18n:setLanguage(options[idx])
        self:rebuildCurrentMenu()
    end
end

function Menu:rebuildCurrentMenu()
    if self.state == MENU_STATES.SETTINGS then self:buildSettingsMenu()
    elseif self.state == MENU_STATES.CONTROLS then self:buildControlsMenu()
    elseif self.state == MENU_STATES.AUDIO then self:buildAudioMenu()
    elseif self.state == MENU_STATES.VIDEO then self:buildVideoMenu()
    elseif self.state == MENU_STATES.GAMEPLAY then self:buildGameplayMenu()
    elseif self.state == MENU_STATES.PAUSE then self:buildPauseMenu()
    elseif self.state == MENU_STATES.MAIN then self:buildMainMenu() end
end

function Menu:startKeyBinding(action, device)
    self.state = MENU_STATES.KEY_BINDING
    self.keyBindingAction = action
    self.keyBindingDevice = device
    self.waitingForKey = true
    self.options[self.selectedIndex].text = self:t('controls_' .. action) .. ': ' .. self:t('controls_press_key')
end

function Menu:finishKeyBinding(key)
    if self.keyBindingAction and self.keyBindingDevice then
        Settings:setControl(self.keyBindingAction, key, self.keyBindingDevice)
        self.waitingForKey = false
        self.keyBindingAction = nil
        self:buildControlsMenu()
        self.state = MENU_STATES.CONTROLS
    end
end

function Menu:adjustSlider(direction)
    local opt = self.options[self.selectedIndex]
    if opt and opt.action == 'slider' then
        local cat = opt.category or 'audio'
        local current = Settings.data[cat][opt.value]
        local newVal = current + direction * opt.step
        newVal = math.max(opt.min, math.min(opt.max, newVal))
        Settings:set(cat, opt.value, newVal)
        self:rebuildCurrentMenu()
    end
end

function Menu:keypressed(key)
    if self.waitingForKey then
        if key ~= 'escape' then
            self:finishKeyBinding(key)
        else
            self.waitingForKey = false
            self.keyBindingAction = nil
            self:buildControlsMenu()
            self.state = MENU_STATES.CONTROLS
        end
        return
    end

    local settings = Settings.data.controls.keyboard

    if key == settings.up or key == 'up' then
        self:navigate(-1)
    elseif key == settings.down or key == 'down' then
        self:navigate(1)
    elseif key == settings.left or key == 'left' then
        self:adjustSlider(-1)
    elseif key == settings.right or key == 'right' then
        self:adjustSlider(1)
    elseif key == settings.attack or key == 'return' or key == 'space' then
        return self:select()
    elseif key == settings.menu or key == 'escape' or key == settings.pause then
        if self.state == MENU_STATES.MAIN then
            return 'quit'
        elseif self.state == MENU_STATES.PAUSE then
            self.state = 'playing'
            return 'resume'
        else
            local opt = {action = 'back'}
            self:select()
        end
    end
end

function Menu:gamepadpressed(joystick, button)
    local gp = Settings.data.controls.gamepad

    if self.waitingForKey then
        self:finishKeyBinding(button)
        return
    end

    if button == gp.up or button == 'dpup' then
        self:navigate(-1)
    elseif button == gp.down or button == 'dpdown' then
        self:navigate(1)
    elseif button == gp.left or button == 'dpleft' then
        self:adjustSlider(-1)
    elseif button == gp.right or button == 'dpright' then
        self:adjustSlider(1)
    elseif button == gp.attack or button == 'a' then
        return self:select()
    elseif button == gp.menu or button == 'start' or button == 'b' or button == gp.pause then
        if self.state == MENU_STATES.MAIN then
            return 'quit'
        elseif self.state == MENU_STATES.PAUSE then
            self.state = 'playing'
            return 'resume'
        else
            local opt = {action = 'back'}
            self:select()
        end
    end
end

function Menu:draw()
    local sw, sh = love.graphics.getDimensions()

    -- Calculate responsive scaling factor based on screen height
    -- Base resolution: 720p, scale fonts and layout proportionally
    local baseHeight = 720
    local scale = math.max(0.7, math.min(1.5, sh / baseHeight))

    -- Background
    love.graphics.setColor(0.05, 0.03, 0.08, 1)
    love.graphics.rectangle('fill', 0, 0, sw, sh)

    -- Animated background pattern
    local time = love.timer.getTime()
    for i = 1, 20 do
        local x = (time * 20 + i * 100) % (sw + 100) - 50
        local y = (i * 73) % sh
        local alpha = 0.05 + 0.02 * math.sin(time + i)
        love.graphics.setColor(0.9, 0.3, 0.5, alpha)
        love.graphics.circle('fill', x, y, 2 + math.sin(time * 2 + i) * 1)
    end

    -- Calculate responsive menu dimensions
    local menuWidth = math.min(500, math.max(320, sw * 0.6))
    local menuX = (sw - menuWidth) / 2
    local baseSpacing = 36
    local spacing = baseSpacing * scale
    local startY = 80 * scale

    -- Title (only on main menu)
    if self.state == MENU_STATES.MAIN then
        local titleFont = AssetManager.fonts.title
        local subtitleFont = AssetManager.fonts.medium

        -- Scale fonts for title
        love.graphics.setFont(titleFont)
        love.graphics.setColor(0.9, 0.3, 0.5, 1)
        local title = self:t('main_title')
        local tw = titleFont:getWidth(title)
        love.graphics.print(title, sw/2 - tw/2, 40 * scale)

        love.graphics.setFont(subtitleFont)
        love.graphics.setColor(0.6, 0.5, 0.7, 1)
        local subtitle = self:t('main_subtitle')
        local stw = subtitleFont:getWidth(subtitle)
        love.graphics.print(subtitle, sw/2 - stw/2, 75 * scale)
        startY = 120 * scale
    end

    -- Menu options - centered and responsive
    love.graphics.setFont(AssetManager.fonts.medium)

    for i, opt in ipairs(self.options) do
        local y = startY + (i - 1) * spacing

        if opt.isHeader then
            love.graphics.setColor(0.5, 0.4, 0.6, 1)
            love.graphics.setFont(AssetManager.fonts.small)
            local tw = AssetManager.fonts.small:getWidth(opt.text)
            love.graphics.print(opt.text, menuX + (menuWidth - tw) / 2, y + 4)
            love.graphics.setFont(AssetManager.fonts.medium)
        elseif opt.isSeparator then
            -- Skip drawing
        else
            local isSelected = (i == self.selectedIndex)
            local prefix = isSelected and '> ' or '  '

            if isSelected then
                love.graphics.setColor(0.9, 0.3, 0.5, 1)
            else
                love.graphics.setColor(0.7, 0.6, 0.8, 1)
            end

            local displayText = prefix .. opt.text
            local tw = AssetManager.fonts.medium:getWidth(displayText)
            love.graphics.print(displayText, menuX + (menuWidth - tw) / 2, y)

            -- Slider indicator
            if opt.action == 'slider' and isSelected then
                local cat = opt.category or 'audio'
                local val = Settings.data[cat][opt.value]
                local barWidth = math.min(250, menuWidth * 0.5)
                local filled = barWidth * (val - opt.min) / (opt.max - opt.min)
                local barX = menuX + (menuWidth - barWidth) / 2 + tw + 20 * scale
                love.graphics.setColor(0.3, 0.2, 0.4, 1)
                love.graphics.rectangle('line', barX, y + 4, barWidth, 8)
                love.graphics.setColor(0.9, 0.3, 0.5, 1)
                love.graphics.rectangle('fill', barX, y + 4, filled, 8)
            end
        end
    end

    -- Controls hint - centered at bottom
    love.graphics.setFont(AssetManager.fonts.small)
    love.graphics.setColor(0.4, 0.3, 0.5, 1)
    local hintY = sh - 40 * scale
    local hintText = self.state == MENU_STATES.KEY_BINDING
        and self:t('controls_press_key')
        or self:t('general_navigate')
    local hintW = AssetManager.fonts.small:getWidth(hintText)
    love.graphics.print(hintText, sw/2 - hintW/2, hintY)

    -- Version info - bottom right
    love.graphics.setColor(0.3, 0.2, 0.4, 1)
    love.graphics.print(self:t('general_version'), sw - 80 * scale, sh - 20 * scale)

    -- Transition overlay
    if self.transitionAlpha > 0 then
        love.graphics.setColor(0, 0, 0, self.transitionAlpha)
        love.graphics.rectangle('fill', 0, 0, sw, sh)
    end
end

function Menu:openPause()
    self.previousState = 'playing'
    self.state = MENU_STATES.PAUSE
    self:buildPauseMenu()
end

function Menu:isOpen()
    return self.state ~= 'playing'
end

function Menu:getState()
    return self.state
end

function Menu:setState(state)
    self.state = state
end

return Menu