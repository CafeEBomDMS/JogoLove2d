-- Sprite Loader
-- Loads real PNG sprites from assets/sprites/ with procedural fallback
-- Supports animations (frame strips, atlases) and 4-directional sprites

local SpriteLoader = {}
SpriteLoader.__index = SpriteLoader

-- Configuration
local SPRITE_PATH = "assets/sprites"
local FALLBACK_ENABLED = true

-- Cache for loaded images
local imageCache = {}
local animationCache = {}
local missingSprites = {}

-- Helper: Safe image loading
local function loadImageSafe(path)
    if imageCache[path] then
        return imageCache[path]
    end

    if love.filesystem.getInfo(path) then
        local success, img = pcall(love.graphics.newImage, path)
        if success then
            img:setFilter("nearest", "nearest")
            imageCache[path] = img
            return img
        end
    end
    return nil
end

-- Helper: Record missing sprite for reporting
local function recordMissing(category, name, expectedPath)
    table.insert(missingSprites, {
        category = category,
        name = name,
        path = expectedPath
    })
end

-- Helper: Create procedural fallback (delegates to asset_manager's creators)
local function getProceduralFallback(category, name)
    -- This will be populated by asset_manager after it loads
    if SpriteLoader.proceduralFallbacks and SpriteLoader.proceduralFallbacks[category]
       and SpriteLoader.proceduralFallbacks[category][name] then
        return SpriteLoader.proceduralFallbacks[category][name]()
    end
    return nil
end

-- ============================================================================
-- PLAYER SPRITES
-- ============================================================================

-- Expected structure:
-- assets/sprites/player/
--   idle.png           - Single frame or horizontal strip (4 frames for 4 dirs)
--   idle_atlas.png     - 2x2 grid: [down, up, left, right] or 4x1 strip
--   walk.png           - Horizontal strip (4-8 frames per direction)
--   walk_atlas.png     - Grid: rows=dirs, cols=frames
--   dash.png           - Single frame or strip
--   attack.png         - Strip (3-5 frames)
--   hurt.png           - Single frame
--   death.png          - Strip

local PLAYER_STATES = {"idle", "walk", "dash", "attack", "hurt", "death"}
local DIRECTIONS = {"down", "up", "left", "right"}

function SpriteLoader:getPlayerSprite(state, direction)
    direction = direction or "down"
    state = state or "idle"

    -- Try directional sprite first (e.g., player/idle_down.png)
    local dirPath = string.format("%s/player/%s_%s.png", SPRITE_PATH, state, direction)
    local img = loadImageSafe(dirPath)
    if img then return img end

    -- Try base state sprite (e.g., player/idle.png)
    local basePath = string.format("%s/player/%s.png", SPRITE_PATH, state)
    img = loadImageSafe(basePath)
    if img then return img end

    -- Try atlas (e.g., player/idle_atlas.png)
    local atlasPath = string.format("%s/player/%s_atlas.png", SPRITE_PATH, state)
    img = loadImageSafe(atlasPath)
    if img then return img end

    recordMissing("player", state .. (direction ~= "down" and "_" .. direction or ""), dirPath)

    if FALLBACK_ENABLED then
        return getProceduralFallback("player", state)
    end
    return nil
end

function SpriteLoader:getPlayerAnimation(state, direction)
    direction = direction or "down"
    state = state or "idle"
    local cacheKey = "player_" .. state .. "_" .. direction

    if animationCache[cacheKey] then
        return animationCache[cacheKey]
    end

    -- Try directional animation strip (e.g., player/walk_down.png - horizontal strip)
    local dirPath = string.format("%s/player/%s_%s.png", SPRITE_PATH, state, direction)
    local img = loadImageSafe(dirPath)
    if img then
        local anim = self:createAnimationFromStrip(img, state, direction)
        if anim then
            animationCache[cacheKey] = anim
            return anim
        end
    end

    -- Try atlas (grid: rows=directions, cols=frames)
    local atlasPath = string.format("%s/player/%s_atlas.png", SPRITE_PATH, state)
    img = loadImageSafe(atlasPath)
    if img then
        local anim = self:createAnimationFromAtlas(img, state, direction)
        if anim then
            animationCache[cacheKey] = anim
            return anim
        end
    end

    -- Try base strip (single strip containing all directions sequentially)
    local basePath = string.format("%s/player/%s.png", SPRITE_PATH, state)
    img = loadImageSafe(basePath)
    if img then
        local anim = self:createAnimationFromStrip(img, state, direction)
        if anim then
            animationCache[cacheKey] = anim
            return anim
        end
    end

    recordMissing("player", state .. "_anim_" .. direction, dirPath)

    if FALLBACK_ENABLED then
        return getProceduralFallback("player", state .. "_anim")
    end
    return nil
end

-- ============================================================================
-- ENEMY SPRITES
-- ============================================================================

-- Expected structure:
-- assets/sprites/enemies/
--   <enemy_type>/
--     idle.png / idle_atlas.png
--     walk.png / walk_atlas.png
--     attack.png / attack_atlas.png
--     hurt.png
--     death.png
--     spawn.png

function SpriteLoader:getEnemySprite(enemyType, state, direction)
    direction = direction or "down"
    state = state or "idle"
    enemyType = enemyType or "basic"

    local dirPath = string.format("%s/enemies/%s/%s_%s.png", SPRITE_PATH, enemyType, state, direction)
    local img = loadImageSafe(dirPath)
    if img then return img end

    local basePath = string.format("%s/enemies/%s/%s.png", SPRITE_PATH, enemyType, state)
    img = loadImageSafe(basePath)
    if img then return img end

    local atlasPath = string.format("%s/enemies/%s/%s_atlas.png", SPRITE_PATH, enemyType, state)
    img = loadImageSafe(atlasPath)
    if img then return img end

    recordMissing("enemies", enemyType .. "/" .. state .. "_" .. direction, dirPath)

    if FALLBACK_ENABLED then
        return getProceduralFallback("enemies", enemyType .. "_" .. state)
    end
    return nil
end

function SpriteLoader:getEnemyAnimation(enemyType, state, direction)
    direction = direction or "down"
    state = state or "idle"
    enemyType = enemyType or "basic"
    local cacheKey = "enemy_" .. enemyType .. "_" .. state .. "_" .. direction

    if animationCache[cacheKey] then
        return animationCache[cacheKey]
    end

    local dirPath = string.format("%s/enemies/%s/%s_%s.png", SPRITE_PATH, enemyType, state, direction)
    local img = loadImageSafe(dirPath)
    if img then
        local anim = self:createAnimationFromStrip(img, state, direction)
        if anim then
            animationCache[cacheKey] = anim
            return anim
        end
    end

    local atlasPath = string.format("%s/enemies/%s/%s_atlas.png", SPRITE_PATH, enemyType, state)
    img = loadImageSafe(atlasPath)
    if img then
        local anim = self:createAnimationFromAtlas(img, state, direction)
        if anim then
            animationCache[cacheKey] = anim
            return anim
        end
    end

    recordMissing("enemies", enemyType .. "/" .. state .. "_anim_" .. direction, dirPath)

    if FALLBACK_ENABLED then
        return getProceduralFallback("enemies", enemyType .. "_" .. state .. "_anim")
    end
    return nil
end

-- ============================================================================
-- WEAPON / PROJECTILE SPRITES
-- ============================================================================

-- Expected structure:
-- assets/sprites/weapons/
--   sword.png / sword_atlas.png (swing animation)
--   gun.png
--   projectile.png / projectile_atlas.png (animated projectile)
--   slash_effect.png

function SpriteLoader:getWeaponSprite(name)
    local path = string.format("%s/weapons/%s.png", SPRITE_PATH, name)
    local img = loadImageSafe(path)
    if img then return img end

    local atlasPath = string.format("%s/weapons/%s_atlas.png", SPRITE_PATH, name)
    img = loadImageSafe(atlasPath)
    if img then return img end

    recordMissing("weapons", name, path)

    if FALLBACK_ENABLED then
        return getProceduralFallback("weapons", name)
    end
    return nil
end

function SpriteLoader:getWeaponAnimation(name)
    local cacheKey = "weapon_" .. name
    if animationCache[cacheKey] then
        return animationCache[cacheKey]
    end

    local path = string.format("%s/weapons/%s.png", SPRITE_PATH, name)
    local img = loadImageSafe(path)
    if img then
        local anim = self:createAnimationFromStrip(img, name)
        if anim then
            animationCache[cacheKey] = anim
            return anim
        end
    end

    local atlasPath = string.format("%s/weapons/%s_atlas.png", SPRITE_PATH, name)
    img = loadImageSafe(atlasPath)
    if img then
        local anim = self:createAnimationFromAtlas(img, name)
        if anim then
            animationCache[cacheKey] = anim
            return anim
        end
    end

    recordMissing("weapons", name .. "_anim", path)

    if FALLBACK_ENABLED then
        return getProceduralFallback("weapons", name .. "_anim")
    end
    return nil
end

-- ============================================================================
-- UI SPRITES
-- ============================================================================

-- Expected structure:
-- assets/sprites/ui/
--   health_full.png, health_empty.png
--   energy_full.png, energy_empty.png
--   dash_effect.png
--   hit_effect.png
--   menu_background.png
--   button_normal.png, button_hover.png, button_pressed.png
--   slider_track.png, slider_handle.png
--   checkbox_off.png, checkbox_on.png
--   keybind_bg.png
--   font.png (bitmap font)

function SpriteLoader:getUISprite(name)
    local path = string.format("%s/ui/%s.png", SPRITE_PATH, name)
    local img = loadImageSafe(path)
    if img then return img end

    recordMissing("ui", name, path)

    if FALLBACK_ENABLED then
        return getProceduralFallback("ui", name)
    end
    return nil
end

-- ============================================================================
-- BACKGROUND SPRITES (Parallax Layers)
-- ============================================================================

-- Expected structure:
-- assets/sprites/backgrounds/
--   layer_1.png (far - 512x512 or larger, tileable)
--   layer_2.png (mid)
--   layer_3.png (near)
--   Or: bg_<name>_layer1.png, bg_<name>_layer2.png, etc.

function SpriteLoader:getBackgroundSprite(layerOrName)
    local layer = type(layerOrName) == "number" and layerOrName or 1
    local name = type(layerOrName) == "string" and layerOrName or nil

    local path
    if name then
        path = string.format("%s/backgrounds/%s_layer%d.png", SPRITE_PATH, name, layer)
    else
        path = string.format("%s/backgrounds/layer_%d.png", SPRITE_PATH, layer)
    end

    local img = loadImageSafe(path)
    if img then return img end

    -- Try generic naming
    if name then
        path = string.format("%s/backgrounds/%s.png", SPRITE_PATH, name)
        img = loadImageSafe(path)
        if img then return img end
    end

    recordMissing("backgrounds", name and (name .. "_layer" .. layer) or ("layer_" .. layer), path)

    if FALLBACK_ENABLED then
        return getProceduralFallback("backgrounds", "layer_" .. layer)
    end
    return nil
end

-- ============================================================================
-- TILE SPRITES
-- ============================================================================

-- Expected structure:
-- assets/sprites/tiles/
--   tileset.png (16x16 tiles in a grid)
--   Or individual: floor.png, wall.png, wall_top.png, etc.

function SpriteLoader:getTileSprite(tilesetName)
    tilesetName = tilesetName or "tileset"
    local path = string.format("%s/tiles/%s.png", SPRITE_PATH, tilesetName)
    local img = loadImageSafe(path)
    if img then return img end

    recordMissing("tiles", tilesetName, path)

    if FALLBACK_ENABLED then
        return getProceduralFallback("tiles", "tileset")
    end
    return nil
end

function SpriteLoader:getTileQuads(tilesetName, tileWidth, tileHeight)
    tilesetName = tilesetName or "tileset"
    tileWidth = tileWidth or 16
    tileHeight = tileHeight or 16
    local cacheKey = "tilequads_" .. tilesetName .. "_" .. tileWidth .. "x" .. tileHeight

    if animationCache[cacheKey] then
        return animationCache[cacheKey]
    end

    local img = self:getTileSprite(tilesetName)
    if not img then return nil end

    local imgW, imgH = img:getDimensions()
    local cols = math.floor(imgW / tileWidth)
    local rows = math.floor(imgH / tileHeight)
    local quads = {}

    for row = 0, rows - 1 do
        for col = 0, cols - 1 do
            table.insert(quads, love.graphics.newQuad(
                col * tileWidth, row * tileHeight,
                tileWidth, tileHeight,
                imgW, imgH
            ))
        end
    end

    animationCache[cacheKey] = {quads = quads, cols = cols, rows = rows}
    return animationCache[cacheKey]
end

-- ============================================================================
-- PARTICLE SPRITES
-- ============================================================================

-- Expected structure:
-- assets/sprites/particles/
--   particle.png (default)
--   spark.png
--   blood.png
--   energy.png
--   dash_trail.png

function SpriteLoader:getParticleSprite(name)
    name = name or "particle"
    local path = string.format("%s/particles/%s.png", SPRITE_PATH, name)
    local img = loadImageSafe(path)
    if img then return img end

    recordMissing("particles", name, path)

    if FALLBACK_ENABLED then
        return getProceduralFallback("particles", name)
    end
    return nil
end

-- ============================================================================
-- ANIMATION CREATION HELPERS
-- ============================================================================

-- Create animation from horizontal strip
-- Assumes frames are laid out horizontally
function SpriteLoader:createAnimationFromStrip(image, state, direction)
    local iw, ih = image:getDimensions()

    -- Estimate frame size based on common patterns
    local frameWidth, frameHeight
    local numFrames

    -- Common frame sizes for this game
    if state:match("player") or state == "idle" or state == "walk" or state == "dash" or state == "attack" then
        frameWidth = 16
        frameHeight = 24
    else
        frameWidth = 16
        frameHeight = 16
    end

    numFrames = math.floor(iw / frameWidth)

    if numFrames < 1 then return nil end

    local frames = {}
    for i = 0, numFrames - 1 do
        table.insert(frames, love.graphics.newQuad(
            i * frameWidth, 0,
            frameWidth, frameHeight,
            iw, ih
        ))
    end

    -- Default durations per state
    local durations = {
        idle = 1.0,
        walk = 0.15,
        dash = 0.05,
        attack = 0.08,
        hurt = 0.1,
        death = 0.15,
    }

    return {
        frames = frames,
        duration = durations[state] or 0.1,
        loop = state ~= "attack" and state ~= "dash" and state ~= "hurt" and state ~= "death",
        frameWidth = frameWidth,
        frameHeight = frameHeight,
        image = image,
    }
end

-- Create animation from atlas (grid: rows = directions, cols = frames)
-- Direction order: down(0), up(1), left(2), right(3)
function SpriteLoader:createAnimationFromAtlas(image, state, direction)
    local iw, ih = image:getDimensions()

    local frameWidth, frameHeight
    if state:match("player") or state == "idle" or state == "walk" or state == "dash" or state == "attack" then
        frameWidth = 16
        frameHeight = 24
    else
        frameWidth = 16
        frameHeight = 16
    end

    local cols = math.floor(iw / frameWidth)
    local rows = math.floor(ih / frameHeight)

    if cols < 1 or rows < 1 then return nil end

    -- Map direction to row
    local dirToRow = {down = 0, up = 1, left = 2, right = 3}
    local row = dirToRow[direction] or 0

    if row >= rows then row = 0 end -- Fallback to first row

    local frames = {}
    for col = 0, cols - 1 do
        table.insert(frames, love.graphics.newQuad(
            col * frameWidth, row * frameHeight,
            frameWidth, frameHeight,
            iw, ih
        ))
    end

    local durations = {
        idle = 1.0,
        walk = 0.15,
        dash = 0.05,
        attack = 0.08,
        hurt = 0.1,
        death = 0.15,
    }

    return {
        frames = frames,
        duration = durations[state] or 0.1,
        loop = state ~= "attack" and state ~= "dash" and state ~= "hurt" and state ~= "death",
        frameWidth = frameWidth,
        frameHeight = frameHeight,
        image = image,
    }
end

-- ============================================================================
-- UTILITY FUNCTIONS
-- ============================================================================

function SpriteLoader:reportMissing()
    if #missingSprites > 0 then
        print("[SpriteLoader] Missing sprites (using procedural fallback):")
        for _, m in ipairs(missingSprites) do
            print(string.format("  [%s] %s -> %s", m.category, m.name, m.path))
        end
    else
        print("[SpriteLoader] All sprites loaded successfully!")
    end
end

function SpriteLoader:getMissingReport()
    return missingSprites
end

function SpriteLoader:clearCache()
    imageCache = {}
    animationCache = {}
    missingSprites = {}
end

function SpriteLoader:setFallbackEnabled(enabled)
    FALLBACK_ENABLED = enabled
end

-- Register procedural fallbacks from asset_manager
function SpriteLoader:registerProceduralFallbacks(fallbacks)
    self.proceduralFallbacks = fallbacks
end

-- Get raw image (for custom quad creation)
function SpriteLoader:getRawImage(category, name)
    local path = string.format("%s/%s/%s.png", SPRITE_PATH, category, name)
    return loadImageSafe(path)
end

-- Preload all sprites for a category
function SpriteLoader:preloadCategory(category)
    local items = {
        player = PLAYER_STATES,
        ui = {"health_full", "health_empty", "energy_full", "energy_empty",
              "dash_effect", "hit_effect", "menu_background", "button_normal",
              "button_hover", "button_pressed", "slider_track", "slider_handle",
              "checkbox_off", "checkbox_on", "keybind_bg"},
        weapons = {"sword", "gun", "projectile", "slash_effect"},
        backgrounds = {"layer_1", "layer_2", "layer_3"},
        particles = {"particle", "spark", "blood", "energy", "dash_trail"},
    }

    local list = items[category]
    if not list then return end

    for _, name in ipairs(list) do
        if category == "player" then
            for _, dir in ipairs(DIRECTIONS) do
                self:getPlayerSprite(name, dir)
                self:getPlayerAnimation(name, dir)
            end
        else
            local method = "get" .. category:sub(1,1):upper() .. category:sub(2) .. "Sprite"
            if self[method] then
                self[method](self, name)
            end
        end
    end
end

return SpriteLoader