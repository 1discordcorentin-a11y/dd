-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/hitfx/cl_hitfx.lua
-- Floating damage numbers (drawn in Lua: they follow 3D positions every frame, an HTML page would need a push per frame)
-- and hit / kill sounds. Data from hitfx/sv_hitfx.lua.
local numbers = {}
local nextSound = 0

local COLORS = {
    hp = Color(245, 247, 250),
    head = nil, -- theme "warning" (yellow), read at first use
    armor = nil, -- theme "armor" (blue)
}
local OUTLINE = Color(0, 0, 0, 220)

local function Colors()
    COLORS.head = COLORS.head or JailBreak:ThemeColor("warning")
    COLORS.armor = COLORS.armor or JailBreak:ThemeColor("armor")
    return COLORS
end

local function MakeFonts()
    local h = ScrH()
    surface.CreateFont("JB.DmgNum", { font = "Barlow Condensed", size = math.floor(h * 0.034), weight = 800, extended = true, antialias = true })
    surface.CreateFont("JB.DmgNumBig", { font = "Barlow Condensed", size = math.floor(h * 0.048), weight = 800, extended = true, antialias = true })
end
MakeFonts()
JailBreak.AddHook("OnScreenSizeChanged", MakeFonts, "HitFX_Fonts")

-- One number per hit and per kind; hits on the same player within mergeWindow add up
local function Add(victim, pos, amount, kind, killed)
    local now = RealTime()
    for _, n in ipairs(numbers) do
        if n.victim == victim and n.kind == kind and not n.crack and now - n.born < JailBreak.HitConfig.mergeWindow then
            n.amount = n.amount + amount
            n.killed = n.killed or killed
            n.born = now
            return
        end
    end
    numbers[#numbers + 1] = {
        victim = victim, pos = pos, amount = amount, kind = kind, killed = killed, born = now,
        -- each number leaves on its own side, like Fortnite
        dx = math.Rand(-1, 1) * ScrH() * 0.03, rise = ScrH() * math.Rand(0.05, 0.07),
        offset = kind == "armor" and -1 or 1,
    }
end

net.Receive("JailBreak:Hit", function()
    local victim = net.ReadUInt(8)
    local pos = net.ReadVector()
    local hp = net.ReadUInt(10)
    local ar = net.ReadUInt(10)
    local head = net.ReadBool()
    local killed = net.ReadBool()

    if ar > 0 then Add(victim, pos, ar, "armor", killed) end
    if hp > 0 then Add(victim, pos, hp, head and "head" or "hp", killed) end

    local s = JailBreak.HitConfig.sounds
    if killed then
        surface.PlaySound(s.kill)
    elseif RealTime() >= nextSound then
        nextSound = RealTime() + 0.05 -- shotguns: one sound, not ten
        surface.PlaySound(head and s.headshot or (hp == 0 and s.kevlar) or s.hit)
    end
end)

-- Helmet hit (gameplay/sv_helmet.lua): a helmet icon that cracks in two over the victim + "ting",
-- for the shooter only. Pieces = content/materials/jailbreak/helmet_crack_l.png / _r.png (same canvas, they fit).
local CRACK_L = Material("jailbreak/helmet_crack_l.png", "smooth mips")
local CRACK_R = Material("jailbreak/helmet_crack_r.png", "smooth mips")
net.Receive("JailBreak:HelmetHit", function()
    local victim = net.ReadUInt(8)
    local pos = net.ReadVector()
    local pierced = net.ReadBool()
    numbers[#numbers + 1] = {
        victim = victim, pos = pos, amount = 0, kind = "helmet", born = RealTime(), killed = false,
        crack = true, pierced = pierced,
        dx = 0, rise = 0, offset = 0,
    }
    local sounds = JailBreak.GameplayConfig.helmet.sounds or {}
    if #sounds > 0 then surface.PlaySound(sounds[math.random(#sounds)]) end
    nextSound = RealTime() + 0.05 -- no hit sound on top of the ting
end)

-- Cracked helmet: pops in whole, then the two halves split apart, tilt and fall, then fade.
-- Pierced (Deagle / AW): red tint and a faster, wider split.
local function DrawCrack(n, sp, t)
    local h = ScrH()
    local size = h * 0.06
    local pop = math.min(1, t / 0.15)
    local scale = 0.6 + 0.4 * (pop < 1 and (1 + 0.25 * math.sin(pop * math.pi)) or 1)
    local split = math.max(0, (t - 0.18) / 0.82)
    split = 1 - (1 - split) ^ 2 -- ease out
    local spread = (n.pierced and 0.75 or 0.5) * size * split
    local fall = h * 0.03 * split * split
    local tilt = (n.pierced and 40 or 25) * split
    local alpha = t < 0.6 and 255 or 255 * (1 - (t - 0.6) / 0.4)
    local x, y = sp.x, sp.y - h * 0.045
    local s = size * scale
    if n.pierced then surface.SetDrawColor(255, 120, 120, alpha) else surface.SetDrawColor(255, 255, 255, alpha) end
    surface.SetMaterial(CRACK_L)
    surface.DrawTexturedRectRotated(x - spread, y + fall, s, s, tilt)
    surface.SetMaterial(CRACK_R)
    surface.DrawTexturedRectRotated(x + spread, y + fall, s, s, -tilt)
end

local function EaseOutBack(t)
    local c = 1.7
    t = t - 1
    return 1 + (c + 1) * t * t * t + c * t * t
end

JailBreak.AddHook("HUDPaint", function(self)
    if #numbers == 0 then return end
    local now, life = RealTime(), JailBreak.HitConfig.life
    local col = Colors()
    for i = #numbers, 1, -1 do
        local n = numbers[i]
        local t = (now - n.born) / life
        if t >= 1 then
            table.remove(numbers, i)
        else
            local sp = n.pos:ToScreen()
            if sp.visible and n.crack then
                DrawCrack(n, sp, t)
            elseif sp.visible then
                -- pop (scale in), then drift up and to its side, falling back a little, then fade
                local pop = math.min(1, t / 0.18)
                local x = sp.x + n.dx * EaseOutBack(pop) + n.offset * ScrH() * 0.012
                local y = sp.y - n.rise * math.sin(math.min(1, t * 1.4) * math.pi * 0.5) + (t > 0.6 and (t - 0.6) * ScrH() * 0.05 or 0)
                local alpha = t < 0.65 and 255 or 255 * (1 - (t - 0.65) / 0.35)
                local c = col[n.kind] or col.hp
                local font = (n.killed or n.kind == "head") and "JB.DmgNumBig" or "JB.DmgNum"
                OUTLINE.a = alpha * 0.85
                draw.SimpleTextOutlined(tostring(n.amount), font, x, y, Color(c.r, c.g, c.b, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, OUTLINE)
            end
        end
    end
end, "HitFX_Draw")

