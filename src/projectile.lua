-- Projectile System
-- Handles player and enemy projectiles

local Projectile = {}
Projectile.__index = Projectile

local AssetManager = require 'src.asset_manager'
local Settings = require 'src.settings'

function Projectile:new(x, y, dirX, dirY, speed, damage, owner, weaponType)
    local self = setmetatable({}, Projectile)
    self.x = x
    self.y = y
    self.dirX = dirX
    self.dirY = dirY
    self.speed = speed or 400
    self.damage = damage or 1
    self.owner = owner -- 'player' or 'enemy'
    self.weaponType = weaponType or 'gun'
    self.w = 8
    self.h = 8
    self.lifetime = 0
    self.maxLifetime = 2.0
    self.dead = false
    self.pierce = 0
    self.hitEntities = {}
    return self
end

function Projectile:update(dt, world)
    self.x = self.x + self.dirX * self.speed * dt
    self.y = self.y + self.dirY * self.speed * dt
    self.lifetime = self.lifetime + dt

    if self.lifetime >= self.maxLifetime then
        self.dead = true
        return
    end

    -- Check collision with world bounds
    if self.x < 0 or self.x > world.width or self.y < 0 or self.y > world.height then
        self.dead = true
        return
    end

    -- Check collision with tiles
    local tx = math.floor(self.x / world.tileSize)
    local ty = math.floor(self.y / world.tileSize)
    if world:isSolid(tx, ty) then
        self:onHit(world)
        return
    end

    -- Check collision with entities
    for _, e in ipairs(world.entities) do
        if e ~= self.owner and e.health and not self.hitEntities[e] then
            local ex, ey = e.x, e.y
            if e.getCenter then ex, ey = e:getCenter() end
            local ew, eh = e.w or 16, e.h or 16
            if self.x > ex - ew/2 and self.x < ex + ew/2 and
               self.y > ey - eh/2 and self.y < ey + eh/2 then
                self:onEntityHit(e, world)
            end
        end
    end
end

function Projectile:onEntityHit(entity, world)
    local knockbackX = self.dirX * 50
    local knockbackY = self.dirY * 50
    local killed = entity:takeDamage(self.damage, {x = knockbackX, y = knockbackY})

    self.hitEntities[entity] = true

    -- Create hit effect using particle system
    if world.particles then
        local angle = math.atan2(self.dirY, self.dirX)
        world.particles:hitSpark(self.x, self.y, angle)
        if entity.type and entity.type:match('enemy') then
            world.particles:blood(self.x, self.y, angle + math.pi)
        end
    end

    if self.pierce > 0 then
        self.pierce = self.pierce - 1
    else
        self.dead = true
    end
end

function Projectile:onHit(world)
    if world.particles then
        local angle = math.atan2(self.dirY, self.dirX)
        world.particles:hitSpark(self.x, self.y, angle)
    end
    self.dead = true
end

function Projectile:draw()
    love.graphics.setColor(1, 1, 1, 1)
    local img = AssetManager.images.projectile
    love.graphics.draw(img, self.x - 4, self.y - 4)
end

-- Sword slash (melee attack hitbox)
local Slash = {}
Slash.__index = Slash

function Slash:new(x, y, w, h, dirX, dirY, damage, owner)
    local self = setmetatable({}, Slash)
    self.x = x
    self.y = y
    self.w = w
    self.h = h
    self.dirX = dirX
    self.dirY = dirY
    self.damage = damage
    self.owner = owner
    self.timer = 0
    self.duration = 0.15
    self.dead = false
    self.hitEntities = {}
    return self
end

function Slash:update(dt, world)
    self.timer = self.timer + dt
    if self.timer >= self.duration then
        self.dead = true
        return
    end

    -- Check collision with entities
    for _, e in ipairs(world.entities) do
        if e ~= self.owner and e.health and not self.hitEntities[e] then
            local ex, ey = e.x, e.y
            if e.getCenter then ex, ey = e:getCenter() end
            local ew, eh = e.w or 16, e.h or 16
            if self.x < ex + ew/2 and self.x + self.w > ex - ew/2 and
               self.y < ey + eh/2 and self.y + self.h > ey - eh/2 then
                self:onEntityHit(e, world)
            end
        end
    end
end

function Slash:onEntityHit(entity, world)
    local knockbackX = self.dirX * 100
    local knockbackY = self.dirY * 100
    entity:takeDamage(self.damage, {x = knockbackX, y = knockbackY})
    self.hitEntities[entity] = true
    world:addParticle(HitEffect:new(entity.x, entity.y))
end

function Slash:draw()
    if Settings and Settings.data and Settings.data.gameplay and Settings.data.gameplay.show_hitboxes then
        love.graphics.setColor(1, 0.5, 0, 0.5)
        love.graphics.rectangle('line', self.x, self.y, self.w, self.h)
    end
end

-- Hit effect particle
HitEffect = {}
HitEffect.__index = HitEffect

function HitEffect:new(x, y)
    local self = setmetatable({}, HitEffect)
    self.x = x
    self.y = y
    self.timer = 0
    self.duration = 0.2
    self.dead = false
    self.scale = 1
    return self
end

function HitEffect:update(dt)
    self.timer = self.timer + dt
    self.scale = 1 + (self.timer / self.duration) * 2
    if self.timer >= self.duration then
        self.dead = true
    end
end

function HitEffect:draw()
    local alpha = 1 - (self.timer / self.duration)
    love.graphics.setColor(1, 0.4, 0.6, alpha)
    love.graphics.draw(AssetManager.images.hit_effect,
        self.x - 8, self.y - 8,
        0, self.scale, self.scale)
end

return {
    Projectile = Projectile,
    Slash = Slash,
    HitEffect = HitEffect
}