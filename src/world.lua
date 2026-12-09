-- World/Map System
-- Handles level data, collision, background rendering, and entities

local World = {}
World.__index = World

local AssetManager = require 'src.asset_manager'
local Enemy = require 'src.enemy'

function World:new()
    local self = setmetatable({}, World)
    self.width = 4000
    self.height = 3000
    self.tileSize = 16
    self.tiles = {}
    self.entities = {}
    self.particles = {}
    self.projectiles = {}

    -- Generate procedural world
    self:generate()

    -- Enemy spawner
    self.enemySpawner = Enemy.Spawner:new(self)

    return self
end

function World:generate()
    -- Simple procedural generation for now
    local tw = math.ceil(self.width / self.tileSize)
    local th = math.ceil(self.height / self.tileSize)

    for y = 0, th - 1 do
        self.tiles[y] = {}
        for x = 0, tw - 1 do
            -- Border walls
            if x == 0 or x == tw - 1 or y == 0 or y == th - 1 then
                self.tiles[y][x] = 1 -- Wall
            -- Random structures
            elseif math.random() < 0.02 then
                self.tiles[y][x] = 1
            -- Floor
            else
                self.tiles[y][x] = 0
            end
        end
    end

    -- Add some rooms/structures
    self:addRoom(50, 50, 20, 15)
    self:addRoom(150, 80, 15, 12)
    self:addRoom(80, 150, 25, 10)

    -- Spawn initial enemies
    self:spawnInitialEnemies()
end

function World:spawnInitialEnemies()
    local spawnPoints = {
        {x = 600, y = 400},
        {x = 800, y = 600},
        {x = 1000, y = 300},
        {x = 1200, y = 800},
        {x = 500, y = 1000},
    }

    for _, pos in ipairs(spawnPoints) do
        local tx = math.floor(pos.x / self.tileSize)
        local ty = math.floor(pos.y / self.tileSize)
        if not self:isSolid(tx, ty) then
            local enemy = Enemy:new(pos.x, pos.y, 'enemy_basic')
            self:addEntity(enemy)
        end
    end
end

function World:addRoom(tx, ty, w, h)
    for y = ty, ty + h - 1 do
        for x = tx, tx + w - 1 do
            if y == ty or y == ty + h - 1 or x == tx or x == tx + w - 1 then
                self.tiles[y][x] = 1
            else
                self.tiles[y][x] = 0
            end
        end
    end
end

function World:update(dt, input)
    -- Update enemy spawner
    if self.enemySpawner then
        self.enemySpawner:update(dt)
    end

    -- Update entities
    for i = #self.entities, 1, -1 do
        local e = self.entities[i]
        if e.update then
            e:update(dt, input, self)
        end
        if e.dead then
            table.remove(self.entities, i)
        end
    end

    -- Update projectiles
    for i = #self.projectiles, 1, -1 do
        local p = self.projectiles[i]
        p:update(dt, self)
        if p.dead then
            table.remove(self.projectiles, i)
        end
    end

    -- Update particles
    for i = #self.particles, 1, -1 do
        local part = self.particles[i]
        part:update(dt)
        if part.dead then
            table.remove(self.particles, i)
        end
    end
end

function World:resolveCollision(oldX, oldY, newX, newY, w, h)
    local tx = self.tileSize
    local halfW = w / 2
    local halfH = h / 2

    -- Check X movement
    local finalX = newX
    local finalY = oldY

    local leftTile = math.floor((finalX - halfW) / tx)
    local rightTile = math.floor((finalX + halfW - 0.01) / tx)
    local topTile = math.floor((finalY - halfH) / tx)
    local bottomTile = math.floor((finalY + halfH - 0.01) / tx)

    for y = topTile, bottomTile do
        for x = leftTile, rightTile do
            if self:isSolid(x, y) then
                local tileX = x * tx
                local tileY = y * tx
                if newX > oldX then
                    finalX = tileX - halfW
                else
                    finalX = tileX + tx + halfW
                end
            end
        end
    end

    -- Check Y movement
    newX = finalX
    finalY = newY

    leftTile = math.floor((newX - halfW) / tx)
    rightTile = math.floor((newX + halfW - 0.01) / tx)
    topTile = math.floor((finalY - halfH) / tx)
    bottomTile = math.floor((finalY + halfH - 0.01) / tx)

    for y = topTile, bottomTile do
        for x = leftTile, rightTile do
            if self:isSolid(x, y) then
                local tileX = x * tx
                local tileY = y * tx
                if newY > oldY then
                    finalY = tileY - halfH
                else
                    finalY = tileY + tx + halfH
                end
            end
        end
    end

    return finalX, finalY
end

function World:isSolid(tx, ty)
    if ty < 0 or ty >= #self.tiles then return true end
    local row = self.tiles[ty]
    if not row then return true end
    if tx < 0 or tx >= #row then return true end
    return row[tx] == 1
end

function World:getTile(tx, ty)
    if ty < 0 or ty >= #self.tiles then return 1 end
    local row = self.tiles[ty]
    if not row then return 1 end
    if tx < 0 or tx >= #row then return 1 end
    return row[tx]
end

function World:addEntity(entity)
    entity.world = self
    table.insert(self.entities, entity)
end

function World:addProjectile(projectile)
    table.insert(self.projectiles, projectile)
end

function World:addParticle(particle)
    table.insert(self.particles, particle)
end

function World:draw(camera)
    local tx = self.tileSize
    local tw = math.ceil(self.width / tx)
    local th = math.ceil(self.height / tx)

    -- Draw parallax background layers
    self:drawBackground(camera)

    -- Draw tiles (only visible ones)
    local startX = math.max(0, math.floor((camera.x - camera.gameWidth / (2 * camera.scale)) / tx))
    local endX = math.min(tw - 1, math.floor((camera.x + camera.gameWidth / (2 * camera.scale)) / tx))
    local startY = math.max(0, math.floor((camera.y - camera.gameHeight / (2 * camera.scale)) / tx))
    local endY = math.min(th - 1, math.floor((camera.y + camera.gameHeight / (2 * camera.scale)) / tx))

    local tileImg = AssetManager.images.tiles
    local tileQuads = {}
    for i = 0, 3 do
        for j = 0, 7 do
            table.insert(tileQuads, love.graphics.newQuad(j * 16, i * 16, 16, 16, tileImg:getDimensions()))
        end
    end

    for y = startY, endY do
        for x = startX, endX do
            local tileId = self.tiles[y][x]
            if tileId > 0 then
                local quad = tileQuads[tileId + 1] or tileQuads[1]
                love.graphics.draw(tileImg, quad, x * tx, y * tx)
            end
        end
    end

    -- Draw entities
    for _, e in ipairs(self.entities) do
        if e.draw then e:draw() end
    end

    -- Draw projectiles
    for _, p in ipairs(self.projectiles) do
        if p.draw then p:draw() end
    end

    -- Draw particles
    for _, part in ipairs(self.particles) do
        if part.draw then part:draw() end
    end
end

function World:drawBackground(camera)
    -- Parallax layers
    local layers = {
        {img = AssetManager.images.bg_layer1, speed = 0.1},
        {img = AssetManager.images.bg_layer2, speed = 0.3},
        {img = AssetManager.images.bg_layer3, speed = 0.6},
    }

    for _, layer in ipairs(layers) do
        local img = layer.img
        local iw, ih = img:getDimensions()
        local speed = layer.speed

        -- Calculate offset based on camera position
        local ox = (camera.x * speed) % iw
        local oy = (camera.y * speed) % ih

        -- Draw tiling background
        local startX = math.floor((camera.x - camera.gameWidth / (2 * camera.scale)) / iw) - 1
        local endX = math.floor((camera.x + camera.gameWidth / (2 * camera.scale)) / iw) + 1
        local startY = math.floor((camera.y - camera.gameHeight / (2 * camera.scale)) / ih) - 1
        local endY = math.floor((camera.y + camera.gameHeight / (2 * camera.scale)) / ih) + 1

        for y = startY, endY do
            for x = startX, endX do
                love.graphics.setColor(1, 1, 1, 0.3 + (1 - speed) * 0.3)
                love.graphics.draw(img, (x * iw) + ox, (y * ih) + oy)
            end
        end
    end

    love.graphics.setColor(1, 1, 1, 1)
end

function World:screenShake(intensity, duration)
    -- Handled by camera
end

return World