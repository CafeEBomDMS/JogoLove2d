-- Asset Manager
-- Handles loading and managing all game assets (images, sounds, fonts)
-- Uses SpriteLoader for real assets with procedural fallback

local AssetManager = {}
AssetManager.__index = AssetManager

local SpriteLoader = require 'src.sprite_loader'

function AssetManager:new()
    local self = setmetatable({}, AssetManager)
    self.images = {}
    self.sounds = {}
    self.fonts = {}
    self.animations = {}
    self.spriteLoader = SpriteLoader
    return self
end

function AssetManager:load()
    self:loadRealAssets()
    self:registerProceduralFallbacks()
    self:createFonts()
    self:createAnimations()
    self.spriteLoader:reportMissing()
end

function AssetManager:loadRealAssets()
    -- Try to load real sprites, fall back to procedural
    self.images.player = self.spriteLoader:getPlayerSprite('idle') or self:createPlayerSprite()
    self.images.player_dash = self.spriteLoader:getPlayerSprite('dash') or self:createPlayerDashSprite()
    self.images.player_walk = self.spriteLoader:getPlayerSprite('walk') or self.images.player
    self.images.player_attack = self.spriteLoader:getPlayerSprite('attack') or self.images.player

    -- Player animations
    self.playerAnimations = {
        idle = self.spriteLoader:getPlayerAnimation('idle'),
        walk = self.spriteLoader:getPlayerAnimation('walk'),
        dash = self.spriteLoader:getPlayerAnimation('dash'),
        attack = self.spriteLoader:getPlayerAnimation('attack'),
    }

    -- Weapons
    self.images.sword = self.spriteLoader:getWeaponSprite('sword') or self:createSwordSprite()
    self.images.gun = self.spriteLoader:getWeaponSprite('gun') or self:createGunSprite()

    -- Effects
    self.images.dash_effect = self.spriteLoader:getUISprite('dash_effect') or self:createDashEffect()
    self.images.hit_effect = self.spriteLoader:getUISprite('hit_effect') or self:createHitEffect()
    self.images.projectile = self.spriteLoader:getWeaponSprite('projectile') or self:createProjectile()

    -- UI
    self.images.health_full = self.spriteLoader:getUISprite('health_full') or self:createHealthSprite(true)
    self.images.health_empty = self.spriteLoader:getUISprite('health_empty') or self:createHealthSprite(false)
    self.images.energy_full = self.spriteLoader:getUISprite('energy_full') or self:createEnergySprite(true)
    self.images.energy_empty = self.spriteLoader:getUISprite('energy_empty') or self:createEnergySprite(false)

    -- Background layers (parallax)
    self.images.bg_layer1 = self.spriteLoader:getBackgroundSprite(1) or self:createBackgroundLayer(1)
    self.images.bg_layer2 = self.spriteLoader:getBackgroundSprite(2) or self:createBackgroundLayer(2)
    self.images.bg_layer3 = self.spriteLoader:getBackgroundSprite(3) or self:createBackgroundLayer(3)

    -- Tiles
    self.images.tiles = self.spriteLoader:getTileSprite() or self:createTileSheet()

    -- Particles
    self.images.particle = self.spriteLoader:getParticleSprite() or self:createParticle()

    -- Enemy sprites (lazy loaded via spriteLoader when needed)
end

function AssetManager:registerProceduralFallbacks()
    self.spriteLoader:registerProceduralFallbacks({
        player = {
            idle = function() return self:createPlayerSprite() end,
            dash = function() return self:createPlayerDashSprite() end,
            idle_anim = function() return self.animations.player_idle end,
            walk_anim = function() return self.animations.player_walk end,
            dash_anim = function() return self.animations.player_dash end,
            attack_anim = function() return self.animations.player_attack end,
        },
        enemies = {
            basic_idle = function() return self:createBasicEnemySprite() end,
            basic_walk = function() return self:createBasicEnemySprite() end,
            basic_attack = function() return self:createBasicEnemySprite() end,
        },
        weapons = {
            sword = function() return self:createSwordSprite() end,
            gun = function() return self:createGunSprite() end,
            projectile = function() return self:createProjectile() end,
            sword_anim = function() return self.animations.sword_swing end,
        },
        ui = {
            health_full = function() return self:createHealthSprite(true) end,
            health_empty = function() return self:createHealthSprite(false) end,
            energy_full = function() return self:createEnergySprite(true) end,
            energy_empty = function() return self:createEnergySprite(false) end,
            dash_effect = function() return self:createDashEffect() end,
            hit_effect = function() return self:createHitEffect() end,
        },
        backgrounds = {
            layer_1 = function() return self:createBackgroundLayer(1) end,
            layer_2 = function() return self:createBackgroundLayer(2) end,
            layer_3 = function() return self:createBackgroundLayer(3) end,
        },
        tiles = {
            tileset = function() return self:createTileSheet() end,
        },
        particles = {
            particle = function() return self:createParticle() end,
        },
    })
end

-- Placeholder for enemy sprite creation (expand as needed)
function AssetManager:createBasicEnemySprite()
    local img = love.image.newImageData(16, 24)
    local colors = {
        body = {0.3, 0.1, 0.15, 1},
        accent = {0.9, 0.2, 0.3, 1},
        outline = {0.1, 0.05, 0.08, 1},
    }
    for y = 0, 23 do
        for x = 0, 15 do
            local c = nil
            if y >= 0 and y <= 3 and x >= 6 and x <= 9 then -- Head
                c = colors.body
                if y == 0 or y == 3 or x == 6 or x == 9 then c = colors.outline end
                if y == 1 and (x == 7 or x == 8) then c = colors.accent end
            elseif y >= 4 and y <= 15 and x >= 4 and x <= 11 then -- Body
                c = colors.body
                if y == 4 or y == 15 or x == 4 or x == 11 then c = colors.outline end
            elseif y >= 16 and y <= 23 then -- Legs
                if (x >= 5 and x <= 7) or (x >= 8 and x <= 10) then
                    c = colors.body
                    if y == 16 or y == 23 or x == 5 or x == 7 or x == 8 or x == 10 then c = colors.outline end
                end
            end
            if c then img:setPixel(x, y, c[1], c[2], c[3], c[4]) else img:setPixel(x, y, 0, 0, 0, 0) end
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createPlayerSprite()
    local img = love.image.newImageData(16, 24)
    -- Hyper Light Drifter style character - dark silhouette with neon accents
    local colors = {
        body = {0.1, 0.1, 0.15, 1},
        accent = {0.9, 0.3, 0.5, 1},  -- Pink/magenta accent
        highlight = {1, 0.6, 0.8, 1},
        outline = {0.05, 0.05, 0.1, 1},
    }

    for y = 0, 23 do
        for x = 0, 15 do
            local px, py = x, y
            local c = nil

            -- Head (4x4 at top center)
            if py >= 0 and py <= 3 and px >= 6 and px <= 9 then
                c = colors.body
                if py == 0 or py == 3 or px == 6 or px == 9 then c = colors.outline end
                if py == 1 and px == 7 then c = colors.accent end -- Eye
                if py == 1 and px == 8 then c = colors.accent end
            -- Body (8x12)
            elseif py >= 4 and py <= 15 and px >= 4 and px <= 11 then
                c = colors.body
                if py == 4 or py == 15 or px == 4 or px == 11 then c = colors.outline end
                -- Chest accent
                if py >= 6 and py <= 9 and px >= 6 and px <= 9 then c = colors.accent end
            -- Legs (separate)
            elseif py >= 16 and py <= 23 then
                -- Left leg
                if px >= 5 and px <= 7 then
                    c = colors.body
                    if py == 16 or py == 23 or px == 5 or px == 7 then c = colors.outline end
                -- Right leg
                elseif px >= 8 and px <= 10 then
                    c = colors.body
                    if py == 16 or py == 23 or px == 8 or px == 10 then c = colors.outline end
                end
            -- Arms (at sides)
            elseif py >= 5 and py <= 12 then
                if px == 3 or px == 12 then
                    c = colors.body
                    if py == 5 or py == 12 then c = colors.outline end
                end
            end

            if c then
                img:setPixel(x, y, c[1], c[2], c[3], c[4])
            else
                img:setPixel(x, y, 0, 0, 0, 0)
            end
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createPlayerDashSprite()
    local img = love.image.newImageData(16, 24)
    local colors = {
        body = {0.2, 0.15, 0.25, 0.7},
        trail = {0.9, 0.3, 0.5, 0.5},
        outline = {0.9, 0.3, 0.5, 0.8},
    }
    -- Similar to player but with dash trail effect
    for y = 0, 23 do
        for x = 0, 15 do
            -- Dash creates afterimage trail
            local c = nil
            if y >= 4 and y <= 15 and x >= 4 and x <= 11 then
                c = colors.body
            elseif y >= 16 and y <= 23 and ((x >= 5 and x <= 7) or (x >= 8 and x <= 10)) then
                c = colors.body
            end
            if c then img:setPixel(x, y, c[1], c[2], c[3], c[4]) end
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createSwordSprite()
    local img = love.image.newImageData(24, 8)
    local colors = {
        blade = {0.9, 0.9, 1, 1},
        edge = {1, 0.4, 0.6, 1},
        hilt = {0.2, 0.15, 0.25, 1},
        guard = {0.5, 0.4, 0.6, 1},
    }
    for y = 0, 7 do
        for x = 0, 23 do
            local c = nil
            if x >= 8 and x <= 22 then -- Blade
                c = colors.blade
                if x == 22 then c = colors.edge end -- Tip
                if y == 1 or y == 6 then c = colors.edge end -- Edges
            elseif x >= 4 and x <= 7 then -- Guard
                c = colors.guard
            elseif x >= 0 and x <= 3 then -- Hilt
                c = colors.hilt
            end
            if c then img:setPixel(x, y, c[1], c[2], c[3], c[4]) end
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createGunSprite()
    local img = love.image.newImageData(20, 10)
    local colors = {
        body = {0.15, 0.1, 0.2, 1},
        accent = {0.9, 0.3, 0.5, 1},
        barrel = {0.3, 0.25, 0.35, 1},
    }
    for y = 0, 9 do
        for x = 0, 19 do
            local c = nil
            if y >= 3 and y <= 6 then
                if x >= 0 and x <= 15 then c = colors.body end
                if x >= 16 and x <= 19 then c = colors.barrel end
            end
            if y == 4 and x == 5 then c = colors.accent end -- Energy cell
            if c then img:setPixel(x, y, c[1], c[2], c[3], c[4]) end
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createDashEffect()
    local img = love.image.newImageData(32, 32)
    for y = 0, 31 do
        for x = 0, 31 do
            local dx, dy = x - 16, y - 16
            local dist = math.sqrt(dx*dx + dy*dy)
            local alpha = 0
            if dist < 16 then
                alpha = (1 - dist/16) * 0.6
            end
            if alpha > 0 then
                local r = 0.9 + 0.1 * math.random()
                local g = 0.3 + 0.1 * math.random()
                local b = 0.5 + 0.1 * math.random()
                img:setPixel(x, y, r, g, b, alpha)
            end
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createHitEffect()
    local img = love.image.newImageData(16, 16)
    for y = 0, 15 do
        for x = 0, 15 do
            local dx, dy = x - 8, y - 8
            local dist = math.sqrt(dx*dx + dy*dy)
            if dist < 8 then
                local alpha = (1 - dist/8) * 0.8
                img:setPixel(x, y, 1, 0.4, 0.6, alpha)
            end
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createProjectile()
    local img = love.image.newImageData(8, 8)
    for y = 0, 7 do
        for x = 0, 7 do
            local dx, dy = x - 4, y - 4
            local dist = math.sqrt(dx*dx + dy*dy)
            if dist < 4 then
                local alpha = (1 - dist/4)
                img:setPixel(x, y, 0.9, 0.3, 0.5, alpha)
            end
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createHealthSprite(filled)
    local img = love.image.newImageData(8, 8)
    local color = filled and {0.9, 0.2, 0.3, 1} or {0.2, 0.1, 0.15, 1}
    local outline = {0.1, 0.05, 0.1, 1}
    for y = 0, 7 do
        for x = 0, 7 do
            if x == 0 or x == 7 or y == 0 or y == 7 then
                img:setPixel(x, y, outline[1], outline[2], outline[3], outline[4])
            else
                img:setPixel(x, y, color[1], color[2], color[3], color[4])
            end
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createEnergySprite(filled)
    local img = love.image.newImageData(8, 8)
    local color = filled and {0.3, 0.7, 1, 1} or {0.1, 0.15, 0.2, 1}
    local outline = {0.05, 0.1, 0.15, 1}
    for y = 0, 7 do
        for x = 0, 7 do
            if x == 0 or x == 7 or y == 0 or y == 7 then
                img:setPixel(x, y, outline[1], outline[2], outline[3], outline[4])
            else
                img:setPixel(x, y, color[1], color[2], color[3], color[4])
            end
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createBackgroundLayer(layer)
    local w, h = 512, 512
    local img = love.image.newImageData(w, h)

    local baseColors = {
        {0.05, 0.03, 0.08},  -- Layer 1: Deep dark
        {0.08, 0.05, 0.12},  -- Layer 2: Mid
        {0.12, 0.08, 0.18},  -- Layer 3: Foreground elements
    }
    local accentColors = {
        {0.4, 0.15, 0.3},
        {0.5, 0.2, 0.35},
        {0.6, 0.25, 0.4},
    }

    local bc = baseColors[layer]
    local ac = accentColors[layer]

    for y = 0, h-1 do
        for x = 0, w-1 do
            -- Procedural noise-like background
            local noise = math.sin(x * 0.02 + layer) * math.cos(y * 0.02 + layer)
            local noise2 = math.sin(x * 0.05 - layer) * math.cos(y * 0.03 + layer)
            local v = (noise + noise2) * 0.5

            local r = bc[1] + v * 0.02 + (math.random() - 0.5) * 0.01
            local g = bc[2] + v * 0.015 + (math.random() - 0.5) * 0.01
            local b = bc[3] + v * 0.025 + (math.random() - 0.5) * 0.01

            -- Add occasional accent pixels
            if math.random() < 0.002 then
                r = ac[1]
                g = ac[2]
                b = ac[3]
            end

            img:setPixel(x, y, math.max(0, math.min(1, r)), math.max(0, math.min(1, g)), math.max(0, math.min(1, b)), 1)
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createTileSheet()
    local img = love.image.newImageData(128, 64) -- 8x4 tiles of 16x16
    local tileTypes = {
        {0.15, 0.1, 0.2},    -- Floor
        {0.1, 0.08, 0.15},   -- Wall
        {0.2, 0.15, 0.25},   -- Wall top
        {0.3, 0.1, 0.25},    -- Accent
    }

    for ty = 0, 3 do
        for tx = 0, 7 do
            local tileType = (tx + ty) % 4
            local c = tileTypes[tileType + 1]
            for y = 0, 15 do
                for x = 0, 15 do
                    local px = tx * 16 + x
                    local py = ty * 16 + y
                    local var = (math.sin(x * 0.5) + math.cos(y * 0.5)) * 0.02
                    img:setPixel(px, py,
                        math.max(0, math.min(1, c[1] + var)),
                        math.max(0, math.min(1, c[2] + var)),
                        math.max(0, math.min(1, c[3] + var)),
                        1
                    )
                end
            end
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createParticle()
    local img = love.image.newImageData(4, 4)
    for y = 0, 3 do
        for x = 0, 3 do
            local dx, dy = x - 1.5, y - 1.5
            local dist = math.sqrt(dx*dx + dy*dy)
            if dist < 2 then
                local alpha = (1 - dist/2)
                img:setPixel(x, y, 1, 0.5, 0.6, alpha)
            end
        end
    end
    return love.graphics.newImage(img)
end

function AssetManager:createFonts()
    self.fonts.small = love.graphics.newFont(8)
    self.fonts.medium = love.graphics.newFont(12)
    self.fonts.large = love.graphics.newFont(16)
    self.fonts.title = love.graphics.newFont(24)
    for _, font in pairs(self.fonts) do
        font:setFilter('nearest', 'nearest')
    end
end

function AssetManager:createAnimations()
    -- Animation definitions (frame quads, durations)
    self.animations.player_idle = {
        frames = {love.graphics.newQuad(0, 0, 16, 24, self.images.player:getDimensions())},
        duration = 1,
        loop = true
    }
    self.animations.player_walk = {
        frames = {
            love.graphics.newQuad(0, 0, 16, 24, self.images.player:getDimensions()),
            love.graphics.newQuad(0, 0, 16, 24, self.images.player:getDimensions()),
        },
        duration = 0.3,
        loop = true
    }
    self.animations.player_dash = {
        frames = {love.graphics.newQuad(0, 0, 16, 24, self.images.player_dash:getDimensions())},
        duration = 0.15,
        loop = false
    }
    self.animations.player_attack = {
        frames = {love.graphics.newQuad(0, 0, 16, 24, self.images.player:getDimensions())},
        duration = 0.2,
        loop = false
    }
    -- Sword swing animation (procedural fallback)
    self.animations.sword_swing = {
        frames = {
            love.graphics.newQuad(0, 0, 24, 8, self.images.sword:getDimensions()),
            love.graphics.newQuad(0, 0, 24, 8, self.images.sword:getDimensions()),
            love.graphics.newQuad(0, 0, 24, 8, self.images.sword:getDimensions()),
        },
        duration = 0.05,
        loop = false
    }
end

function AssetManager:getImage(name)
    return self.images[name]
end

function AssetManager:getSound(name)
    return self.sounds[name]
end

function AssetManager:getFont(name)
    return self.fonts[name]
end

function AssetManager:getAnimation(name)
    return self.animations[name]
end

return AssetManager:new()