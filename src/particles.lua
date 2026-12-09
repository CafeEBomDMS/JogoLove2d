-- Particle System
-- Handles visual effects: dash trails, hit particles, ambient particles

local Particles = {}
Particles.__index = Particles

local AssetManager = require 'src.asset_manager'

-- Particle types
local PARTICLE_TYPES = {
    dash_trail = {
        lifetime = 0.3,
        size = {8, 4},
        color = {{0.9, 0.3, 0.5, 0.8}, {0.9, 0.3, 0.5, 0}},
        gravity = 0,
        friction = 0.95,
    },
    hit_spark = {
        lifetime = 0.4,
        size = {4, 8},
        color = {{1, 0.5, 0.6, 1}, {1, 0.3, 0.4, 0}},
        gravity = 50,
        friction = 0.9,
        spread = math.pi * 2,
        speed = {100, 200},
    },
    energy_pickup = {
        lifetime = 0.8,
        size = {6, 12},
        color = {{0.3, 0.7, 1, 1}, {0.3, 0.7, 1, 0}},
        gravity = -30,
        friction = 0.98,
    },
    blood = {
        lifetime = 0.6,
        size = {3, 6},
        color = {{0.8, 0.1, 0.2, 1}, {0.5, 0.05, 0.1, 0}},
        gravity = 100,
        friction = 0.95,
        spread = math.pi,
        speed = {50, 150},
    },
    ambient = {
        lifetime = 5,
        size = {1, 3},
        color = {{0.4, 0.2, 0.5, 0.3}, {0.4, 0.2, 0.5, 0}},
        gravity = 0,
        friction = 0.99,
        speed = {5, 20},
    },
}

function Particles:new()
    local self = setmetatable({}, Particles)
    self.particles = {}
    self.emitters = {}
    return self
end

function Particles:emit(typeName, x, y, params)
    local ptype = PARTICLE_TYPES[typeName]
    if not ptype then return end

    local count = params and params.count or 1
    for i = 1, count do
        local p = {}
        p.type = typeName
        p.x = x + (params and params.offsetX or 0)
        p.y = y + (params and params.offsetY or 0)
        p.lifetime = ptype.lifetime * (0.8 + math.random() * 0.4)
        p.maxLifetime = p.lifetime
        p.age = 0

        -- Velocity
        if ptype.spread then
            local angle = (params and params.angle or 0) + (math.random() - 0.5) * ptype.spread
            local speed = ptype.speed and (ptype.speed[1] + math.random() * (ptype.speed[2] - ptype.speed[1])) or 0
            p.velX = math.cos(angle) * speed
            p.velY = math.sin(angle) * speed
        else
            p.velX = (params and params.velX or 0) + (math.random() - 0.5) * 20
            p.velY = (params and params.velY or 0) + (math.random() - 0.5) * 20
        end

        -- Size
        p.size = ptype.size[1] + math.random() * (ptype.size[2] - ptype.size[1])
        p.startSize = p.size

        -- Color
        p.startColor = ptype.color[1]
        p.endColor = ptype.color[2]

        -- Physics
        p.gravity = ptype.gravity
        p.friction = ptype.friction

        table.insert(self.particles, p)
    end
end

function Particles:update(dt)
    for i = #self.particles, 1, -1 do
        local p = self.particles[i]
        p.age = p.age + dt

        if p.age >= p.lifetime then
            table.remove(self.particles, i)
        else
            -- Physics
            p.velY = p.velY + p.gravity * dt
            p.velX = p.velX * p.friction
            p.velY = p.velY * p.friction

            p.x = p.x + p.velX * dt
            p.y = p.y + p.velY * dt

            -- Size interpolation
            local progress = p.age / p.lifetime
            p.size = p.startSize * (1 - progress * 0.5)
        end
    end

    -- Update emitters
    for i = #self.emitters, 1, -1 do
        local e = self.emitters[i]
        e.timer = e.timer + dt
        if e.timer >= e.interval then
            e.timer = 0
            self:emit(e.type, e.x, e.y, e.params)
        end
        if e.duration and e.timer > e.duration then
            table.remove(self.emitters, i)
        end
    end
end

function Particles:draw()
    for _, p in ipairs(self.particles) do
        local progress = p.age / p.lifetime
        local alpha = 1 - progress

        -- Interpolate color
        local r = p.startColor[1] + (p.endColor[1] - p.startColor[1]) * progress
        local g = p.startColor[2] + (p.endColor[2] - p.startColor[2]) * progress
        local b = p.startColor[3] + (p.endColor[3] - p.startColor[3]) * progress
        local a = (p.startColor[4] or 1) + ((p.endColor[4] or 0) - (p.startColor[4] or 1)) * progress
        a = a * alpha

        love.graphics.setColor(r, g, b, a)

        -- Draw as circle or rectangle
        if p.type == 'ambient' then
            love.graphics.rectangle('fill', p.x, p.y, p.size, p.size)
        else
            love.graphics.circle('fill', p.x, p.y, p.size)
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
end

-- Convenience functions
function Particles:dashTrail(x, y, dirX, dirY)
    self:emit('dash_trail', x, y, {
        count = 3,
        velX = -dirX * 50,
        velY = -dirY * 50,
    })
end

function Particles:hitSpark(x, y, angle)
    self:emit('hit_spark', x, y, {
        count = 8,
        angle = angle,
    })
end

function Particles:energyPickup(x, y)
    self:emit('energy_pickup', x, y, {count = 5})
end

function Particles:blood(x, y, angle)
    self:emit('blood', x, y, {
        count = 6,
        angle = angle,
    })
end

function Particles:addAmbientEmitter(x, y, radius, interval)
    table.insert(self.emitters, {
        type = 'ambient',
        x = x,
        y = y,
        interval = interval or 0.5,
        timer = 0,
        params = {offsetX = -radius/2, offsetY = -radius/2},
    })
end

return Particles