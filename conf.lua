-- LÖVE Configuration File
-- Runs before main.lua, sets up window and modules

function love.conf(t)
    t.identity = "hyper_light_drifter_love"    -- Save directory name
    t.version = "11.4"                         -- LÖVE version
    t.console = false                          -- Attach console (Windows only)
    t.accelerometerjoystick = false            -- Enable accelerometer on iOS/Android
    t.externalstorage = false                  -- External storage on Android
    t.gammacorrect = false                     -- Gamma-correct rendering

    -- Window settings
    t.window.title = "Teste"
    t.window.icon = nil                        -- Path to icon (optional)
    t.window.width = 1280
    t.window.height = 720
    t.window.minwidth = 426
    t.window.minheight = 240
    t.window.fullscreen = false
    t.window.fullscreentype = "desktop"        -- "desktop" or "exclusive"
    t.window.vsync = 1                         -- 1 = enabled, 0 = disabled
    t.window.msaa = 0                          -- Multisample anti-aliasing
    t.window.depth = 0                         -- Depth buffer bits
    t.window.stencil = 0                       -- Stencil buffer bits
    t.window.display = 1                       -- Monitor index
    t.window.resizable = true                  -- Allow window resize
    t.window.highdpi = false                   -- High DPI mode (Retina)
    t.window.usedpiscale = true                -- Auto DPI scaling

    -- Modules (disable unused for slight performance gain)
    t.modules.audio = true
    t.modules.data = true
    t.modules.event = true
    t.modules.font = true
    t.modules.graphics = true
    t.modules.image = true
    t.modules.joystick = true
    t.modules.keyboard = true
    t.modules.math = true
    t.modules.mouse = true
    t.modules.physics = false                  -- Not using Box2D
    t.modules.sound = true
    t.modules.system = true
    t.modules.thread = true
    t.modules.timer = true
    t.modules.touch = true
    t.modules.video = false
    t.modules.window = true
end