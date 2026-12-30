Block = Object:extend()


G.Blocks = {}
Block.table = 'Blocks'

function Block:init(t)
    Block.super.init(self)
    t = t or {}
    t.x = t.x or 60
    t.y = t.y or 60
    t.rx = t.r or 0
    t.ry = t.r or 0
    t.layer = t.layer or 2
    if t.sprite then
        t.sprite = type(t.sprite) ~= 'boolean' and t.sprite or Do.randomFrom(G.assets.image)
        if t.quad then
            _, _, t.w, t.h = t.quad:getViewport()
        else
            t.w = t.sprite:getWidth()
            t.h = t.sprite:getHeight()
        end
    else
        t.w = t.w or 10
        t.h = t.h or 10
    end
    t.draw = t.draw or Block.draw
    for i, v in pairs(t) do
        self[i] = v
    end
    self.drawx = self.x * G.scale / 10
    self.drawy = self.y * G.scale / 10
    self.draww = self.w * G.scale / 10
    self.drawh = self.h * G.scale / 10
end

function Block:delete()
    Event(function()
        Block.super.delete(self)
        return true
    end)
end

function Block:update()
    if Queues.physics.pause or G.winning then return true end
    self.drawx = self.x * G.scale / 10 + G.offset.x
    self.drawy = self.y * G.scale / 10 + G.offset.y
    self.draww = self.w * G.scale / 10
    self.drawh = self.h * G.scale / 10
end

function Block:draw()
    --i have no clue why i have to do this
    if self:is(Char) then
        Char.draw(self)
        return
    end
    local remember = love.graphics.getShader()
    love.graphics.setShader(G.shaders.distraction)
    love.graphics.rectangle('fill', self.drawx, self.drawy, self.draww, self.drawh, self.rx, self.ry)
    love.graphics.setShader(remember)
    if self:is(Win) then
        Win.draw(self)
    end
end

function Block:isColliding()
    self.colliding = false
    local x, y, dist, closest, ret = self.x, self.y, math.huge, false, {}
    for _, v in pairs(G.Blocks) do
        if v ~= self and Do.collisionCalc(self, v) then
            local hyp = math.hyp(x, y, v.x, v.y)
            if dist > hyp then
                dist = hyp
                closest = v
            end
            self.colliding = true
            table.insert(ret, v)
        end
    end
    return ret, closest
end