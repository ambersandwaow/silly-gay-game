local s = G.shaders

s.distraction = love.graphics.newShader[[
    extern number time;

    number eel(number mod) {
        return (sin((time) / 4 + mod / 10) + 1) / 16.;
    }
    
    vec4 effect(vec4 color, Image texture, vec2 tc, vec2 sc) {
        vec4 tex = Texel(texture, tc);
        vec2 idk = sc / 10;
        tex.r = tex.r + fract(eel(-time) * idk.x);
        tex.g = tex.g + fract(eel(time) * idk.y);
        tex.rgb = tex.rgb * vec3(0.8);
        return tex * color;
    }
]]

s.aberrance = love.graphics.newShader[[
    vec4 effect(vec4 color, Image texture, vec2 tc, vec2 sc) {
        vec4 tex1 = Texel(texture, tc + vec2(-.5, 0) / tc);
        vec4 tex2 = Texel(texture, tc + vec2(.5, 0) / tc);
        vec4 tex  = Texel(texture, tc);

        tex.r = tex1.r;
        tex.g = tex2.g;

        return tex * color;
    }
]]

s.bg = love.graphics.newShader[[
    extern Image noise;
    extern Image nos;
    extern Image nosey;
    extern number time;
    extern vec2 rand;
    vec4 effect(vec4 color, Image texture, vec2 tc, vec2 sc) {
        vec4 tex = Texel(noise, ((sc / 20) + time * rand * 10) / 100);
        vec4 tex1 = Texel(nos, (sc / 20) / 100);
        vec4 tex2 = Texel(nosey, ((sc / 20) + time * rand * -10) / 100);
        return tex * tex1 * tex2;
    }
]]

function Do.changeBg(t)
    t = t or {}
    t.r = t.r or 1
    t.g = t.g or 1
    t.b = t.b or 1
    t.a = (t.a or 1) * 10
    for _, v in ipairs{'noise', 'nos', 'nosey'} do
        local noisy = love.image.newImageData(t.x or 10, t.y or 100)
        noisy:mapPixel(function()
            return math.random() * t.r, math.random() * t.g, math.random() * t.b, math.random() * t.a
        end)
        local ima = love.graphics.newImage(noisy)
        ima:setWrap("repeat", "repeat")
        s.bg:send(v, ima)
    end
end

local yea = {love.math.random() - 0.5, love.math.random() - 0.5}
s.bg:send('rand', yea)

Do.changeBg()