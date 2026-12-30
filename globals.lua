G = {}
G = Object:extend()
G.Objects = {}

G.debug = true

G.follow = false
G.wasd = false

G.assets = {image = {}, font = {}, sound = {}, shader = {}}
G.dir = love.filesystem.getWorkingDirectory()
local w, h = love.graphics.getDimensions()
G.screen = {w = w, h = h, children = {}}
G.moveAmt = {x = 100, y = 100, min = 1}
G.cursor = {x = 0, y = 0, w = 1, h = 1}
G.wait = love.timer.getTime()
G.os = love.system.getOS()
G.offset = {x = 0, y = 0}
G.seed = os.time()
G.friction = 1.001
G.gravity = 100
G.keyboard = {}
G.pause = false
G.shaders = {}
G.opacity = 0
G.clicky = {}
G.quads = {}
G.audio = {}
G.scale = 30
G.score = 0
G.level = 1
G.delay = 1
G.time = 0
G.ids = {}
G.id = 0

--ts so ass :sob:
G.levels = {
    {
        {1, 0, 0, 0, 0, 1},
        {},
        {1, 0, 0, 1},
        {1, 1, 1, 1},
        {},
        {1, 1, 2, 1}
    },
    {
        {0, 0, 0, 1},
        {1, 0, 0, 1},
        {0, 0, 0, 1},
        {0, 0, 0, 1},
        {0, 0, 1, 1, 0, 0, 2},
        {1, 1, 1, 1}
    }
}

--settings prototype for the first time the game is launched\
--after that this will be overwritten as the game launches
G.settings = {
    file = "settings",
    keybinds = {
        offset = "lshift",
        scale = "lctrl",
        reset = "r"
    },
    view = {
        offsetDef = {
            x = 0,
            y = 0
        },
        scaleDef = 30,
        vsync = false
    }
}