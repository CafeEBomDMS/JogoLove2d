function love.conf(t)
    t.identity = "sprite_generator"
    t.version = "11.5"
    t.console = true
    t.window.width = 800
    t.window.height = 600
    t.window.title = "Sprite Generator"
    t.window.resizable = false
    t.modules.joystick = false
    t.modules.physics = false
    t.modules.video = false
end