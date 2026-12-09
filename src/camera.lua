-- Camera System
-- Handles smooth camera following, screen shake, and coordinate transformation

local Camera = {}
Camera.__index = Camera

function Camera:new(gameWidth, gameHeight)
    local self = setmetatable({}, Camera)
    self.x = 0
    self.y = 0
    self.targetX = 0
    self.targetY = 0
    self.gameWidth = gameWidth
    self.gameHeight = gameHeight
    self.scale = 1
    self.rotation = 0

    -- Screen shake
    self.shakeIntensity = 0
    self.shakeDuration = 0
    self.shakeTimer = 0
    self.shakeOffsetX = 0
    self.shakeOffsetY = 0

    -- Smoothing
    self.lerpFactor = 0.1
    self.deadzone = 16 -- pixels before camera starts following

    -- Bounds
    self.bounds = nil -- {x, y, w, h} or nil for no bounds

    return self
end

function Camera:update(dt)
    -- Smooth follow with deadzone
    local dx = self.targetX - self.x
    local dy = self.targetY - self.y
    local dist = math.sqrt(dx*dx + dy*dy)

    if dist > self.deadzone then
        self.x = self.x + dx * self.lerpFactor
        self.y = self.y + dy * self.lerpFactor
    else
        self.x = self.targetX
        self.y = self.targetY
    end

    -- Screen shake
    if self.shakeTimer > 0 then
        self.shakeTimer = self.shakeTimer - dt
        local progress = 1 - (self.shakeTimer / self.shakeDuration)
        local currentIntensity = self.shakeIntensity * (1 - progress)
        self.shakeOffsetX = (math.random() - 0.5) * 2 * currentIntensity
        self.shakeOffsetY = (math.random() - 0.5) * 2 * currentIntensity
    else
        self.shakeOffsetX = 0
        self.shakeOffsetY = 0
    end

    -- Clamp to bounds
    if self.bounds then
        local halfW = self.gameWidth / (2 * self.scale)
        local halfH = self.gameHeight / (2 * self.scale)
        self.x = math.max(self.bounds.x + halfW, math.min(self.bounds.x + self.bounds.w - halfW, self.x))
        self.y = math.max(self.bounds.y + halfH, math.min(self.bounds.y + self.bounds.h - halfH, self.y))
    end
end

function Camera:setTarget(x, y)
    self.targetX = x
    self.targetY = y
end

function Camera:snapToTarget(x,y) 
    self.x = x
    self.y = y
end

function Camera:shake(intensity, duration)
    self.shakeIntensity = intensity or 5
    self.shakeDuration = duration or 0.3
    self.shakeTimer = self.shakeDuration
end

function Camera:setBounds(x, y, w, h)
    self.bounds = {x = x, y = y, w = w, h = h}
end

function Camera:clearBounds()
    self.bounds = nil
end

function Camera:attach()
    love.graphics.push()
    love.graphics.translate(
        math.floor(self.gameWidth / 2 - self.x - self.shakeOffsetX),
        math.floor(self.gameHeight / 2 - self.y - self.shakeOffsetY)
    )
    if self.rotation ~= 0 then
        love.graphics.rotate(self.rotation)
    end
end

function Camera:detach()
    love.graphics.pop()
end

function Camera:worldToScreen(wx, wy)
    local sx = (wx - self.x) * self.scale + self.gameWidth / 2
    local sy = (wy - self.y) * self.scale + self.gameHeight / 2
    return sx, sy
end

function Camera:screenToWorld(sx, sy)
    local wx = (sx - self.gameWidth / 2) / self.scale + self.x
    local wy = (sy - self.gameHeight / 2) / self.scale + self.y
    return wx, wy
end

function Camera:isVisible(x, y, w, h)
    w = w or 0
    h = h or 0
    local left = self.x - self.gameWidth / (2 * self.scale)
    local right = self.x + self.gameWidth / (2 * self.scale)
    local top = self.y - self.gameHeight / (2 * self.scale)
    local bottom = self.y + self.gameHeight / (2 * self.scale)
    return x + w > left and x < right and y + h > top and y < bottom
end

return Camera