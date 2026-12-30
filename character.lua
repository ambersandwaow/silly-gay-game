Char = Block:extend()

G.Chars = {}
Char.table = 'Chars'


function Char:init(t)
    t = t or {}
    t.y = t.y or 40
    t.layer = t.layer or 3
    t.moveAmt = G.moveAmt.x
    t.delta = {x = 0, y = 0}
    t.eyePos = {x = 0, y = 0}
    Char.super.init(self, t)
end

function Char:update(dt)
    if Char.super.update(self, dt) then return end
    local touch = self:isColliding()
    local iskb = (self:moveIf('d', {x = self.moveAmt * dt}) or self:moveIf('a', {x = -self.moveAmt * dt}))
    if self.colliding then
        local lowest = -math.huge
        for _, v in pairs(touch) do
            if v.y > lowest then
                lowest = v.y
            end
        end
        if self.colliding == 'd' then
            self.y = lowest - 9.999
            self.delta.y = 0
            self.eyePos = {x = 0, y = 2}
        elseif self.colliding == 'u' then
            self.y = lowest + 9.999
            self.eyePos = {x = 0, y = -2}
        elseif self.colliding == 'r' then
            self.delta.x = self.delta.x > 0 and self.delta.x or 0
            self.eyePos = {x = -2, y = 0}
        elseif self.colliding == 'l' then
            self.delta.x = self.delta.x < 0 and self.delta.x or 0
            self.eyePos = {x = 2, y = 0}
        end
        if Do.safeGet(G.keyboard, 'w', 'frame') then
            self.delta.y = -60
            self.y = self.y - 1
        elseif Do.safeGet(G.keyboard, 's', 'frame') then
            self.y = self.y + 10
        end
        self.delta.x = self.delta.x / (G.friction * (1 + dt))
        self.moveAmt = G.moveAmt.x
    else
        self.eyePos = {x = 0, y = 0}
        if iskb then
        else
            if self.delta.x < G.moveAmt.min and self.delta.x > -G.moveAmt.min then
                self.delta.x = 0
            end
        end
        self.moveAmt = G.moveAmt.x - (G.moveAmt.x / 2)
    end
    self.x = self.x + self.delta.x * dt
    self.y = self.y + self.delta.y * dt
    self.delta.y = self.delta.y + G.gravity * dt
    self.delta.x = self.delta.x / (G.friction * (1 + dt))
    if self.drawx < 0 or self.x + self.draww > G.screen.w or self.drawy < 0 or self.drawy + self.drawh > G.screen.h then
        G.pause = true
        Do.reset()
    end
end

function Char:draw()
    local remember = love.graphics.getShader()
    love.graphics.setShader()
    local x, y, w, h, s = self.drawx + 5, self.drawy - 1.4 * self.drawh, self.draww / 60, self.drawh / 60, G.scale / 60
    --head
    love.graphics.setColor(.3, .8, .7)
    love.graphics.rectangle('fill', x + w, y + h, s * 40, s * 40)
    love.graphics.setColor(.18, .5, .4)
    love.graphics.rectangle('fill', x + 15 * w, y + 40 * h, s * 10, s * 10)
    --torso
    love.graphics.polygon('fill', x + 20 * w, y + 60 * h, x + 34 * w, y +  60 * h, x + 30 * w, y +  85 * h, x + 35 * w, y + 110 * h, x + 20 * w, y + 110 * h)
    love.graphics.polygon('fill', x + 20 * w, y + 60 * h, x + 20 * w, y + 110 * h, x + 06 * w, y + 110 * h, x + 05 * w, y + 110 * h, x + 10 * w, y +  85 * h,
    x + 07 * w, y + 60 * h)
    --arms
    love.graphics.setColor(.4, .12, .3)
    love.graphics.rectangle('fill', x      + w, y + 55 * h, s * 7, s * 40)
    love.graphics.rectangle('fill', x + 33 * w, y + 55 * h, s * 7, s * 40)
    --chest
    love.graphics.setColor(.5, .18, .4)
    love.graphics.polygon('fill', x + w, y + 50 * h, x + w, y + 55 * h, x + 7 * w, y + 60 * h, x + 33 * w, y + 60 * h,
    x + 40 * w, y + 55 * h, x + 40 * w, y + 50 * h)
    love.graphics.setColor(.3, .8, .7)
    love.graphics.polygon('fill', x      + w, y + 50 * h, x      + w, y + 55 * h, x + 05 * w, y + 50 * h)
    love.graphics.polygon('fill', x + 40 * w, y + 50 * h, x + 40 * w, y + 55 * h, x + 35 * w, y + 50 * h)
    --eyes
    love.graphics.setColor(.5, .18, .4)
    love.graphics.circle("line", x + (30 + self.eyePos.x) * w, y + (20 + self.eyePos.y) * h, s * 5)
    love.graphics.circle("line", x + (10 + self.eyePos.x) * w, y + (20 + self.eyePos.y) * h, s * 5)
    love.graphics.circle('fill', x + (30 + self.eyePos.x) * w, y + (20 + self.eyePos.y) * h, s * 2.5)
    love.graphics.circle('fill', x + (10 + self.eyePos.x) * w, y + (20 + self.eyePos.y) * h, s * 2.5)
    --ears
    love.graphics.setColor(.5, .3, .1)
    love.graphics.polygon('fill', x      + w, y + h, x      + w, y + 25 * h, x + 10 * w, y + h)
    love.graphics.polygon('fill', x + 41 * w, y + h, x + 41 * w, y + 25 * h, x + 30 * w, y + h)
    --skirt
    love.graphics.setColor(.5, .18, .4)
    love.graphics.ellipse('fill', x + 20.5 * w, y + 130 * h, s * 20, s * 10)
    love.graphics.polygon('fill', x + 5 * w, y + 110 * h, x + 35 * w, y + 110 * h, x + 40 * w, y + 130 * h, x + w, y + 130 * h)
    love.graphics.setColor(1, 1, 1)
    --debug
    if G.debug then
        love.graphics.rectangle('line', self.drawx, self.drawy, self.draww, self.drawh, self.rx, self.ry)
        love.graphics.print(tostring(
            math.floor(self.delta.x), '  ', math.floor(self.delta.y), '\n',
            math.floor(self.x), ' ', math.floor(self.y)
        ), x, y - 30)
    end
    love.graphics.setShader(remember)
end

function Char:delete()
    Object.delete(self)
end

function Char:moveIf(key, amt)
    amt.x = amt.x or 0
    amt.y = amt.y or 0
    if G.keyboard[key] then
        self.delta.x = self.delta.x + amt.x
        self.delta.y = self.delta.y + amt.y
        return true
    end
end

function Char:isColliding()
    local ret, closest = Block.isColliding(self)
    if closest then
        local distx, disty = closest.x - self.x, closest.y - self.y
        local farthest = math.abs(distx) > math.abs(disty) and distx or disty
        local isx = farthest == distx
        if isx then
            self.colliding = farthest > 0 and 'l' or 'r'
        else
            self.colliding = farthest > 0 and 'd' or 'u'
        end
    end
    return ret
end

function Char.respawn(self)
    if self then
        Object.delete(self)
    else
        for _, v in pairs(G.Chars) do
            v:delete()
        end
    end
    Char()
end