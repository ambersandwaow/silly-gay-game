UiE = Object:extend()


G.UiEs = {}
UiE.table = 'UiEs'

function UiE:init(t)
    UiE.super.init(self)
    t = t or {}
    t.x = t.x
    t.y = t.y
    t.rx = t.r or 0
    t.ry = t.r or 0
    t.layer = t.layer or 2
    t.w = t.w or 10
    t.h = t.h or 10
    for i, v in pairs(t) do
        self[i] = v
    end
    if self.key then
        G.screen.children[self.key] = self
    else
        table.insert(G.screen.children, self)
    end
    self:addToClicky()
end

function UiE:delete()
    UiE.super.delete(self)
    if self.key then
        G.screen.children[self.key] = nil
    else
        table.removee(G.screen.children, self)
    end
    self:removeFromClicky()
end

function UiE:draw(x, y, w, h, pillow)
    x = x or 0
    y = y or 0
    w = w or G.screen.w
    h = h or G.screen.h
    pillow = pillow or 0
    local dr = (self.r or 2.5) * (G.screen.w + G.screen.h) / 200
    local dx = ((self.x or 0) + pillow) * (G.screen.w / 16) + x
    local dy = ((self.y or 0) + pillow) * (G.screen.h / 9) + y
    local dw = (self.w or math.huge) * (G.screen.w / 16)
    local dh = (self.h or math.huge) * (G.screen.h / 9)
    dw = math.min(dw, w - dx + x) - pillow * (G.screen.w / 16)
    dh = math.min(dh, h - dy + y) - pillow * (G.screen.h / 9)
    self.pillow = self.pillow or 0.05
    if Object.is(self, UiE) then
        love.graphics.setColor(0, 0, 0, 0)
    elseif self.color then
        love.graphics.setColor(table.unpack(self.color))
    end
    if self.bg then
        love.graphics.setBackgroundColor(table.unpack(self.bg))
    end
    local oldsahder = love.graphics.getShader()
    if self.shader then
        love.graphics.setShader(self.shader)
        if self.shaderArgs then
            for name, val in pairs(self.shaderArgs) do
                G.shaders[self.shader]:send(name, val)
            end
        end
    end
    if not self.type or self.type == 'r' then
        love.graphics.rectangle('fill', dx, dy, dw, dh, dr)
    elseif self.type == 't' then
        self.color = self.color or {1, 1, 1}
        local scale = self.scale and (self.scale * G.screen.w / 800) or (G.screen.w / 800)
        local text = type(self.text) == 'table' and self.text.tbl[self.text.val] or self.text
        love.graphics.printf(text, (self.font or love.graphics.getFont()), dx, dy,
        (dw <= 0 and w or dw) / scale, ('center'), (self.rot or 0), self.scale)
    elseif self.type == 'i' then
        local remember
        if self.color then
            love.graphics.setColor(table.unpack(self.color))
            love.graphics.draw(self.image, dx, dy, self.r or 0, self.scale, self.scale)
        else
            remember = love.graphics.getColor()
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(self.image, dx, dy, self.r or 0, self.scale, self.scale)
            love.graphics.setColor(remember)
        end
    end
    if self.children then
        for _, v in pairs(self.children) do
            UiE.draw(v, dx, dy, dw, dh, self.pillow)
        end
    end
    love.graphics.setShader(oldsahder)
    self.dx, self.dy, self.dw, self.dh = dx, dy, dw, dh
end

function UiE:addToClicky()
    if self.clicky then
        table.insert(G.clicky, self)
    end
    if self.children then
        for _, v in pairs(self.children) do
            UiE.addToClicky(v)
        end
    end
end

function UiE:removeFromClicky()
    if self.clicky then
        table.removee(G.clicky, self)
    end
    if self.children then
        for _, v in pairs(self.children) do
            UiE.removeFromClicky(v)
        end
    end
end

function UiE:addKey()
    if self.key then
        table.insert(G.screen.children, self)
    end
    if self.children then
        for _, v in pairs(self.children) do
            UiE.addKey(v)
        end
    end
end

function UiE.get(key, func)
    for name, obj in pairs(G.screen.children) do
        if name == key or obj.key == key then
            if func then
                func(obj)
            end
            return obj
        end
    end
    return false
end