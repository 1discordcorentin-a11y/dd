-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/mining/cl_mining.lua
-- Mining feedback, client side (arcade feel). Only stock HL2/GMod sounds and materials: nothing new to download.
--  * halo + hit gauge on the rock you aim at with the pickaxe
--  * stone chips and dust where the pickaxe hits, squash of the rock (jb_rock/cl_init.lua)
--  * floating "+$" above the rock, small screen shake (miner only)
--  * on break: rock gibs, big dust cloud; gold ingot: golden sparkles, golden text and flash
--  * on respawn: dust ring while the rock comes out of the ground (jb_rock/cl_init.lua)

local PICKAXE = "weapon_jb_pickaxe"
local AIM_RANGE = 90            -- a bit more than the pickaxe range (72): the halo shows just before you can hit
local GAUGE_FADE = 0.25         -- s, gauge fade in/out
local FLOAT_LIFE = 1.2          -- s, floating money text
local FLOAT_RISE = 36           -- units the text goes up
local GIB_MODEL = "models/props_junk/rock001a.mdl"
local GIB_COUNT = 6
local GIB_LIFE = 3              -- s before a gib is gone (fades out the last GIB_FADE s)
local GIB_FADE = 0.6
local GOLD_FLASH_TIME = 0.5

util.PrecacheModel(GIB_MODEL)

-- Theme color with any alpha. Not JailBreak:ThemeColor(key, alpha): it caches one Color per alpha value,
-- and the fades here use a new alpha every frame.
local function Col(key, a)
    local c = JailBreak:ThemeColor(key)
    if not a then return c end
    return Color(c.r, c.g, c.b, a)
end
local SHADOW = Color(0, 0, 0, 200)

--[[ Aimed rock ]]

local target, shownRock, gaugeAlpha = nil, nil, 0

local function FindTarget()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return nil end
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= PICKAXE then return nil end
    local start = ply:GetShootPos()
    local tr = util.TraceHull({
        start = start,
        endpos = start + ply:GetAimVector() * AIM_RANGE,
        filter = ply,
        mins = Vector(-6, -6, -6),
        maxs = Vector(6, 6, 6),
        mask = MASK_SHOT_HULL,
    })
    local ent = tr.Entity
    if IsValid(ent) and ent:GetClass() == "jb_rock" then return ent end
end

--[[ Particles ]]

local function HitParticles(pos, normal)
    local em = ParticleEmitter(pos)
    if not em then return end
    for _ = 1, 10 do
        local p = em:Add("effects/fleck_cement" .. math.random(1, 2), pos + normal * 2)
        if p then
            local dir = (normal + VectorRand() * 0.7):GetNormalized()
            p:SetVelocity(dir * math.Rand(90, 200))
            p:SetDieTime(math.Rand(0.8, 1.4))
            p:SetStartAlpha(255)
            p:SetEndAlpha(255)
            local size = math.Rand(1.5, 3.5)
            p:SetStartSize(size)
            p:SetEndSize(size)
            p:SetRoll(math.Rand(0, 360))
            p:SetRollDelta(math.Rand(-6, 6))
            p:SetGravity(Vector(0, 0, -600))
            p:SetCollide(true)
            p:SetBounce(0.3)
            local c = math.random(90, 140)
            p:SetColor(c, c * 0.95, c * 0.9)
        end
    end
    for _ = 1, 3 do
        local p = em:Add("particle/particle_smokegrenade", pos + normal * 4)
        if p then
            p:SetVelocity(normal * 30 + VectorRand() * 20)
            p:SetDieTime(math.Rand(0.9, 1.4))
            p:SetStartAlpha(90)
            p:SetEndAlpha(0)
            p:SetStartSize(6)
            p:SetEndSize(22)
            p:SetRoll(math.Rand(0, 360))
            p:SetRollDelta(math.Rand(-1, 1))
            p:SetAirResistance(60)
            p:SetGravity(Vector(0, 0, -20))
            p:SetColor(125, 115, 105)
        end
    end
    em:Finish()
end

local function DustCloud(center, radius, count, up)
    local em = ParticleEmitter(center)
    if not em then return end
    for _ = 1, count do
        local dir = VectorRand()
        dir.z = math.abs(dir.z) * (up or 0.5)
        local p = em:Add("particle/particle_smokegrenade", center + dir * radius * 0.4)
        if p then
            p:SetVelocity(dir:GetNormalized() * math.Rand(60, 140))
            p:SetDieTime(math.Rand(1.4, 2.2))
            p:SetStartAlpha(130)
            p:SetEndAlpha(0)
            p:SetStartSize(radius * 0.35)
            p:SetEndSize(radius * 1.1)
            p:SetRoll(math.Rand(0, 360))
            p:SetRollDelta(math.Rand(-0.8, 0.8))
            p:SetAirResistance(90)
            p:SetGravity(Vector(0, 0, 15))
            p:SetColor(130, 120, 108)
        end
    end
    em:Finish()
end

local function GoldSparkles(center)
    local em = ParticleEmitter(center)
    if not em then return end
    for _ = 1, 40 do
        local p = em:Add("sprites/light_glow02_add", center + VectorRand() * 8)
        if p then
            local dir = VectorRand()
            dir.z = math.abs(dir.z) + 0.6
            p:SetVelocity(dir:GetNormalized() * math.Rand(120, 320))
            p:SetDieTime(math.Rand(1, 1.8))
            p:SetStartAlpha(255)
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(5, 9))
            p:SetEndSize(0)
            p:SetGravity(Vector(0, 0, -300))
            p:SetAirResistance(40)
            p:SetCollide(true)
            p:SetBounce(0.4)
            p:SetColor(255, math.random(190, 220), 70)
        end
    end
    em:Finish()
end

-- Respawn: dust ring at the foot of the rock while it comes out of the ground (called by jb_rock/cl_init.lua)
function JailBreak:MiningRiseDust(rock)
    if rock:IsDormant() then return end
    local radius = rock:BoundingRadius()
    local base = rock:GetPos() + Vector(0, 0, rock:OBBMaxs().z * 0.2)
    local em = ParticleEmitter(base)
    if not em then return end
    for i = 1, 14 do
        local a = (i / 14) * math.pi * 2
        local dir = Vector(math.cos(a), math.sin(a), 0)
        local p = em:Add("particle/particle_smokegrenade", base + dir * radius * 0.6)
        if p then
            p:SetVelocity(dir * math.Rand(60, 110) + Vector(0, 0, math.Rand(10, 40)))
            p:SetDieTime(math.Rand(1.2, 1.8))
            p:SetStartAlpha(110)
            p:SetEndAlpha(0)
            p:SetStartSize(radius * 0.25)
            p:SetEndSize(radius * 0.7)
            p:SetRoll(math.Rand(0, 360))
            p:SetAirResistance(80)
            p:SetColor(130, 120, 108)
        end
    end
    em:Finish()
end

--[[ Gibs ]]

local gibs = {}

local function BreakGibs(center, radius)
    for _ = 1, GIB_COUNT do
        local g = ents.CreateClientProp(GIB_MODEL)
        if not IsValid(g) then break end
        g:SetPos(center + VectorRand() * radius * 0.3)
        g:SetAngles(AngleRand())
        g:Spawn()
        g:SetRenderMode(RENDERMODE_TRANSCOLOR)
        g:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
        local phys = g:GetPhysicsObject()
        if IsValid(phys) then
            phys:Wake()
            local out = VectorRand()
            out.z = 0
            phys:SetVelocity(out:GetNormalized() * math.Rand(80, 180) + Vector(0, 0, math.Rand(150, 260)))
            phys:AddAngleVelocity(VectorRand() * 400)
        end
        gibs[#gibs + 1] = { ent = g, die = CurTime() + GIB_LIFE }
    end
end

--[[ Floating texts and gold flash ]]

local floats = {}
local goldFlashAt = -100

local function AddFloat(pos, text, colorKey, big)
    floats[#floats + 1] = { pos = pos, text = text, colorKey = colorKey, big = big, born = CurTime() }
end

--[[ Network ]]

net.Receive("JailBreak:MineHit", function()
    local rock = net.ReadEntity()
    local hitPos = net.ReadVector()
    local hitNormal = net.ReadNormal()
    local center = net.ReadVector()
    local radius = net.ReadFloat()
    local broken = net.ReadBool()
    local miner = net.ReadEntity()
    local money = net.ReadUInt(16)
    local goldMoney = net.ReadUInt(16)
    local mine = miner == LocalPlayer()

    HitParticles(hitPos, hitNormal)
    if IsValid(rock) then rock.JBSquashAt = CurTime() end

    if broken then
        BreakGibs(center, radius)
        DustCloud(center, radius, 12, 0.6)
        if goldMoney > 0 then GoldSparkles(center) end
    end

    if not mine then return end
    util.ScreenShake(hitPos, broken and 4 or 1.5, 40, broken and 0.45 or 0.15, 200)
    local textPos = center + Vector(0, 0, radius * 0.5)
    AddFloat(textPos, "+$" .. money, "success", false)
    if goldMoney > 0 then
        AddFloat(textPos + Vector(0, 0, 14), "LINGOT D'OR  +$" .. goldMoney, "warning", true)
        goldFlashAt = CurTime()
    end
end)

--[[ Hooks ]]

JailBreak.AddHook("Think", function(self)
    target = FindTarget()
    if IsValid(target) then shownRock = target end
    local goal = IsValid(target) and 1 or 0
    gaugeAlpha = math.Approach(gaugeAlpha, goal, FrameTime() / GAUGE_FADE)
    if gaugeAlpha <= 0 then shownRock = nil end

    -- gibs fade out then go away
    local now = CurTime()
    for i = #gibs, 1, -1 do
        local gib = gibs[i]
        if not IsValid(gib.ent) or now >= gib.die then
            if IsValid(gib.ent) then gib.ent:Remove() end
            table.remove(gibs, i)
        elseif gib.die - now < GIB_FADE then
            gib.ent:SetColor(Color(255, 255, 255, 255 * (gib.die - now) / GIB_FADE))
        end
    end
end, "Mining_Think")

JailBreak.AddHook("PreDrawHalos", function(self)
    if not IsValid(target) then return end
    local pulse = 2 + math.sin(CurTime() * 6)
    halo.Add({ target }, Col("prisoner"), pulse, pulse, 1, true, false)
end, "Mining_Halo")

local function DrawGauge()
    local rock = shownRock
    if not IsValid(rock) or gaugeAlpha <= 0 then return end
    local maxHits = math.max(rock:GetNW2Int("jb_max_hits", 4), 1)
    local left = math.Clamp(rock:GetNW2Int("jb_hits_left", maxHits), 0, maxHits)
    local top = rock:GetPos() + Vector(0, 0, rock:OBBMaxs().z * rock:GetModelScale() + 12)
    local sp = top:ToScreen()
    if not sp.visible then return end

    local a = gaugeAlpha
    local gap = math.Round(JailBreak:RespX(4))
    local pipH = math.Round(JailBreak:RespY(8))
    local totalW = math.Round(math.min(maxHits * JailBreak:RespX(26), JailBreak:RespX(200)))
    local pipW = math.max(math.floor((totalW - gap * (maxHits - 1)) / maxHits), 2)
    totalW = pipW * maxHits + gap * (maxHits - 1)
    local x0 = math.Round(sp.x - totalW / 2)
    local y0 = math.Round(sp.y - pipH / 2)
    local pad = math.Round(JailBreak:RespX(5))

    draw.RoundedBox(4, x0 - pad, y0 - pad, totalW + pad * 2, pipH + pad * 2, Col("hud-scrim", 184 * a))
    -- the pip that just broke flashes white for a moment
    local flash = rock.JBSquashAt and math.Clamp(1 - (CurTime() - rock.JBSquashAt) / 0.35, 0, 1) or 0
    for i = 1, maxHits do
        local x = x0 + (i - 1) * (pipW + gap)
        local col
        if i <= left then
            col = Col("prisoner", 255 * a)
        elseif i == left + 1 and flash > 0 then
            col = Color(255, 255, 255, 255 * a * flash)
        else
            col = Col("bg-700", 230 * a)
        end
        surface.SetDrawColor(col)
        surface.DrawRect(x, y0, pipW, pipH)
    end
end

local function DrawFloats()
    local now = CurTime()
    local fontSmall = JailBreak:Font("Barlow Condensed", 30)
    local fontBig = JailBreak:Font("Barlow Condensed", 42)
    for i = #floats, 1, -1 do
        local f = floats[i]
        local t = (now - f.born) / FLOAT_LIFE
        if t >= 1 then
            table.remove(floats, i)
        else
            local ease = 1 - (1 - t) ^ 3
            local sp = (f.pos + Vector(0, 0, FLOAT_RISE * ease)):ToScreen()
            if sp.visible then
                local alpha = t < 0.65 and 255 or 255 * (1 - (t - 0.65) / 0.35)
                local shadow = Color(SHADOW.r, SHADOW.g, SHADOW.b, SHADOW.a * alpha / 255)
                draw.SimpleTextOutlined(f.text, f.big and fontBig or fontSmall, sp.x, sp.y, Col(f.colorKey, alpha),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, shadow)
            end
        end
    end
end

local function DrawGoldFlash()
    local t = (CurTime() - goldFlashAt) / GOLD_FLASH_TIME
    if t < 0 or t >= 1 then return end
    local c = Col("warning")
    surface.SetDrawColor(c.r, c.g, c.b, 70 * (1 - t))
    surface.DrawRect(0, 0, ScrW(), ScrH())
end

JailBreak.AddHook("HUDPaint", function(self)
    DrawGoldFlash()
    DrawGauge()
    DrawFloats()
end, "Mining_HUD")

-- New round: the map is cleaned, forget what was in progress
JailBreak.AddHook("PostCleanupMap", function(self)
    for _, gib in ipairs(gibs) do if IsValid(gib.ent) then gib.ent:Remove() end end
    gibs, floats = {}, {}
end, "Mining_Clear")

