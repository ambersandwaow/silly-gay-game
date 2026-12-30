Win = Block:extend()


G.Wins = {}
Win.table = 'Wins'

function Win:init(t)
    t = t or {}
    t.pulse = 2
    self.super.init(self, t)
    self.layer = 3
    Do.easeVal(self, 'pulse', 4, 2, true)
end

function Win:update()
    if self.super.update(self) then return end
    if math.abs(self.pulse) > 2 then
        Do.easeVal(self, 'pulse', self.pulse, -self.pulse, true)
    end
    local hi = self:isColliding()
    for _, v in ipairs(hi) do
        if v:is(Char) then
            self:win()
            break
        end
    end
end

function Win:win()
    G.winning = true
    Do.playSound('eggDelta')
    Event(function()
        Queues.physics.pause = true
        Ui.mainMenu()
        Event(function()
            Event.clear()
            G.winning = false
            Event(function()
                for _, v in pairs(G.Blocks) do
                    v:delete()
                end
                return true
            end, {queue = 'graphic'})
            return true
        end, {queue = 'graphic'})
        return true
    end)
end

function Win:draw()
    local font = love.graphics.newFont('assets/font/comfortaa.ttf', G.scale / 2)
    local r, g, b, a = love.graphics.getColor()
    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.printf('↑', font, self.drawx + self.draww / 2, self.drawy + self.drawh * 1.2, 100)
    love.graphics.printf('→', font, self.drawx - self.draww / 2, self.drawy + self.drawh / 4, 100)
    love.graphics.printf('↓', font, self.drawx + self.draww / 2, self.drawy - self.drawh / 1.2, 100)
    love.graphics.printf('←', font, self.drawx + self.draww * 1.2, self.drawy + self.drawh / 4, 100)
    love.graphics.setColor(r, g, b, a)
end