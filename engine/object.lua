--taken from https://github.com/a327ex/SNKRX/blob/master/engine/game/object.lua
--see https://github.com/a327ex/SNKRX/blob/master/LICENSE
--i modified it a lot tbh

Object = {}
Object.__index = Object

Object.table = 'Objects'

--adds self to all object tables in hirarchy
function Object:init(...)
    local cls = self
    while cls do
        if not G[cls.table] then print(cls.table) end
        table.insert(G[cls.table], self)
        cls = cls.super
    end
end

--removes self from all object tables in hirarchy
function Object:delete()
    local cls = self
    while cls do
        for i, v in pairs(G[cls.table]) do
            if v == self then
                table.remove(G[cls.table], i)
                break
            end
        end
        cls = cls.super
    end
end

function Object:extend()
    local cls = {}
    for k, v in pairs(self) do
        if k:find("__") == 1 or type(v) == 'function' then
            cls[k] = v
        end
    end
    cls.__index = cls
    cls.super = self
    setmetatable(cls, self)
    return cls
end

function Object:is(T)
    local mt = getmetatable(self)
    while mt do
        if mt == T then
            return true
        end
        mt = getmetatable(mt)
    end
    return false
end

function Object:__call(...)
    local obj = setmetatable({}, self)
    obj:init(...)
    return obj
end