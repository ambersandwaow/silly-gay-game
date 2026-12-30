Ui = {}

local function resetlvl()
    Ui.pause()
    Do.reset()
end

function Ui.escapeMenu()
    UiE{layer = 4, key = 'ESCAPE', x = 4, y = 1, w = 8, h = 6.5, children = {
        escapeAttatch = {type = 'r', color = {0.1, 0.6, 0.5}, children = {
            {type = 'r', color = {0.1, 0.8, 0.65}, clicky = resetlvl, x = 1, y = 0.5, w = 6, h = 1, children = {
                {type = 't', text = 'restart', color = {1, 1, 1}, scale = 2, y = 0.2},
            }},
            {type = 'r', color = {0.1, 0.8, 0.65}, clicky = Ui.options, x = 1, y = 2, w = 6, h = 1, children = {
                {type = 't', text = 'options (doesnt work)', color = {1, 1, 1}, scale = 2, y = 0.2},
            }},
            {type = 'r', color = {0.1, 0.8, 0.65}, clicky = Ui.mainMenu, x = 1, y = 3.5, w = 6, h = 1, children = {
                {type = 't', text = 'main menu', color = {1, 1, 1}, scale = 2, y = 0.2},
            }},
            {type = 'r', color = {0.1, 0.8, 0.65}, clicky = Do.closeGame, x = 1, y = 5, w = 6, h = 1, children = {
                {type = 't', text = 'close game', color = {1, 1, 1}, scale = 2, y = 0.2},
            }}
        }}
    }}
end

function Ui.pause()
    local yea = UiE.get('ESCAPE')
    if yea then
        yea:delete()
    end
    local w, h = love.graphics.getDimensions()
    G.scale = G.scale * (w / G.screen.w)
    G.screen.w, G.screen.h = w, h
    G.pause = not G.pause
    if G.pause then
        Queues.physics.pause = true
        Ui.escapeMenu()
    else
        Queues.physics.pause = nil
    end
end

function Ui:options()
    --have to delete it so the clickies go away
    UiE.get('ESCAPE', UiE.delete)
    local bweh = UiE{layer = 4, key = 'ESCAPE', x = 4, y = 1, w = 8, h = 6.5, children = {
        escapeAttatch = {type = 'r', key = 'escapeAttatch', color = {0.1, 0.6, 0.5}, children = {
            {type = 'r', color = {0.1, 0.65, 0.8}, clicky = Ui.pause, x = 0.5, y = 6, w = 7, h = 0.4, children = {
                {type = 't', text = 'return', color = {1, 1, 1}, scale = 1, y = 0.01},
            }}
        }}
    }}
    local attatch = bweh.children.escapeAttatch
    local it, i = 0.5, 0
    for cat, v in pairs(G.settings) do
        if type(v) == 'table' then
            table.insert(attatch.children, {type = 'r', color = {0.1, 0.8, 0.65}, x = it, y = 0.5, w = 3.4, h = 5, children = {
                {type = 't', text = cat, color = {1, 1, 1}, y = 0.025},
            }})
            for name, _ in pairs(v) do
                table.insert(attatch.children, {type = 'r', color = {0.5, 0.2, 0.4}, clicky = Ui.editSettings, args = {cat, name},
                x = (cat == 'view' and 0.7 or 4.3), y = 0.8 + i, w = 3, h = 0.5, children = {
                    {type = 't', text = {tbl = G.settings, val = cat}, color = {1, 1, 1}},
                    {type = 't', text = {tbl = G.settings[cat], val = name}, y = 0.1, color = {1, 1, 1}}
                }})
            end
            i = i + 1
            --w iterator
            it = it + 3.6
        end
    end
end

function Ui.editSettings(cat, pos)
    Event(function()
        local menu = UiE{layer = 4, bg = {0, 0, 0, 0.6}, x = 5, y = 4, w = 6, children = {
            {type = 'r', color = {0.3, 0.5, 0.4}, children = {
                {type = 't', text = {tbl = G.settings[cat], val = pos}}
            }}
        }}
        for i, _ in pairs(G.keyboard) do
            if i == 'escape' then
                menu:delete()
            else
                G.settings[cat][pos] = i
                Do.saveSettings()
            end
        end
        return true
    end, {queue = 'graphic'})
end

function Ui.mainMenu()
    Event(function()
        local font = love.graphics.newFont('assets/font/waa.ttf', 14, 'normal', 25)
        UiE.get('ESCAPE', UiE.delete)
        UiE.get('main menu', UiE.delete)
        for _, v in pairs(G.Blocks) do
            v:delete()
        end
        UiE{key = 'main menu', layer = 2, x = 5, y = 3, w = 6, h = 3, children = {
            {color = {0.3, 0.5, 0.4}, children = {
                {type = 't', text = 'Level Select', scale = 2, x = 1.2, font = font},
                {x = 0.4, y = 0.6, w = 2, h = 2, color = {0.4, 0.75, 0.6}, clicky = Do.reset, args = {1}, children = {
                    {type = 't', text = '1', scale = 3, y = 0.6, color = {0.3, 0.5, 0.4}, font = font}
                }},
                {x = 3.5, y = 0.6, w = 2, h = 2, color = {0.4, 0.75, 0.6}, clicky = Do.reset, args = {2}, children = {
                    {type = 't', text = '2', scale = 3, y = 0.6, color = {0.3, 0.5, 0.4}, font = font}
                }}
            }}
        }}
        return true
    end, {queue = 'graphic'})
end