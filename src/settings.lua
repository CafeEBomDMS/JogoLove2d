-- Settings Manager
-- Handles game settings: controls, audio, video

local Settings = {}
Settings.__index = Settings

local DEFAULT_SETTINGS = {
    video = {
        fullscreen = false,
        vsync = true,
        scale = 3,
        screen_width = 1280,
        screen_height = 720,
        game_width = 426,
        game_height = 240,
    },
    audio = {
        master_volume = 0.8,
        music_volume = 0.7,
        sfx_volume = 0.8,
    },
    controls = {
        keyboard = {
            up = 'w',
            down = 's',
            left = 'a',
            right = 'd',
            dash = 'lshift',
            attack = 'j',
            interact = 'k',
            menu = 'escape',
            pause = 'p',
        },
        gamepad = {
            up = 'dpup',
            down = 'dpdown',
            left = 'dpleft',
            right = 'dpright',
            dash = 'a',
            attack = 'x',
            interact = 'y',
            menu = 'start',
            pause = 'back',
        }
    },
    gameplay = {
        show_hitboxes = false,
        show_fps = false,
        language = 'pt-BR',
    }
}

local SETTINGS_FILE = 'settings.json'

function Settings:new()
    local self = setmetatable({}, Settings)
    self.data = {}
    self:resetToDefaults()
    return self
end

function Settings:resetToDefaults()
    self.data = {}
    for category, values in pairs(DEFAULT_SETTINGS) do
        self.data[category] = {}
        for key, value in pairs(values) do
            if type(value) == 'table' then
                self.data[category][key] = {}
                for k, v in pairs(value) do
                    self.data[category][key][k] = v
                end
            else
                self.data[category][key] = value
            end
        end
    end
end

function Settings:load()
    local success, data = pcall(function()
        if love.filesystem.getInfo(SETTINGS_FILE) then
            local content = love.filesystem.read(SETTINGS_FILE)
            return json.decode(content)
        end
        return nil
    end)

    if success and data then
        -- Merge loaded settings with defaults (for new settings added in updates)
        self:mergeDefaults(data)
        self.data = data
    else
        self:resetToDefaults()
    end

    self:applyVideoSettings()
    self:applyAudioSettings()

    -- Initialize i18n language
    local I18n = require 'src.i18n'
    I18n:setLanguage(self.data.gameplay.language)
end

function Settings:mergeDefaults(loaded)
    for category, values in pairs(DEFAULT_SETTINGS) do
        if not loaded[category] then
            loaded[category] = {}
        end
        for key, value in pairs(values) do
            if type(value) == 'table' then
                if not loaded[category][key] then
                    loaded[category][key] = {}
                end
                for k, v in pairs(value) do
                    if loaded[category][key][k] == nil then
                        loaded[category][key][k] = v
                    end
                end
            elseif loaded[category][key] == nil then
                loaded[category][key] = value
            end
        end
    end
end

function Settings:save()
    local content = json.encode(self.data)
    love.filesystem.write(SETTINGS_FILE, content)
end

function Settings:applyVideoSettings()
    local v = self.data.video
    love.window.setMode(v.screen_width, v.screen_height, {
        fullscreen = v.fullscreen,
        vsync = v.vsync,
        resizable = true,
        minwidth = v.game_width,
        minheight = v.game_height,
    })
end

function Settings:applyAudioSettings()
    local a = self.data.audio
    love.audio.setVolume(a.master_volume)
end

function Settings:get(category, key, subkey)
    if subkey then
        return self.data[category] and self.data[category][key] and self.data[category][key][subkey]
    end
    return self.data[category] and self.data[category][key]
end

function Settings:set(category, key, value, subkey)
    if subkey then
        if not self.data[category] then self.data[category] = {} end
        if not self.data[category][key] then self.data[category][key] = {} end
        self.data[category][key][subkey] = value
    else
        if not self.data[category] then self.data[category] = {} end
        self.data[category][key] = value
    end

    if category == 'video' then
        self:applyVideoSettings()
    elseif category == 'audio' then
        self:applyAudioSettings()
    end
end

function Settings:getControl(action, device)
    device = device or 'keyboard'
    return self.data.controls[device][action]
end

function Settings:setControl(action, key, device)
    device = device or 'keyboard'
    self.data.controls[device][action] = key
end

function Settings:isActionPressed(action)
    local kb = self.data.controls.keyboard
    local gp = self.data.controls.gamepad

    if love.keyboard.isDown(kb[action]) then return true end

    if self.joystick then
        if self.joystick:isGamepadDown(gp[action]) then return true end
    end

    return false
end

-- JSON helper (simple implementation)
json = {}
function json.encode(t)
    local function encodeValue(v)
        local t = type(v)
        if t == 'string' then
            return '"' .. v:gsub('"', '\\"') .. '"'
        elseif t == 'number' or t == 'boolean' then
            return tostring(v)
        elseif t == 'table' then
            local isArray = true
            local maxIndex = 0
            for k, _ in pairs(v) do
                if type(k) ~= 'number' or k <= 0 or k % 1 ~= 0 then
                    isArray = false
                    break
                end
                if k > maxIndex then maxIndex = k end
            end
            if isArray and maxIndex > 0 and maxIndex == #v then
                local parts = {}
                for i = 1, maxIndex do
                    parts[i] = encodeValue(v[i])
                end
                return '[' .. table.concat(parts, ',') .. ']'
            else
                local parts = {}
                for k, val in pairs(v) do
                    table.insert(parts, '"' .. k .. '":' .. encodeValue(val))
                end
                return '{' .. table.concat(parts, ',') .. '}'
            end
        end
        return 'null'
    end
    return encodeValue(t)
end

function json.decode(str)
    local pos = 1
    local function skipWhitespace()
        while pos <= #str and str:sub(pos, pos):match('%s') do
            pos = pos + 1
        end
    end

    local function parseValue()
        skipWhitespace()
        local c = str:sub(pos, pos)
        if c == '{' then return parseObject()
        elseif c == '[' then return parseArray()
        elseif c == '"' then return parseString()
        elseif c:match('[%-%d]') then return parseNumber()
        elseif str:sub(pos, pos + 3) == 'true' then pos = pos + 4; return true
        elseif str:sub(pos, pos + 4) == 'false' then pos = pos + 5; return false
        elseif str:sub(pos, pos + 3) == 'null' then pos = pos + 4; return nil
        end
    end

    function parseObject()
        pos = pos + 1
        local obj = {}
        skipWhitespace()
        if str:sub(pos, pos) == '}' then pos = pos + 1; return obj end
        while true do
            skipWhitespace()
            local key = parseString()
            skipWhitespace()
            pos = pos + 1 -- skip :
            local val = parseValue()
            obj[key] = val
            skipWhitespace()
            if str:sub(pos, pos) == '}' then pos = pos + 1; break end
            pos = pos + 1 -- skip ,
        end
        return obj
    end

    function parseArray()
        pos = pos + 1
        local arr = {}
        skipWhitespace()
        if str:sub(pos, pos) == ']' then pos = pos + 1; return arr end
        while true do
            table.insert(arr, parseValue())
            skipWhitespace()
            if str:sub(pos, pos) == ']' then pos = pos + 1; break end
            pos = pos + 1 -- skip ,
        end
        return arr
    end

    function parseString()
        pos = pos + 1
        local start = pos
        while pos <= #str do
            local c = str:sub(pos, pos)
            if c == '"' then
                local s = str:sub(start, pos - 1)
                pos = pos + 1
                return s:gsub('\\"', '"')
            elseif c == '\\' then
                pos = pos + 2
            else
                pos = pos + 1
            end
        end
        return ''
    end

    function parseNumber()
        local start = pos
        while pos <= #str and str:sub(pos, pos):match('[%d%.%-%+eE]') do
            pos = pos + 1
        end
        return tonumber(str:sub(start, pos - 1))
    end

    return parseValue()
end

return Settings:new()