Rectangle = Object:extend()

G.Rectangles = {}
Rectangle.table = 'Rectangles'

function Rectangle:init(t)
    Rectangle.super.init(self)
    t = t or {}
    t.fill = t.fill or false
    t.x = t.x or 30
    t.y = t.y or 30
    t.w = t.w or 50
    t.h = t.h or 50
    t.rx = t.r or 0
    t.ry = t.r or 0
    t.delta = t.delta or {x = 0, y = 0}
    t.delta.x = t.delta.x or 0
    t.delta.y = t.delta.y or 0
    t.friction = t.friction or (G.friction - 1) * (1.5 - math.random()) + 1
    t.sprite = t.sprite and (type(t.sprite) == 'table' and t.sprite or Do.randomFrom(G.assets.image))
    for i, v in pairs(t) do
        self[i] = v
    end
    self.id = #G.Rectangles
    self.children = {}
end

function Rectangle:draw()
    if self.sprite then
        love.graphics.draw(self.sprite, self.x, self.y)
    else
        love.graphics.rectangle(self.highlighted and 'fill' or 'line', self.x, self.y, self.w, self.h, self.rx, self.ry)
    end
end

function Rectangle:update(dt)
    self.highlighted = G.highlighted == self
    if G.wasd and self.highlighted then
        self:moveIf('s', {y = G.moveAmt.y * dt})
        self:moveIf('w', {y = -G.moveAmt.y * dt})
        self:moveIf('a', {x = -G.moveAmt.x * dt})
        self:moveIf('d', {x = G.moveAmt.x * dt})
    end
    if G.follow and self.highlighted and G.keyboard[1] then
        self.delta.x = -(self.x - G.cursor.x) * dt * G.moveAmt.x * 2
        self.delta.y = -(self.y - G.cursor.y) * dt * G.moveAmt.y * 2
    end
    self.x = self.x + self.delta.x * dt
    self.y = self.y + self.delta.y * dt
    self.delta.x = self.delta.x / self.friction
    self.delta.y = self.delta.y / self.friction
    if self.delta.x < G.moveAmt.min and self.delta.x > -G.moveAmt.min then
        self.delta.x = 0
    end
    if self.delta.y < G.moveAmt.min and self.delta.y > -G.moveAmt.min then
        self.delta.y = 0
    end
    if self.x < 0 then
        self.delta.x = -self.delta.x
        self.x = 0
    end
    if self.y < 0 then
        self.delta.y = -self.delta.y
        self.y = 0
    end
    if self.x + self.w > G.screen.w then
        self.delta.x = -self.delta.x
        self.x = G.screen.w - self.w
    end
    if self.y + self.h > G.screen.h then
        self.delta.y = -self.delta.y
        self.y = G.screen.h - self.h
    end
    self:isColliding()
end

function Rectangle:moveIf(key, amt)
    amt.x = amt.x or 0
    amt.y = amt.y or 0
    if G.keyboard[key] then
        self.delta.x = self.delta.x + amt.x
        self.delta.y = self.delta.y + amt.y
    end
end

function Rectangle:isColliding(cursor)
    self.colliding = false
    if cursor then
        self.colliding = Do.collisionCalc(self, G.cursor)
    else
        for _,v in pairs(G.Rectangles) do
            if v ~= self and Do.collisionCalc(self, v) then
                self.colliding = true
            end
        end
    end
    self.queueSound = not self.colliding
end