Do = {}

--lowkey not sure this is needed or if im even doing it right lol
function math.hyp(aa, ab, ba, bb)
    return math.sqrt((math.abs(aa - ba) ^ 2) + (math.abs(ab - bb) ^ 2))
end

function math.clamp(x, min, max)
    return math.min(max, math.max(x, min))
end

function math.step(x, min, max)
    local avg = (min + max) / 2
    local lb, ub = min - avg, max - avg
    return math.clamp((x - avg) * math.huge, lb, ub) + avg
end

if not table.unpack and unpack then
    table.unpack = unpack
end

function table.find(table, val)
    for index, v in pairs(table) do
        if v == val then
            return index
        end
    end
    return false
end

function table.removee(tabel, val)
    local index = table.find(tabel, val)
    if index then
        table.remove(tabel, index)
        return true
    end
    return false
end

function Do.scaleTable(table, amt)
    amt = amt or G.scale
    local ret = {}
    for i, v in pairs(table) do
        if type(v) == 'number' then
            ret[i] = v * amt
        end
    end
    return ret
end

function Do.mergetbl(a, b)
    local bb = b
    for _, v in pairs(a) do
        table.insert(bb, v)
    end
    return bb
end

function Do.closeGame(restart)
    Do.saveSettings()
    love.event.quit(restart and 'restart')
end

function Do.gaiafunction(dir, func)
    local items = love.filesystem.getDirectoryItems(dir)
    for _, v in pairs(items) do
        local type = love.filesystem.getInfo(dir..v).type
        if type == 'directory' then
            Do.gaiafunction(dir..v..'/', func)
        elseif type == 'file' then
            func(v, dir..v)
        end
    end
end

function Do.loadSounds(dir)
    dir = dir or 'assets/audio/'
    Do.gaiafunction(dir, function(file, path)
        local ext = file:sub(-4, -1)
        G.assets.sound[(file):sub(1, -5)] = {path = path, ext = ext}
    end)
end

function Do.loadShaders(dir)
    dir = dir or 'assets/shader/'
    Do.gaiafunction(dir, function(name, path)
        G.shaders[name:sub(1, -4)] = love.graphics.newShader((love.filesystem.read(path)))
    end)
end

function Do.randomFrom(t, seed)
    math.randomseed(seed or G.seed)
    local count = 0
    local pos = math.random(#t)
    for _, v in pairs(t) do
        count = count + 1
        if count == pos then
            return v
        end
    end
end

function Do.calcHighlighted(x, y)
    local min = math.huge
    for _,v in pairs(G.Rectangles) do
        local xaway, yaway = math.abs(v.x - x), math.abs(v.y - y)
        local dist = xaway + yaway
        if dist < min then
            min = dist
            G.highlighted = v
        end
    end
end

--why is the love canvas upside down bruh
--apparently all game canvases are?????
--what the fuck
function Do.collisionCalc(a, b, ui)
    local al, at, bl, bt, ar, ab, br, bb
    al, at = a.x, a.y
    ar, ab = al + a.w, at + a.h
    if ui then
        --doing this bc drawing ui uieents is weird
        bl, bt = b.dx, b.dy
        br, bb = bl + b.dw, bt + b.dh
    else
        bl, bt = b.x, b.y
        br, bb = bl + b.w, bt + b.h
    end
    return(
        ar > bl and
        al < br and
        ab > bt and
        at < bb
    )
end

function Do.frameResets()
    if G.keyboard.f1 then
        Do.closeGame()
    elseif G.keyboard.f2 then
        Do.closeGame('restart')
    end
    for _, key in pairs(G.keyboard) do
        key.frame = false
    end
    G.wheel = {x = 0, y = 0}
end

function Do.playSound(name, t)
    t = t or {}
    t.stream = (t.music or t.stream) and 'stream' or 'static'
    local s = G.audio[name]
    s = love.audio.newSource(G.assets.sound[name].path, t.stream)
    s:setVolume(.5)
    s:play()
    s:setLooping(t.music or false)
end

function Do.strToTbl(str)
    return assert(loadstring('return '..str))()
end

function Do.funcToStr(func)
    local info = debug.getinfo(func, 'S')
    local fun, str, i = love.filesystem.lines(info.short_src), '', 0
    for line in fun do
        i = i + 1
        if i > info.linedefined - 1 then
            str = ('%s%s\n'):format(str, line)
        elseif i < info.lastlinedefined + 1 then
            return str
        end
    end
    return str
end

--ts so ass :sob:
function Do.convert(v, to)
    local tv = type(v)
    if to == 'nil' then
        return nil
    elseif to == 's' or to == 'str' or to == 'string' then
        if tv == 'string' then
            return v
        elseif tv == 'table' then
            return Do.inspect(v)
        elseif tv == 'function' then
            return Do.funcToStr(v)
        else
            return tostring(v)
        end
    elseif to == 't' or to == 'tbl' or to == 'table' then
        if tv == 'table' then
            return v
        elseif tv == 'string' then
            return Do.strToTbl(v)
        else
            return{v}
        end
    elseif to == 'b' or to == 'bool' or to == 'boolean' then
        if tv == 'function' then
            return pcall(v) and true or false
        else
            return v and true or false
        end
    elseif to == 'n' or to == 'num' or to == 'number' then
        return tonumber(v)
    elseif to == 'f' or to == 'fun' or to == 'func' or to == 'function' then
        return function()
            return v
        end
    else
        error(('fuck you mean convert to %s bruhhh'):format(to))
    end
end

--idk why this doesnt work tbh
function Do.loadSettings(file)
    local cat, pos = '', ''
    file = file or G.settings.file
    for line in love.filesystem.lines(file) do
        if line:find('%!!') then
            cat = line:sub(3)
            G.settings[cat] = {}
        elseif line:find('%@@') then
            pos = line:sub(3)
        elseif line:find('$%$') then
            G.settings[cat][pos] = Do.strToTbl(line:sub(3))
        elseif line:find('%^^') then
            G.settings[cat][pos] = line:sub(3):format('%q')
        elseif line:find('%##') then
            G.settings[cat][pos] = tonumber(line:sub(3))
        elseif line:find('%~~') then
            G.settings[cat][pos] = line:sub(3)
        end
    end
end

function Do.saveSettings(file)
    local str = ''
    file = file or G.settings.file
    for cat, tbl in pairs(G.settings) do
        if cat ~= 'file' then
            str = str..('!!%s\n'):format(cat)
            for pos, val in pairs(tbl) do
                local ty = type(val)
                if ty == 'table' then
                    val = Do.inspect(val, {depth = math.huge, newline = ' ', indent = ''})
                end
                local head = ty == "number" and '##' or ty == "string" and '~~' or ty == "boolean" and '^^' or ty == "table" and '$$'
                str = str..('@@%s\n%s%s\n'):format(pos, head, val)
            end
        end
    end
    --removing trailing \n
    str = str:sub(1, -2)
    love.filesystem.write(file, str)
end

function Do.reset(level)
    Event.clear('physics')
    Event(function()
        UiE.get('main menu', UiE.delete)
        if level then G.level = level end
        for _, b in pairs(G.Blocks) do
            b:delete()
        end
        Char.respawn()
        for y, v in ipairs(G.levels[G.level]) do
            for x, vv in ipairs(v) do
                if vv == 2 then
                    Win{w = 10, h = 10, x = (x + 5) * 10, y = (y + 5) * 10}
                elseif vv ~= 0 then
                    Block{w = 10, h = 10, x = (x + 5) * 10, y = (y + 5) * 10}
                end
            end
        end
        G.pause = false
        return true
    end)
end

function Do.handleClicky(x, y)
    for _, v in pairs(G.clicky) do
        if Do.collisionCalc({x = x, y = y, w = 1, h = 1}, v, true) then
            if v.args then
                for _, arg in pairs(v.args) do
                    arg = arg == 'self' and v or arg
                end
                v.clicky(table.unpack(v.args))
            else
                v.clicky()
            end
        end
    end
end

function Do.easeVal(tbl, val, stop, amt, abs)
    Event(function(dt)
        local less = tbl[val] > stop
        tbl[val] = tbl[val] + amt * dt
        if abs and math.abs(tbl[val]) > stop then
            return true
        elseif less and tbl[val] > stop then
            return true
        elseif tbl[val] < stop then
            return true
        end
    end, {loop = true})
end

function Do.updateShaders(dt)
    local s = G.shaders
    s.distraction:send('time', G.time)
    s.bg:send('time', G.time)
end

function Do.getMemUsage()
    if G.os == 'Linux' then
        local file = io.popen('pgrep love')
        assert(file, 'no file')
        local pid = file:read('a')
        file:close()
        file = io.popen(('cat /proc/%s/status|grep RssAnon'):format(pid:sub(1, -2)))
        assert(file, 'no file again')
        local result = file:read('a'):sub(12, -5)
        file:close()
        return tonumber(result)
    end
end

--stole this from a balatro mod
function Do.safeGet(t, ...)
	for _, v in ipairs{...} do
		if not t or type(t) ~= "table" then
			return false
		end
		t = t[v]
	end
	return t
end

Do.inspect = require 'engine.inspect'

oldtostr = tostring
function tostring(...)
    local str = ''
    for _, v in pairs{...} do
        if type(v) == 'table' then
            str = ('%s %s'):format(str, Do.inspect(v, {noMT = true}))
        else
            str = ('%s %s'):format(str, oldtostr(v))
        end
    end
    return str
end

function string.fmt(s, ...)
    local yuh = {}
    for i, v in pairs{...} do
        yuh[i] = tostring(v)
    end
    return string.format(s, table.unpack(yuh))
end