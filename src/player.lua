-- Player Entity
-- Handles movement, combat, inventory, and stats

local Player = {}
Player.__index = Player

local Settings = require 'src.settings'
local AssetManager = require 'src.asset_manager'
local Projectile = require 'src.projectile'

function Player:new(x, y)
    local self = setmetatable({}, Player)

    -- Position & Physics
    self.x = x
    self.y = y
    self.w = 12
    self.h = 20
    self.velX = 0
    self.velY = 0
    self.speed = 120
    self.maxSpeed = 120

    -- State
    self.state = 'idle' -- idle, walk, dash, attack, hit, dead
    self.facing = 1 -- 1 = right, -1 = left
    self.isGrounded = true

    -- Stats
    self.maxHealth = 5
    self.health = 5
    self.maxEnergy = 3
    self.energy = 3
    self.energyRegen = 0.5 -- per second
    self.energyRegenDelay = 0
    self.energyRegenDelayMax = 1.0

    -- Combat
    self.weapon = 'sword' -- sword, gun
    self.attackCooldown = 0
    self.attackDuration = 0.25
    self.attackTimer = 0
    self.comboCount = 0
    self.comboTimer = 0
    self.comboWindow = 0.5

    -- Dash
    self.dashSpeed = 400
    self.dashDuration = 0.15
    self.dashTimer = 0
    self.dashCooldown = 0.3
    self.dashCooldownTimer = 0
    self.dashCost = 1
    self.isDashing = false
    self.dashDirection = {x = 0, y = 0}
    self.invincible = false
    self.invincibleTimer = 0
    self.invincibleDuration = 0.5

    -- Animation
    self.animTimer = 0
    self.animFrame = 1
    self.currentAnim = 'idle'

    -- Input buffering
    self.inputBuffer = {
        attack = 0,
        dash = 0,
        interact = 0
    }
    self.inputBufferTime = 0.1

    -- Invincibility frames after hit
    self.hitFlashTimer = 0
    self.hitFlashDuration = 0.1

    -- Items/Upgrades
    self.items = {}
    self.upgrades = {
        dashDistance = 1.0,
        attackDamage = 1.0,
        attackSpeed = 1.0,
        healthRegen = 0,
        energyEfficiency = 1.0,
    }

    return self
end

function Player:update(dt, input, world)
    self:handleInput(input)
    self:updatePhysics(dt, world)
    self:updateTimers(dt)
    self:updateAnimation(dt)
    self:regenerateEnergy(dt)
end

function Player:handleInput(input)
    -- Movement input using action mapping (supports remapped keys/gamepad)
    local moveX, moveY = 0, 0
    if input:actionDown('up') then moveY = moveY - 1 end
    if input:actionDown('down') then moveY = moveY + 1 end
    if input:actionDown('left') then moveX = moveX - 1 end
    if input:actionDown('right') then moveX = moveX + 1 end

    -- Normalize diagonal movement
    if moveX ~= 0 and moveY ~= 0 then
        local len = math.sqrt(moveX*moveX + moveY*moveY)
        moveX = moveX / len
        moveY = moveY / len
    end

    -- Store move direction for dash
    if moveX ~= 0 or moveY ~= 0 then
        self.lastMoveDir = {x = moveX, y = moveY}
    end

    -- Handle states
    if self.state == 'idle' or self.state == 'walk' then
        if moveX ~= 0 or moveY ~= 0 then
            self.velX = moveX * self.speed
            self.velY = moveY * self.speed
            self:setState('walk')
            if moveX ~= 0 then self.facing = moveX > 0 and 1 or -1 end
        else
            self.velX = 0
            self.velY = 0
            self:setState('idle')
        end

        -- Dash input
        if input:actionPressed('dash') and self.dashCooldownTimer <= 0 and self.energy >= self.dashCost then
            self:startDash()
        end

        -- Attack input
        if input:actionPressed('attack') and self.attackCooldown <= 0 then
            if self.weapon ~= 'gun' or self.energy >= 0.5 then
                self:startAttack()
            end
        end

    elseif self.state == 'dash' then
        -- Dash movement handled in physics

    elseif self.state == 'attack' then
        -- Locked during attack animation
        self.velX = self.velX * 0.9
        self.velY = self.velY * 0.9
    end

    -- Gamepad movement is now handled via input:actionDown in the movement section above
    -- Dash/Attack via gamepad also handled via input:actionPressed
end

function Player:startDash()
    local dir = self.lastMoveDir or {x = self.facing, y = 0}
    local len = math.sqrt(dir.x*dir.x + dir.y*dir.y)
    if len > 0 then
        dir.x = dir.x / len
        dir.y = dir.y / len
    else
        dir.x = self.facing
        dir.y = 0
    end

    self.dashDirection = dir
    self.dashTimer = self.dashDuration
    self.dashCooldownTimer = self.dashCooldown
    self.energy = self.energy - self.dashCost
    self.energyRegenDelay = self.energyRegenDelayMax
    self:setState('dash')
    self.invincible = true
    self.invincibleTimer = self.invincibleDuration

    -- Emit dash particles
    if self.particles then
        self.particles:dashTrail(self.x, self.y, dir.x, dir.y)
    end
end

function Player:startAttack()
    self.attackTimer = self.attackDuration
    self.attackCooldown = 0.3 / self.upgrades.attackSpeed
    self:setState('attack')

    -- Create attack based on weapon
    if self.world then
        if self.weapon == 'sword' then
            self:createSwordSlash()
        elseif self.weapon == 'gun' then
            self:createProjectile()
        end
    end

    -- Combo system
    if self.comboTimer > 0 then
        self.comboCount = self.comboCount + 1
    else
        self.comboCount = 1
    end
    self.comboTimer = self.comboWindow
end

function Player:createSwordSlash()
    local ax, ay, aw, ah = self:getAttackHitbox()
    local slash = Projectile.Slash:new(ax, ay, aw, ah, self.facing, 0, 1 * self.upgrades.attackDamage, self)
    self.world:addProjectile(slash)
end

function Player:createProjectile()
    local px = self.x + self.facing * 14
    local py = self.y - 2
    local proj = Projectile.Projectile:new(px, py, self.facing, 0, 500, 1 * self.upgrades.attackDamage, self, 'gun')
    self.world:addProjectile(proj)
    self.energy = math.max(0, self.energy - 0.5)
    self.energyRegenDelay = self.energyRegenDelayMax
end

function Player:updatePhysics(dt, world)
    if self.state == 'dash' then
        self.velX = self.dashDirection.x * self.dashSpeed * self.upgrades.dashDistance
        self.velY = self.dashDirection.y * self.dashSpeed * self.upgrades.dashDistance
        self.dashTimer = self.dashTimer - dt
        if self.dashTimer <= 0 then
            self:setState('idle')
        end
    elseif self.state == 'attack' then
        self.attackTimer = self.attackTimer - dt
        if self.attackTimer <= 0 then
            self:setState('idle')
        end
    end

    -- Apply velocity
    local newX = self.x + self.velX * dt
    local newY = self.y + self.velY * dt

    -- Collision with world (simple AABB)
    if world then
        newX, newY = world:resolveCollision(self.x, self.y, newX, newY, self.w, self.h)
    end

    self.x = newX
    self.y = newY
end

function Player:updateTimers(dt)
    if self.attackCooldown > 0 then self.attackCooldown = self.attackCooldown - dt end
    if self.dashCooldownTimer > 0 then self.dashCooldownTimer = self.dashCooldownTimer - dt end
    if self.comboTimer > 0 then self.comboTimer = self.comboTimer - dt else self.comboCount = 0 end
    if self.invincibleTimer > 0 then self.invincibleTimer = self.invincibleTimer - dt; if self.invincibleTimer <= 0 then self.invincible = false end end
    if self.hitFlashTimer > 0 then
        self.hitFlashTimer = self.hitFlashTimer - dt
        if self.hitFlashTimer <= 0 and self.state == 'hit' then
            self:setState('idle')
        end
    end
    if self.energyRegenDelay > 0 then self.energyRegenDelay = self.energyRegenDelay - dt end
end

function Player:regenerateEnergy(dt)
    if self.energy < self.maxEnergy and self.energyRegenDelay <= 0 then
        self.energy = math.min(self.maxEnergy, self.energy + self.energyRegen * dt * self.upgrades.energyEfficiency)
    end
end

function Player:updateAnimation(dt)
    local anim = self.currentAnim
    if anim == 'walk' then
        self.animTimer = self.animTimer + dt * 10
        self.animFrame = math.floor(self.animTimer) % 2 + 1
    elseif anim == 'idle' then
        self.animTimer = self.animTimer + dt * 2
        self.animFrame = math.floor(self.animTimer) % 4 + 1
    elseif anim == 'dash' then
        self.animFrame = 1
    elseif anim == 'attack' then
        self.animFrame = math.floor((self.attackDuration - self.attackTimer) / self.attackDuration * 3) + 1
    end
end

function Player:setState(newState)
    if self.state ~= newState then
        self.state = newState
        self.animTimer = 0
        self.animFrame = 1
        self.currentAnim = newState
    end
end

function Player:takeDamage(amount, knockbackDir)
    if self.invincible or self.state == 'dead' then return false end

    self.health = self.health - amount
    self.hitFlashTimer = self.hitFlashDuration
    self.invincible = true
    self.invincibleTimer = self.invincibleDuration

    if knockbackDir then
        self.velX = knockbackDir.x * 200
        self.velY = knockbackDir.y * 200
    end

    if self.health <= 0 then
        self:die()
    else
        self:setState('hit')
    end
    return true
end

function Player:heal(amount)
    self.health = math.min(self.maxHealth, self.health + amount)
end

function Player:addEnergy(amount)
    self.energy = math.min(self.maxEnergy, self.energy + amount)
end

function Player:die()
    self:setState('dead')
    self.velX = 0
    self.velY = 0
end

function Player:draw()
    love.graphics.push()
    love.graphics.translate(self.x, self.y)
    love.graphics.scale(self.facing, 1)

    -- Hit flash effect
    if self.hitFlashTimer > 0 then
        love.graphics.setColor(1, 1, 1, self.hitFlashTimer / self.hitFlashDuration)
    elseif self.invincible and math.floor(love.timer.getTime() * 10) % 2 == 0 then
        love.graphics.setColor(1, 1, 1, 0.5)
    else
        love.graphics.setColor(1, 1, 1, 1)
    end

    -- Draw player sprite
    local img = AssetManager.images.player
    if self.state == 'dash' then
        img = AssetManager.images.player_dash
    end
    love.graphics.draw(img, -self.w/2, -self.h/2)

    -- Draw weapon during attack
    if self.state == 'attack' then
        self:drawWeapon()
    end

    -- Dash trail effect
    if self.state == 'dash' then
        love.graphics.setColor(0.9, 0.3, 0.5, 0.5)
        love.graphics.draw(AssetManager.images.dash_effect, -16, -16)
    end

    love.graphics.pop()

    -- Debug hitbox
    if Settings.data.gameplay.show_hitboxes then
        love.graphics.setColor(1, 0, 0, 0.5)
        love.graphics.rectangle('line', self.x - self.w/2, self.y - self.h/2, self.w, self.h)

        -- Attack hitbox
        if self.state == 'attack' then
            local ax, ay, aw, ah = self:getAttackHitbox()
            love.graphics.setColor(1, 0.5, 0, 0.5)
            love.graphics.rectangle('line', ax, ay, aw, ah)
        end
    end
end

function Player:drawWeapon()
    local weaponImg = AssetManager.images[self.weapon]
    if not weaponImg then return end

    local offsetX = self.facing > 0 and 10 or -10
    local offsetY = -4
    local rotation = 0

    if self.weapon == 'sword' then
        rotation = self.facing > 0 and -math.pi/4 or math.pi/4
        if self.comboCount >= 2 then rotation = rotation * 1.5 end
        if self.comboCount >= 3 then rotation = rotation * -1 end
    end

    love.graphics.push()
    love.graphics.translate(self.x + offsetX, self.y + offsetY)
    love.graphics.rotate(rotation)
    love.graphics.draw(weaponImg, -weaponImg:getWidth()/2, -weaponImg:getHeight()/2)
    love.graphics.pop()
end

function Player:getAttackHitbox()
    local range = self.weapon == 'sword' and 20 or 100
    local width = self.weapon == 'sword' and 24 or 16
    local height = self.weapon == 'sword' and 16 or 8

    local x = self.facing > 0 and (self.x + self.w/2) or (self.x - self.w/2 - range)
    local y = self.y - height/2

    return x, y, range, height
end

function Player:getCenter()
    return self.x, self.y
end

function Player:addItem(item)
    table.insert(self.items, item)
    self:applyItem(item)
end

function Player:applyItem(item)
    if item.type == 'upgrade' then
        if self.upgrades[item.stat] then
            self.upgrades[item.stat] = self.upgrades[item.stat] * item.multiplier
        end
    elseif item.type == 'health' then
        self.maxHealth = self.maxHealth + (item.amount or 1)
        self.health = self.maxHealth
    elseif item.type == 'energy' then
        self.maxEnergy = self.maxEnergy + (item.amount or 1)
        self.energy = self.maxEnergy
    end
end

return Player