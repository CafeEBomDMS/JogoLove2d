-- Enemy System
-- Basic enemy AI for testing combat

local Enemy = {}
Enemy.__index = Enemy

local AssetManager = require 'src.asset_manager'
local Settings = require 'src.settings'

function Enemy:new(x, y, type)
    local self = setmetatable({}, Enemy)
    self.x = x
    self.y = y
    self.type = type or 'basic'
    self.w = 16
    self.h = 16
    self.velX = 0
    self.velY = 0
    self.speed = 60
    self.maxSpeed = 60

    -- Stats
    self.maxHealth = 3
    self.health = 3
    self.damage = 1
    self.knockbackResistance = 0.5

    -- AI
    self.state = 'idle' -- idle, chase, attack, hit, dead
    self.target = nil
    self.detectionRange = 200
    self.attackRange = 20
    self.attackCooldown = 1.0
    self.attackTimer = 0
    self.wanderTimer = 0
    self.wanderDir = {x = 0, y = 0}

    -- Visual
    self.color = {0.8, 0.2, 0.3, 1}
    self.flashTimer = 0
    self.dead = false

    return self
end

function Enemy:update(dt, input, world)
    if self.dead then return end

    self:updateTimers(dt)
    self:updateAI(dt, world)
    self:updatePhysics(dt, world)
end

function Enemy:updateTimers(dt)
    if self.attackTimer > 0 then self.attackTimer = self.attackTimer - dt end
    if self.flashTimer > 0 then self.flashTimer = self.flashTimer - dt end
    if self.wanderTimer > 0 then self.wanderTimer = self.wanderTimer - dt end
end

function Enemy:updateAI(dt, world)
    -- Find player target
    if not self.target and world and world.entities then
        for _, e in ipairs(world.entities) do
            if e.health and e ~= self and e.maxHealth and e.maxHealth > 0 then -- player
                self.target = e
                break
            end
        end
    end

    if self.target and self.target.health <= 0 then
        self.target = nil
    end

    if self.state == 'hit' then
        if self.flashTimer <= 0 then
            self.state = 'idle'
        end
        return
    end

    if self.target then
        local dx = self.target.x - self.x
        local dy = self.target.y - self.y
        local dist = math.sqrt(dx*dx + dy*dy)

        if dist < self.detectionRange then
            if dist < self.attackRange and self.attackTimer <= 0 then
                self.state = 'attack'
                self:attack()
            elseif dist < self.detectionRange then
                self.state = 'chase'
                -- Move towards player
                if dist > 0 then
                    self.velX = (dx / dist) * self.speed
                    self.velY = (dy / dist) * self.speed
                end
            end
        else
            self.state = 'idle'
            self:wander(dt)
        end
    else
        self:wander(dt)
    end
end

function Enemy:wander(dt)
    if self.wanderTimer <= 0 then
        self.wanderTimer = math.random(1, 3)
        local angle = math.random() * math.pi * 2
        self.wanderDir = {x = math.cos(angle), y = math.sin(angle)}
    end
    self.velX = self.wanderDir.x * self.speed * 0.3
    self.velY = self.wanderDir.y * self.speed * 0.3
end

function Enemy:attack()
    self.attackTimer = self.attackCooldown
    if self.target and self.target.takeDamage then
        local dx = self.target.x - self.x
        local dy = self.target.y - self.y
        local length = math.sqrt(dx * dx + dy * dy)
        if length > 0 then
            dx = dx / length
            dy = dy / length
        end
        self.target:takeDamage(self.damage, {x = dx, y = dy})
    end
end

function Enemy:updatePhysics(dt, world)
    local newX = self.x + self.velX * dt
    local newY = self.y + self.velY * dt

    if world then
        newX, newY = world:resolveCollision(self.x, self.y, newX, newY, self.w, self.h)
    end

    self.x = newX
    self.y = newY
end

function Enemy:takeDamage(amount, knockbackDir)
    if self.dead or self.state == 'hit' then return false end

    self.health = self.health - amount
    self.flashTimer = 0.15
    self.state = 'hit'

    if knockbackDir then
        local kb = 1 - self.knockbackResistance
        self.velX = knockbackDir.x * 150 * kb
        self.velY = knockbackDir.y * 150 * kb

        -- Emit blood particles
        if self.world and self.world.particles then
            local angle = math.atan2(knockbackDir.y, knockbackDir.x)
            self.world.particles:blood(self.x, self.y, angle + math.pi)
        end
    end

    if self.health <= 0 then
        self:die()
    end
    return true
end

function Enemy:die()
    self.dead = true
    self.state = 'dead'
    -- Drop energy
    if self.target and self.target.addEnergy then
        self.target:addEnergy(0.5)
    end
end

function Enemy:getCenter()
    return self.x, self.y
end

function Enemy:draw()
    love.graphics.push()
    love.graphics.translate(self.x, self.y)

    -- Hit flash
    if self.flashTimer > 0 then
        love.graphics.setColor(1, 1, 1, self.flashTimer / 0.15)
    else
        love.graphics.setColor(self.color)
    end

    -- Draw enemy as a simple rectangle with details
    love.graphics.rectangle('fill', -self.w/2, -self.h/2, self.w, self.h)

    -- Eyes
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.rectangle('fill', -4, -4, 3, 3)
    love.graphics.rectangle('fill', 1, -4, 3, 3)

    -- Health bar
    if self.health < self.maxHealth then
        local barW = 20
        local barH = 3
        love.graphics.setColor(0.2, 0.1, 0.15, 1)
        love.graphics.rectangle('fill', -barW/2, -self.h/2 - 6, barW, barH)
        love.graphics.setColor(0.9, 0.2, 0.3, 1)
        love.graphics.rectangle('fill', -barW/2, -self.h/2 - 6, barW * (self.health / self.maxHealth), barH)
    end

    love.graphics.pop()

    -- Debug hitbox
    if Settings and Settings.data and Settings.data.gameplay and Settings.data.gameplay.show_hitboxes then
        love.graphics.setColor(1, 0, 0, 0.5)
        love.graphics.rectangle('line', self.x - self.w/2, self.y - self.h/2, self.w, self.h)
    end
end

-- Spawner for testing
Enemy.Spawner = {}
Enemy.Spawner.__index = Enemy.Spawner

function Enemy.Spawner:new(world)
    local self = setmetatable({}, Enemy.Spawner)
    self.world = world
    self.spawnTimer = 0
    self.spawnInterval = 5
    self.maxEnemies = 10
    return self
end

function Enemy.Spawner:update(dt)
    self.spawnTimer = self.spawnTimer + dt
    if self.spawnTimer >= self.spawnInterval then
        self.spawnTimer = 0
        self:trySpawn()
    end
end

function Enemy.Spawner:trySpawn()
    -- Count existing enemies
    local count = 0
    for _, e in ipairs(self.world.entities) do
        if e.type and e.type:match('enemy') then
            count = count + 1
        end
    end
    if count >= self.maxEnemies then return end

    -- Spawn near player
    local player = nil
    for _, e in ipairs(self.world.entities) do
        if e.health and e.maxHealth and e.maxHealth > 0 and not e.type then
            player = e
            break
        end
    end

    if player then
        local angle = math.random() * math.pi * 2
        local dist = 200 + math.random() * 100
        local x = player.x + math.cos(angle) * dist
        local y = player.y + math.sin(angle) * dist

        -- Check if position is valid (not in wall)
        local tx = math.floor(x / self.world.tileSize)
        local ty = math.floor(y / self.world.tileSize)
        if not self.world:isSolid(tx, ty) then
            local enemy = Enemy:new(x, y, 'enemy_basic')
            self.world:addEntity(enemy)
        end
    end
end

return Enemy