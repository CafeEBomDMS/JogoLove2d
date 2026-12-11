-- Sprite Generator Script
-- Generates all placeholder PNG sprites for the game
-- Run with: love scripts/generate_sprites.lua

local function ensureDir(path)
    local parts = {}
    for part in string.gmatch(path, "[^/]+") do
        table.insert(parts, part)
    end
    local current = ""
    for _, part in ipairs(parts) do
        current = current .. part .. "/"
        if not love.filesystem.getInfo(current) then
            love.filesystem.createDirectory(current)
        end
    end
end

local function getProjectRoot()
    local source = love.filesystem.getSource():gsub("\\", "/")
    source = source:gsub("/+$", "")

    if source:match("/temp_sprite_gen$") then
        return source:gsub("/temp_sprite_gen$", "")
    end

    return source
end

local function ensurePhysicalDir(path)
    local dir = path:match("(.+)/[^/]+$")
    if dir then
        dir = dir:gsub("/", "\\")
        os.execute('mkdir "' .. dir .. '" 2>NUL')
    end
end

local function saveImage(imgData, path)
    local dirPath = path:match("(.+)/[^/]+$") or ""
    ensureDir("sprites/" .. dirPath)

    local savePath = "sprites/" .. path
    local success = imgData:encode("png", savePath)
    if not success then
        print("Failed to write to save dir: " .. savePath)
        return
    end

    print("Created in save dir: " .. savePath)

    local projectRoot = getProjectRoot()
    local fullPath = projectRoot .. "/" .. path
    fullPath = fullPath:gsub("/", "\\")
    ensurePhysicalDir(fullPath)

    local fileData = imgData:encode("png")
    local file, err = io.open(fullPath, "wb")
    if file and fileData then
        file:write(fileData:getString())
        file:close()
        print("Created in project: " .. fullPath)
    else
        if file then file:close() end
        print("Failed to write to project: " .. tostring(fullPath) .. " (" .. tostring(err) .. ")")
    end
end

-- Create directory if not exists
local function ensureDir(path)
    love.filesystem.createDirectory(path)
end

-- Resolution multiplier (2x = 32x48, 3x = 48x72, 4x = 64x96)
local SPRITE_SCALE = 2

-- ============================================================================
-- PLAYER SPRITES (16x24 * SPRITE_SCALE)
-- ============================================================================

local function createPlayerSprite(state, variant)
    local baseW, baseH = 16, 24
    local w, h = baseW * SPRITE_SCALE, baseH * SPRITE_SCALE
    local img = love.image.newImageData(w, h)

    local colors = {
        body = {0.1, 0.1, 0.15, 1},
        accent = {0.9, 0.3, 0.5, 1},
        highlight = {1, 0.6, 0.8, 1},
        outline = {0.05, 0.05, 0.1, 1},
        trail = {0.9, 0.3, 0.5, 0.5},
    }

    for y = 0, h-1 do
        for x = 0, w-1 do
            local c = nil

            -- Head (4x4 at top center)
            if y >= 0 and y <= 3 and x >= 6 and x <= 9 then
                c = colors.body
                if y == 0 or y == 3 or x == 6 or x == 9 then c = colors.outline end
                if y == 1 and (x == 7 or x == 8) then c = colors.accent end
            -- Body (8x12)
            elseif y >= 4 and y <= 15 and x >= 4 and x <= 11 then
                c = colors.body
                if y == 4 or y == 15 or x == 4 or x == 11 then c = colors.outline end
                if y >= 6 and y <= 9 and x >= 6 and x <= 9 then c = colors.accent end
            -- Legs
            elseif y >= 16 and y <= 23 then
                if (x >= 5 and x <= 7) or (x >= 8 and x <= 10) then
                    c = colors.body
                    if y == 16 or y == 23 or x == 5 or x == 7 or x == 8 or x == 10 then c = colors.outline end
                end
            -- Arms
            elseif y >= 5 and y <= 12 then
                if x == 3 or x == 12 then
                    c = colors.body
                    if y == 5 or y == 12 then c = colors.outline end
                end
            end

            -- State-specific modifications
            if state == "dash" and c then
                -- Add trail effect - more transparent
                c = {c[1], c[2], c[3], c[4] * 0.7}
            elseif state == "attack" and c then
                -- Slightly different pose for attack
                if y >= 4 and y <= 15 and x >= 4 and x <= 11 then
                    -- Extend arm forward
                    if variant == "right" and x == 12 and y >= 7 and y <= 10 then
                        c = colors.accent
                    elseif variant == "left" and x == 3 and y >= 7 and y <= 10 then
                        c = colors.accent
                    end
                end
            elseif state == "hurt" and c then
                -- Flash white
                c = {1, 1, 1, 0.8}
            elseif state == "death" and c then
                -- Fade out
                c = {c[1], c[2], c[3], c[4] * 0.5}
            end

            if c then
                img:setPixel(x, y, c[1], c[2], c[3], c[4])
            else
                img:setPixel(x, y, 0, 0, 0, 0)
            end
        end
    end

    return img
end

-- Player directional sprites
local function createPlayerDirectionalSprite(state, direction)
    local w, h = 16, 24
    local img = love.image.newImageData(w, h)

    local colors = {
        body = {0.1, 0.1, 0.15, 1},
        accent = {0.9, 0.3, 0.5, 1},
        highlight = {1, 0.6, 0.8, 1},
        outline = {0.05, 0.05, 0.1, 1},
    }

    -- Base sprite drawn facing down, then we adjust for direction
    for y = 0, h-1 do
        for x = 0, w-1 do
            local c = nil
            local drawX, drawY = x, y

            -- Simple directional sprite - just flip for left/right
            if direction == "left" then drawX = w - 1 - x end
            if direction == "right" then drawX = x end -- Already correct
            if direction == "up" then drawY = h - 1 - y end -- Flip vertically for up

            -- Head
            if drawY >= 0 and drawY <= 3 and drawX >= 6 and drawX <= 9 then
                c = colors.body
                if drawY == 0 or drawY == 3 or drawX == 6 or drawX == 9 then c = colors.outline end
                if drawY == 1 and (drawX == 7 or drawX == 8) then c = colors.accent end
            -- Body
            elseif drawY >= 4 and drawY <= 15 and drawX >= 4 and drawX <= 11 then
                c = colors.body
                if drawY == 4 or drawY == 15 or drawX == 4 or drawX == 11 then c = colors.outline end
                if drawY >= 6 and drawY <= 9 and drawX >= 6 and drawX <= 9 then c = colors.accent end
            -- Legs
            elseif drawY >= 16 and drawY <= 23 then
                if (drawX >= 5 and drawX <= 7) or (drawX >= 8 and drawX <= 10) then
                    c = colors.body
                    if drawY == 16 or drawY == 23 or drawX == 5 or drawX == 7 or drawX == 8 or drawX == 10 then c = colors.outline end
                end
            -- Arms
            elseif drawY >= 5 and drawY <= 12 then
                if drawX == 3 or drawX == 12 then
                    c = colors.body
                    if drawY == 5 or drawY == 12 then c = colors.outline end
                end
            end

            -- State modifications
            if state == "walk" then
                -- Walking animation offset - alternate leg positions
                local frame = math.floor(love.timer.getTime() * 8) % 2
                if drawY >= 16 and drawY <= 23 and c then
                    if frame == 0 then
                        -- Left leg forward
                        if (drawX >= 5 and drawX <= 7 and drawY >= 20) or (drawX >= 8 and drawX <= 10 and drawY <= 18) then
                            -- keep
                        else
                            c = nil
                        end
                    else
                        -- Right leg forward
                        if (drawX >= 5 and drawX <= 7 and drawY <= 18) or (drawX >= 8 and drawX <= 10 and drawY >= 20) then
                            -- keep
                        else
                            c = nil
                        end
                    end
                end
            elseif state == "dash" then
                -- More transparent, horizontal stretch effect
                if c then c = {c[1], c[2], c[3], c[4] * 0.6} end
            elseif state == "attack" then
                -- Extend weapon arm
                if direction == "right" and drawX >= 12 and drawY >= 7 and drawY <= 10 then
                    c = colors.accent
                elseif direction == "left" and drawX <= 3 and drawY >= 7 and drawY <= 10 then
                    c = colors.accent
                end
            end

            if c then
                img:setPixel(x, y, c[1], c[2], c[3], c[4])
            else
                img:setPixel(x, y, 0, 0, 0, 0)
            end
        end
    end

    return img
end

-- ============================================================================
-- ENEMY SPRITES (16x24)
-- ============================================================================

local function createEnemySprite(enemyType, state)
    local w, h = 16, 24
    local img = love.image.newImageData(w, h)

    local colorSchemes = {
        basic = {
            body = {0.8, 0.2, 0.3, 1},
            accent = {1, 0.4, 0.5, 1},
            outline = {0.4, 0.1, 0.15, 1},
        },
        ranged = {
            body = {0.3, 0.2, 0.6, 1},
            accent = {0.6, 0.4, 1, 1},
            outline = {0.15, 0.1, 0.3, 1},
        },
        heavy = {
            body = {0.4, 0.3, 0.2, 1},
            accent = {0.8, 0.6, 0.3, 1},
            outline = {0.2, 0.15, 0.1, 1},
        },
        boss = {
            body = {0.5, 0.1, 0.4, 1},
            accent = {1, 0.3, 0.7, 1},
            outline = {0.25, 0.05, 0.2, 1},
        }
    }

    local colors = colorSchemes[enemyType] or colorSchemes.basic

    for y = 0, h-1 do
        for x = 0, w-1 do
            local c = nil

            -- Head
            if y >= 0 and y <= 3 and x >= 6 and x <= 9 then
                c = colors.body
                if y == 0 or y == 3 or x == 6 or x == 9 then c = colors.outline end
                if y == 1 and (x == 7 or x == 8) then c = colors.accent end
            -- Body
            elseif y >= 4 and y <= 15 and x >= 4 and x <= 11 then
                c = colors.body
                if y == 4 or y == 15 or x == 4 or x == 11 then c = colors.outline end
                if y >= 6 and y <= 9 and x >= 6 and x <= 9 then c = colors.accent end
            -- Legs
            elseif y >= 16 and y <= 23 then
                if (x >= 5 and x <= 7) or (x >= 8 and x <= 10) then
                    c = colors.body
                    if y == 16 or y == 23 or x == 5 or x == 7 or x == 8 or x == 10 then c = colors.outline end
                end
            end

            if state == "hurt" and c then
                c = {1, 1, 1, 0.8}
            elseif state == "death" and c then
                c = {c[1], c[2], c[3], c[4] * 0.3}
            end

            if c then
                img:setPixel(x, y, c[1], c[2], c[3], c[4])
            else
                img:setPixel(x, y, 0, 0, 0, 0)
            end
        end
    end

    return img
end

-- ============================================================================
-- WEAPON SPRITES
-- ============================================================================

local function createSwordSprite()
    local w, h = 24, 8
    local img = love.image.newImageData(w, h)

    local colors = {
        blade = {0.9, 0.9, 1, 1},
        edge = {1, 0.4, 0.6, 1},
        hilt = {0.2, 0.15, 0.25, 1},
        guard = {0.5, 0.4, 0.6, 1},
    }

    for y = 0, h-1 do
        for x = 0, w-1 do
            local c = nil
            if x >= 8 and x <= 22 then -- Blade
                c = colors.blade
                if x == 22 then c = colors.edge end
                if y == 1 or y == 6 then c = colors.edge end
            elseif x >= 4 and x <= 7 then -- Guard
                c = colors.guard
            elseif x >= 0 and x <= 3 then -- Hilt
                c = colors.hilt
            end
            if c then img:setPixel(x, y, c[1], c[2], c[3], c[4]) end
        end
    end
    return img
end

local function createGunSprite()
    local w, h = 20, 10
    local img = love.image.newImageData(w, h)

    local colors = {
        body = {0.15, 0.1, 0.2, 1},
        accent = {0.9, 0.3, 0.5, 1},
        barrel = {0.3, 0.25, 0.35, 1},
    }

    for y = 0, h-1 do
        for x = 0, w-1 do
            local c = nil
            if y >= 3 and y <= 6 then
                if x >= 0 and x <= 15 then c = colors.body end
                if x >= 16 and x <= 19 then c = colors.barrel end
            end
            if y == 4 and x == 5 then c = colors.accent end
            if c then img:setPixel(x, y, c[1], c[2], c[3], c[4]) end
        end
    end
    return img
end

local function createProjectileSprite()
    local w, h = 8, 8
    local img = love.image.newImageData(w, h)

    for y = 0, h-1 do
        for x = 0, w-1 do
            local dx, dy = x - 4, y - 4
            local dist = math.sqrt(dx*dx + dy*dy)
            if dist < 4 then
                local alpha = (1 - dist/4)
                img:setPixel(x, y, 0.9, 0.3, 0.5, alpha)
            end
        end
    end
    return img
end

local function createSlashEffectSprite()
    local w, h = 32, 32
    local img = love.image.newImageData(w, h)

    for y = 0, h-1 do
        for x = 0, w-1 do
            local dx, dy = x - 16, y - 16
            local dist = math.sqrt(dx*dx + dy*dy)
            local angle = math.atan2(dy, dx)

            -- Arc shape
            if dist < 16 and dist > 8 and angle > -math.pi/3 and angle < math.pi/3 then
                local alpha = (1 - (dist-8)/8) * 0.7
                img:setPixel(x, y, 1, 0.4, 0.6, alpha)
            end
        end
    end
    return img
end

-- ============================================================================
-- UI SPRITES
-- ============================================================================

local function createHealthSprite(filled)
    local w, h = 8, 8
    local img = love.image.newImageData(w, h)
    local color = filled and {0.9, 0.2, 0.3, 1} or {0.2, 0.1, 0.15, 1}
    local outline = {0.1, 0.05, 0.1, 1}

    for y = 0, h-1 do
        for x = 0, w-1 do
            if x == 0 or x == w-1 or y == 0 or y == h-1 then
                img:setPixel(x, y, outline[1], outline[2], outline[3], outline[4])
            else
                img:setPixel(x, y, color[1], color[2], color[3], color[4])
            end
        end
    end
    return img
end

local function createEnergySprite(filled)
    local w, h = 8, 8
    local img = love.image.newImageData(w, h)
    local color = filled and {0.3, 0.7, 1, 1} or {0.1, 0.15, 0.2, 1}
    local outline = {0.05, 0.1, 0.15, 1}

    for y = 0, h-1 do
        for x = 0, w-1 do
            if x == 0 or x == w-1 or y == 0 or y == h-1 then
                img:setPixel(x, y, outline[1], outline[2], outline[3], outline[4])
            else
                img:setPixel(x, y, color[1], color[2], color[3], color[4])
            end
        end
    end
    return img
end

local function createDashEffectSprite()
    local w, h = 32, 32
    local img = love.image.newImageData(w, h)

    for y = 0, h-1 do
        for x = 0, w-1 do
            local dx, dy = x - 16, y - 16
            local dist = math.sqrt(dx*dx + dy*dy)
            if dist < 16 then
                local alpha = (1 - dist/16) * 0.6
                local r = 0.9 + 0.1 * math.random()
                local g = 0.3 + 0.1 * math.random()
                local b = 0.5 + 0.1 * math.random()
                img:setPixel(x, y, r, g, b, alpha)
            end
        end
    end
    return img
end

local function createHitEffectSprite()
    local w, h = 16, 16
    local img = love.image.newImageData(w, h)

    for y = 0, h-1 do
        for x = 0, w-1 do
            local dx, dy = x - 8, y - 8
            local dist = math.sqrt(dx*dx + dy*dy)
            if dist < 8 then
                local alpha = (1 - dist/8) * 0.8
                img:setPixel(x, y, 1, 0.4, 0.6, alpha)
            end
        end
    end
    return img
end

local function createMenuBackgroundSprite()
    local w, h = 1280, 720
    local img = love.image.newImageData(w, h)

    for y = 0, h-1 do
        for x = 0, w-1 do
            local noise = math.sin(x * 0.005) * math.cos(y * 0.005)
            local noise2 = math.sin(x * 0.01) * math.cos(y * 0.008)
            local v = (noise + noise2) * 0.5

            local r = 0.05 + v * 0.02
            local g = 0.03 + v * 0.015
            local b = 0.08 + v * 0.025

            if math.random() < 0.001 then
                r, g, b = 0.4, 0.15, 0.3
            end

            img:setPixel(x, y, math.max(0, math.min(1, r)), math.max(0, math.min(1, g)), math.max(0, math.min(1, b)), 1)
        end
    end
    return img
end

local function createButtonSprite(state)
    local w, h = 120, 32
    local img = love.image.newImageData(w, h)

    local colors = {
        normal = {0.15, 0.1, 0.2, 1},
        hover = {0.25, 0.15, 0.3, 1},
        pressed = {0.35, 0.2, 0.4, 1},
    }
    local accent = {0.9, 0.3, 0.5, 1}
    local c = colors[state] or colors.normal

    for y = 0, h-1 do
        for x = 0, w-1 do
            local pixelColor = c
            -- Border
            if x == 0 or x == w-1 or y == 0 or y == h-1 then
                pixelColor = accent
            -- Inner highlight
            elseif x == 1 or x == w-2 or y == 1 or y == h-2 then
                pixelColor = {c[1]*1.3, c[2]*1.3, c[3]*1.3, 1}
            end
            img:setPixel(x, y, pixelColor[1], pixelColor[2], pixelColor[3], pixelColor[4])
        end
    end
    return img
end

local function createSliderTrackSprite()
    local w, h = 200, 8
    local img = love.image.newImageData(w, h)

    for y = 0, h-1 do
        for x = 0, w-1 do
            if y == 0 or y == h-1 or x == 0 or x == w-1 then
                img:setPixel(x, y, 0.3, 0.2, 0.4, 1)
            else
                img:setPixel(x, y, 0.1, 0.08, 0.15, 1)
            end
        end
    end
    return img
end

local function createSliderHandleSprite()
    local w, h = 16, 16
    local img = love.image.newImageData(w, h)

    for y = 0, h-1 do
        for x = 0, w-1 do
            local dx, dy = x - 8, y - 8
            local dist = math.sqrt(dx*dx + dy*dy)
            if dist < 8 then
                if dist > 6 then
                    img:setPixel(x, y, 0.9, 0.3, 0.5, 1)
                else
                    img:setPixel(x, y, 1, 0.6, 0.8, 1)
                end
            end
        end
    end
    return img
end

local function createCheckboxSprite(checked)
    local w, h = 16, 16
    local img = love.image.newImageData(w, h)

    for y = 0, h-1 do
        for x = 0, w-1 do
            if x == 0 or x == w-1 or y == 0 or y == h-1 then
                img:setPixel(x, y, 0.9, 0.3, 0.5, 1)
            elseif checked and x >= 4 and x <= 11 and y >= 4 and y <= 11 then
                img:setPixel(x, y, 0.9, 0.3, 0.5, 1)
            else
                img:setPixel(x, y, 0.1, 0.08, 0.15, 1)
            end
        end
    end
    return img
end

local function createKeybindBgSprite()
    local w, h = 80, 24
    local img = love.image.newImageData(w, h)

    for y = 0, h-1 do
        for x = 0, w-1 do
            if x == 0 or x == w-1 or y == 0 or y == h-1 then
                img:setPixel(x, y, 0.5, 0.2, 0.4, 1)
            else
                img:setPixel(x, y, 0.15, 0.1, 0.2, 1)
            end
        end
    end
    return img
end

-- ============================================================================
-- BACKGROUND SPRITES (Parallax Layers)
-- ============================================================================

local function createBackgroundLayer(layer)
    local w, h = 512, 512
    local img = love.image.newImageData(w, h)

    local baseColors = {
        {0.05, 0.03, 0.08},
        {0.08, 0.05, 0.12},
        {0.12, 0.08, 0.18},
    }
    local accentColors = {
        {0.4, 0.15, 0.3},
        {0.5, 0.2, 0.35},
        {0.6, 0.25, 0.4},
    }

    local bc = baseColors[layer] or baseColors[1]
    local ac = accentColors[layer] or accentColors[1]

    for y = 0, h-1 do
        for x = 0, w-1 do
            local noise = math.sin(x * 0.02 + layer) * math.cos(y * 0.02 + layer)
            local noise2 = math.sin(x * 0.05 - layer) * math.cos(y * 0.03 + layer)
            local v = (noise + noise2) * 0.5

            local r = bc[1] + v * 0.02 + (math.random() - 0.5) * 0.01
            local g = bc[2] + v * 0.015 + (math.random() - 0.5) * 0.01
            local b = bc[3] + v * 0.025 + (math.random() - 0.5) * 0.01

            if math.random() < 0.002 then
                r, g, b = ac[1], ac[2], ac[3]
            end

            img:setPixel(x, y, math.max(0, math.min(1, r)), math.max(0, math.min(1, g)), math.max(0, math.min(1, b)), 1)
        end
    end
    return img
end

-- ============================================================================
-- TILE SPRITES
-- ============================================================================

local function createTileSheet()
    local w, h = 128, 64 -- 8x4 tiles of 16x16
    local img = love.image.newImageData(w, h)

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
    return img
end

-- ============================================================================
-- PARTICLE SPRITES
-- ============================================================================

local function createParticleSprite(name)
    if name == "particle" then
        local w, h = 4, 4
        local img = love.image.newImageData(w, h)
        for y = 0, h-1 do
            for x = 0, w-1 do
                local dx, dy = x - 1.5, y - 1.5
                local dist = math.sqrt(dx*dx + dy*dy)
                if dist < 2 then
                    local alpha = (1 - dist/2)
                    img:setPixel(x, y, 1, 0.5, 0.6, alpha)
                end
            end
        end
        return img
    elseif name == "spark" then
        local w, h = 6, 6
        local img = love.image.newImageData(w, h)
        for y = 0, h-1 do
            for x = 0, w-1 do
                local dx, dy = x - 3, y - 3
                local dist = math.sqrt(dx*dx + dy*dy)
                if dist < 3 then
                    local alpha = (1 - dist/3)
                    img:setPixel(x, y, 1, 0.8, 0.4, alpha)
                end
            end
        end
        return img
    elseif name == "blood" then
        local w, h = 8, 8
        local img = love.image.newImageData(w, h)
        for y = 0, h-1 do
            for x = 0, w-1 do
                local dx, dy = x - 4, y - 4
                local dist = math.sqrt(dx*dx + dy*dy)
                if dist < 4 then
                    local alpha = (1 - dist/4)
                    img:setPixel(x, y, 0.8, 0.1, 0.2, alpha)
                end
            end
        end
        return img
    elseif name == "energy" then
        local w, h = 8, 8
        local img = love.image.newImageData(w, h)
        for y = 0, h-1 do
            for x = 0, w-1 do
                local dx, dy = x - 4, y - 4
                local dist = math.sqrt(dx*dx + dy*dy)
                if dist < 4 then
                    local alpha = (1 - dist/4)
                    img:setPixel(x, y, 0.3, 0.7, 1, alpha)
                end
            end
        end
        return img
    elseif name == "dash_trail" then
        local w, h = 16, 16
        local img = love.image.newImageData(w, h)
        for y = 0, h-1 do
            for x = 0, w-1 do
                local dx, dy = x - 8, y - 8
                local dist = math.sqrt(dx*dx + dy*dy)
                if dist < 8 then
                    local alpha = (1 - dist/8) * 0.5
                    img:setPixel(x, y, 0.9, 0.3, 0.5, alpha)
                end
            end
        end
        return img
    end
    return nil
end

-- ============================================================================
-- MAIN GENERATION
-- ============================================================================

function love.load()
    print("Generating all placeholder sprites...")

    -- Player sprites (directional)
    local playerStates = {"idle", "walk", "dash", "attack", "hurt", "death"}
    local directions = {"down", "up", "left", "right"}

    for _, state in ipairs(playerStates) do
        for _, dir in ipairs(directions) do
            local img = createPlayerDirectionalSprite(state, dir)
            saveImage(img, "assets/sprites/player/" .. state .. "_" .. dir .. ".png")
        end
        -- Also create base/atlas versions
        local img = createPlayerDirectionalSprite(state, "down")
        saveImage(img, "assets/sprites/player/" .. state .. ".png")
        -- Atlas (4 directions in a 2x2 grid)
        local atlasW, atlasH = 32, 48
        local atlasImg = love.image.newImageData(atlasW, atlasH)
        for i, d in ipairs(directions) do
            local dirImg = createPlayerDirectionalSprite(state, d)
            local col = (i-1) % 2
            local row = math.floor((i-1) / 2)
            for y = 0, 23 do
                for x = 0, 15 do
                    local r, g, b, a = dirImg:getPixel(x, y)
                    atlasImg:setPixel(col * 16 + x, row * 24 + y, r, g, b, a)
                end
            end
        end
        saveImage(atlasImg, "assets/sprites/player/" .. state .. "_atlas.png")
    end

    -- Enemy sprites
    local enemyTypes = {"basic", "ranged", "heavy", "boss"}
    local enemyStates = {"idle", "walk", "attack", "hurt", "death", "spawn"}

    for _, eType in ipairs(enemyTypes) do
        for _, state in ipairs(enemyStates) do
            for _, dir in ipairs(directions) do
                local img = createEnemySprite(eType, state)
                saveImage(img, "assets/sprites/enemies/" .. eType .. "/" .. state .. "_" .. dir .. ".png")
            end
            local img = createEnemySprite(eType, state)
            saveImage(img, "assets/sprites/enemies/" .. eType .. "/" .. state .. ".png")
            -- Atlas
            local atlasW, atlasH = 32, 48
            local atlasImg = love.image.newImageData(atlasW, atlasH)
            for i, d in ipairs(directions) do
                local dirImg = createEnemySprite(eType, state)
                local col = (i-1) % 2
                local row = math.floor((i-1) / 2)
                for y = 0, 23 do
                    for x = 0, 15 do
                        local r, g, b, a = dirImg:getPixel(x, y)
                        atlasImg:setPixel(col * 16 + x, row * 24 + y, r, g, b, a)
                    end
                end
            end
            saveImage(atlasImg, "assets/sprites/enemies/" .. eType .. "/" .. state .. "_atlas.png")
        end
    end

    -- Weapon sprites
    saveImage(createSwordSprite(), "assets/sprites/weapons/sword.png")
    saveImage(createSwordSprite(), "assets/sprites/weapons/sword_atlas.png") -- Same for now
    saveImage(createGunSprite(), "assets/sprites/weapons/gun.png")
    saveImage(createProjectileSprite(), "assets/sprites/weapons/projectile.png")
    saveImage(createSlashEffectSprite(), "assets/sprites/weapons/slash_effect.png")

    -- UI sprites
    saveImage(createHealthSprite(true), "assets/sprites/ui/health_full.png")
    saveImage(createHealthSprite(false), "assets/sprites/ui/health_empty.png")
    saveImage(createEnergySprite(true), "assets/sprites/ui/energy_full.png")
    saveImage(createEnergySprite(false), "assets/sprites/ui/energy_empty.png")
    saveImage(createDashEffectSprite(), "assets/sprites/ui/dash_effect.png")
    saveImage(createHitEffectSprite(), "assets/sprites/ui/hit_effect.png")
    saveImage(createMenuBackgroundSprite(), "assets/sprites/ui/menu_background.png")
    saveImage(createButtonSprite("normal"), "assets/sprites/ui/button_normal.png")
    saveImage(createButtonSprite("hover"), "assets/sprites/ui/button_hover.png")
    saveImage(createButtonSprite("pressed"), "assets/sprites/ui/button_pressed.png")
    saveImage(createSliderTrackSprite(), "assets/sprites/ui/slider_track.png")
    saveImage(createSliderHandleSprite(), "assets/sprites/ui/slider_handle.png")
    saveImage(createCheckboxSprite(false), "assets/sprites/ui/checkbox_off.png")
    saveImage(createCheckboxSprite(true), "assets/sprites/ui/checkbox_on.png")
    saveImage(createKeybindBgSprite(), "assets/sprites/ui/keybind_bg.png")

    -- Background layers
    saveImage(createBackgroundLayer(1), "assets/sprites/backgrounds/layer_1.png")
    saveImage(createBackgroundLayer(2), "assets/sprites/backgrounds/layer_2.png")
    saveImage(createBackgroundLayer(3), "assets/sprites/backgrounds/layer_3.png")

    -- Tiles
    saveImage(createTileSheet(), "assets/sprites/tiles/tileset.png")

    -- Particles
    saveImage(createParticleSprite("particle"), "assets/sprites/particles/particle.png")
    saveImage(createParticleSprite("spark"), "assets/sprites/particles/spark.png")
    saveImage(createParticleSprite("blood"), "assets/sprites/particles/blood.png")
    saveImage(createParticleSprite("energy"), "assets/sprites/particles/energy.png")
    saveImage(createParticleSprite("dash_trail"), "assets/sprites/particles/dash_trail.png")

    print("All sprites generated successfully!")
    love.event.quit()
end

function love.draw()
    love.graphics.print("Generating sprites... check console", 100, 100)
end