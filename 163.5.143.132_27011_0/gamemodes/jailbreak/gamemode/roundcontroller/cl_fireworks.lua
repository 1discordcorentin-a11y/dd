-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/roundcontroller/cl_fireworks.lua
-- End of round fireworks: draws in the sky of the map the rockets chosen by the server (sv_fireworks.lua).
-- Started and stopped by the end of round board (cl_round_summary.lua). Visual only.
-- The sparks are computed from their age (no per-frame simulation): same picture whatever the frame rate.
JailBreak.Fireworks = JailBreak.Fireworks or {}
local FW = JailBreak.Fireworks

local NIGHT = 0.8            -- how dark the sky gets during the show (0 = untouched). By day the colors would be washed out.
local VOLUME = 0.5
local SOUND_SPEED = 13500    -- units per second: a far burst is heard after it is seen
-- Half-Life 2 sounds, already on every client (the content/ folder of the gamemode is not sent to players)
local LAUNCH = { "weapons/flaregun/fire.wav" }
local BURST = { "weapons/explode3.wav", "weapons/explode4.wav", "weapons/explode5.wav" }
local CRACKLE = { "ambient/energy/spark1.wav", "ambient/energy/spark2.wav", "ambient/energy/spark3.wav", "ambient/energy/spark4.wav" }

-- n sparks, drag (1/s), fall (units/s²), life (s), tail (s of path shown behind each spark)
local KIND = {
    ball    = { n = 100, drag = 2.2, fall = 130, life = 1.9, tail = 0.16 },
    ring    = { n = 60,  drag = 2.0, fall = 110, life = 1.8, tail = 0.13 },
    willow  = { n = 90,  drag = 1.6, fall = 260, life = 2.8, tail = 0.45 },
    crackle = { n = 90,  drag = 2.4, fall = 120, life = 2.0, tail = 0.10 },
}
local GOLD = "#FFC94A"

local GLOW = Material("sprites/light_glow02_add")
local enabled = CreateClientConVar("jb_fireworks", "1", true, false, "End of round fireworks (0 = off)")

local show -- { start, rise, shells }

local function ToColor(hex)
    local r, g, b = tostring(hex):match("^#(%x%x)(%x%x)(%x%x)$")
    return Color(tonumber(r or "FF", 16), tonumber(g or "FF", 16), tonumber(b or "FF", 16))
end

function FW:Enabled()
    return enabled:GetBool()
end

local function Sparks(shell, kind)
    local list = {}
    -- a ring is a circle seen under a random angle
    local tilt = Angle(math.Rand(-60, 60), math.Rand(0, 360), 0)
    local right, up = tilt:Right(), tilt:Up()
    for i = 1, kind.n do
        local dir
        if shell.k == "ring" then
            local a = i / kind.n * math.pi * 2
            dir = right * math.cos(a) + up * math.sin(a)
        else
            local z, a = math.Rand(-1, 1), math.Rand(0, math.pi * 2)
            local flat, m = math.sqrt(1 - z * z), math.Rand(0.85, 1)
            dir = Vector(math.cos(a) * flat * m, math.sin(a) * flat * m, z * m)
        end
        list[i] = { x = dir.x, y = dir.y, z = dir.z, life = kind.life * math.Rand(0.75, 1), second = i % 3 == 0 }
    end
    return list
end

local function PlayAt(plan, delay, list, pos, volume, low, high)
    timer.Simple(delay + pos:Distance(EyePos()) / SOUND_SPEED, function()
        if show == plan then sound.Play(list[math.random(#list)], pos, 100, math.random(low, high), volume) end
    end)
end

function FW:Start(data)
    if not self:Enabled() or not istable(data.shells) then return end
    local plan = { start = CurTime(), rise = data.rise or 1, shells = {} }
    for _, s in ipairs(data.shells) do
        local kind = KIND[s.k] or KIND.ball
        plan.shells[#plan.shells + 1] = {
            t = s.t, kind = kind, radius = s.r, crackle = s.k == "crackle",
            ground = Vector(s.x, s.y, s.g), pos = Vector(s.x, s.y, s.z),
            a = ToColor(s.k == "willow" and GOLD or s.a), b = ToColor(s.k == "willow" and GOLD or s.b), sparks = Sparks(s, kind),
        }
        plan.stop = math.max(plan.stop or 0, s.t + plan.rise + kind.life)
    end
    show = plan
    for _, s in ipairs(plan.shells) do
        PlayAt(plan, s.t, LAUNCH, s.ground, VOLUME * 0.5, 100, 120)
        PlayAt(plan, s.t + plan.rise, BURST, s.pos, VOLUME, 85, 115)
        if s.crackle then
            for i = 1, 4 do PlayAt(plan, s.t + plan.rise + 0.9 + i * 0.12, CRACKLE, s.pos, VOLUME * 0.6, 110, 140) end
        end
    end
end

function FW:Stop()
    show = nil
end

-- One color object reused for every line: this runs hundreds of times per frame
local tint = Color(255, 255, 255)
local from, to = Vector(), Vector()

local function Tint(c, alpha)
    tint.r, tint.g, tint.b, tint.a = c.r, c.g, c.b, math.Clamp(alpha, 0, 1) * 255
    return tint
end

local WHITE, TRAIL = Color(255, 245, 225), Color(255, 190, 110)

local function DrawRocket(s, p, width)
    local function Height(u) u = math.max(0, u) return s.ground.z + (s.pos.z - s.ground.z) * (1 - (1 - u) * (1 - u)) end
    from:SetUnpacked(s.pos.x, s.pos.y, Height(p))
    to:SetUnpacked(s.pos.x, s.pos.y, Height(p - 0.14))
    render.SetColorMaterial()
    render.DrawBeam(from, to, width * 1.5, 0, 1, Tint(TRAIL, 0.6))
    render.SetMaterial(GLOW)
    render.DrawSprite(from, width * 14, width * 14, Tint(WHITE, 1))
end

local function DrawBurst(s, age, width)
    local kind = s.kind
    -- distance covered and fall after "t" seconds, with air drag: the same for every spark of the burst
    local function Path(t)
        local f = (1 - math.exp(-kind.drag * t)) / kind.drag
        return f * kind.drag * s.radius, kind.fall / kind.drag * (t - f)
    end
    local reach, fall = Path(age)
    local reach2, fall2 = Path(math.max(0, age - kind.tail))
    local ox, oy, oz = s.pos.x, s.pos.y, s.pos.z

    render.SetColorMaterial()
    for i, sp in ipairs(s.sparks) do
        local left = 1 - age / sp.life
        if left > 0 then
            from:SetUnpacked(ox + sp.x * reach, oy + sp.y * reach, oz + sp.z * reach - fall)
            to:SetUnpacked(ox + sp.x * reach2, oy + sp.y * reach2, oz + sp.z * reach2 - fall2)
            render.DrawBeam(from, to, width, 0, 1, Tint(sp.second and s.b or s.a, left * 1.8))
        end
    end

    render.SetMaterial(GLOW)
    if age < 0.5 then -- soft light at the center when it opens
        local size = s.radius * 2.2
        render.DrawSprite(s.pos, size, size, Tint(s.a, 0.5 * (1 - age / 0.5)))
    end
    for i, sp in ipairs(s.sparks) do
        local left = 1 - age / sp.life
        -- a bright head on one spark out of two; crackle: they end in small white flashes
        local flash = s.crackle and left < 0.45 and math.random() < 0.25
        if left > 0 and (i % 2 == 0 or flash) then
            local size = width * (flash and 16 or 8)
            from:SetUnpacked(ox + sp.x * reach, oy + sp.y * reach, oz + sp.z * reach - fall)
            render.DrawSprite(from, size, size, Tint(flash and WHITE or (sp.second and s.b or s.a), flash and 1 or left * 1.8))
        end
    end
end

JailBreak.AddHook("PostDrawTranslucentRenderables", function(self, depth, skybox, skybox3d)
    if not show or depth or skybox or skybox3d then return end
    local now = CurTime() - show.start
    if now > show.stop then show = nil return end

    local eye, forward = EyePos(), EyeAngles():Forward()
    local fog = render.GetFogMode()
    render.FogMode(MATERIAL_FOG_NONE)
    for _, s in ipairs(show.shells) do
        local age = now - s.t - show.rise
        if age > -show.rise and age < s.kind.life then
            local to_shell = s.pos - eye
            local dist = to_shell:Length()
            if to_shell:Dot(forward) > -s.radius then -- not behind me
                local width = math.max(5, dist * 0.0032) -- far sparks stay visible (about 2 pixels)
                if age < 0 then DrawRocket(s, 1 + age / show.rise, width) else DrawBurst(s, age, width) end
            end
        end
    end
    render.FogMode(fog)
end, "Fireworks_Draw")

-- Night falls on the sky for the time of the show
JailBreak.AddHook("PostDraw2DSkyBox", function(self)
    if not show or NIGHT <= 0 then return end
    local now = CurTime() - show.start
    local a = math.Clamp(math.min(now / 0.8, (show.stop - now) / 1.5), 0, 1) * NIGHT
    if a <= 0 then return end
    local forward = EyeAngles():Forward()
    render.OverrideDepthEnable(true, false) -- the sky must stay behind everything
    cam.Start3D(vector_origin, EyeAngles())
        render.SetColorMaterial()
        render.DrawQuadEasy(forward * 20, -forward, 400, 400, Color(8, 11, 24, a * 255), 0)
    cam.End3D()
    render.OverrideDepthEnable(false, false)
end, "Fireworks_Night")

