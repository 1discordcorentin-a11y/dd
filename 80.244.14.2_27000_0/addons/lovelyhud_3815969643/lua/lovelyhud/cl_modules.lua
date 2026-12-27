-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_modules.lua
--[[
    lovelyHud – HUD elements ("modules")

    Every module is one row inside a box. Players arrange boxes and rows in the editor.
    Fields: label (English, LovelyHud.L translates it), group, Available(ctx), Height(ctx),
    Draw(ctx, x, y, w). Optional: Animated (comes and goes smoothly instead of popping, see
    cl_hud.lua; its Draw returns how wide the content is) with OnGone() once it's gone.

    While the editor is open (ctx.preview), modules without real data
    (e.g. DarkRP rows on Sandbox) draw sample data so they can still be placed.
]]

local D = LovelyHud.Draw
local S = D.S
local L = LovelyHud.L

LovelyHud.Modules = {}
LovelyHud.ModuleOrder = {}

local function Register(id, mod)
    mod.id = id
    LovelyHud.Modules[id] = mod
    table.insert(LovelyHud.ModuleOrder, id)
end

local function Always() return true end

local function SampleMoney(n)
    return "$" .. string.Comma(n)
end

-- true in the minimal style (ctx can be missing when the editor only asks for a row's height)
local function Min(ctx)
    return ctx ~= nil and ctx.minimal == true
end

------------------------------------------------------------------------
-- Name, job, money
------------------------------------------------------------------------

Register("name", {
    label = "Name",
    group = "info",
    Available = Always,
    Height = function(ctx) return D.FontHeight(D.Font("LovelyHud_Title", Min(ctx))) end,
    Draw = function(ctx, x, y, w)
        local font = D.Font("LovelyHud_Title", Min(ctx))
        D.Text(D.FitText(ctx.ply:Nick(), font, w), font, x, y, ctx.colors.Text)
    end,
})

local sampleTeamColor = Color(32, 200, 110)

Register("job", {
    label = "Job",
    group = "info",
    Available = function(ctx) return ctx.darkrp end,
    Height = function(ctx) return D.FontHeight(D.Font("LovelyHud_Small", Min(ctx))) end,
    Draw = function(ctx, x, y, w)
        local ply, c, m = ctx.ply, ctx.colors, Min(ctx)
        local font = D.Font("LovelyHud_Small", m)
        local job, teamColor, license = L"Citizen", sampleTeamColor, true

        if ctx.darkrp then
            job = ply:getDarkRPVar("job") or team.GetName(ply:Team())
            teamColor = team.GetColor(ply:Team())
            license = ply:getDarkRPVar("HasGunlicense")
        end

        -- dot in the team color, then the job, then the gun license if the player has one
        local smallH, dot, iconSize, gap = D.FontHeight(font), S(m and 6 or 8), S(m and 14 or 18), S(m and 5 or 6)
        D.Dot(x, y + math.floor((smallH - dot) / 2), dot, teamColor)

        local jobX = x + dot + gap
        local maxW = x + w - jobX - (license and iconSize + gap or 0)
        local jobW = D.Text(D.FitText(D.Case(job), font, maxW), font, jobX, y, c.TextDim)

        if license then
            D.Icon(D.Mat.License, jobX + jobW + gap + iconSize / 2, y + smallH / 2, iconSize, c.License)
        end
    end,
})

-- The area you're in (cl_locations.lua), under the job: a pin in the column of the job's dot.
-- It comes and goes smoothly (Animated, see cl_hud.lua), and a new area's name slides in over the old one.
local SWITCH_TIME = 0.4 -- seconds
local place = {}        -- the name on screen, the one it replaces and when that happened

local function EaseOut(t) return 1 - (1 - t) ^ 3 end

Register("location", {
    label = "Location",
    group = "info",
    Animated = true,
    Available = function() return LovelyHud.Location ~= nil end,
    OnGone = function() place.name, place.old = nil, nil end, -- the next area comes in fresh
    Height = function(ctx) return D.FontHeight(D.Font("LovelyHud_Small", Min(ctx))) end,
    Draw = function(ctx, x, y, w)
        -- after you left an area, it keeps that area's name while it goes
        local name = LovelyHud.Location or ctx.preview and L"Downtown" or place.name or ""
        if name ~= place.name then
            place.old, place.name, place.since = place.name, name, RealTime()
        end
        local t = place.old and EaseOut(math.Clamp((RealTime() - place.since) / SWITCH_TIME, 0, 1)) or 1
        if t >= 1 then place.old = nil end

        local m = Min(ctx)
        local font, color = D.Font("LovelyHud_Small", m), ctx.colors.TextDim
        local h, dot, gap, icon = D.FontHeight(font), S(m and 6 or 8), S(m and 5 or 6), S(m and 11 or 13)
        -- the pin pulses once when the area changes
        D.Icon(D.Mat.Pin, x + dot / 2, y + h / 2, icon * (1 + 0.25 * math.sin(t * math.pi)), ctx.colors.Accent)

        -- the old name rises out of the row, the new one rises into it (the row clips both)
        local textX = x + dot + gap
        local maxW, rise = x + w - textX, math.Round(h * 0.7)
        local alpha, oldW = surface.GetAlphaMultiplier(), 0
        if place.old then
            surface.SetAlphaMultiplier(alpha * (1 - t))
            oldW = D.Text(D.FitText(D.Case(place.old), font, maxW), font, textX, y - rise * t, color)
        end
        surface.SetAlphaMultiplier(alpha * t)
        local newW = D.Text(D.FitText(D.Case(place.name), font, maxW), font, textX, y + rise * (1 - t), color)
        surface.SetAlphaMultiplier(alpha)
        return textX - x + math.max(oldW, newW) -- how wide it is, so it wipes in across just that
    end,
})

local moneyShown

Register("money", {
    label = "Money",
    group = "info",
    Available = function(ctx) return ctx.darkrp end,
    Height = function(ctx) return D.FontHeight(D.Font("LovelyHud_Title", Min(ctx))) end,
    Draw = function(ctx, x, y, w)
        local c = ctx.colors
        local titleFont, smallFont = D.Font("LovelyHud_Title", Min(ctx)), D.Font("LovelyHud_Small", Min(ctx))
        local money, salary, format = 1250, 45, SampleMoney

        if ctx.darkrp then
            money = ctx.ply:getDarkRPVar("money") or 0
            salary = ctx.ply:getDarkRPVar("salary") or 0
            format = DarkRP.formatMoney
        end

        -- counts up/down smoothly
        moneyShown = moneyShown and D.Approach(moneyShown, money, 8, ctx.dt) or money
        if math.abs(moneyShown - money) < 1 then moneyShown = money end

        local titleH, smallH = D.FontHeight(titleFont), D.FontHeight(smallFont)
        D.Text(format(math.Round(moneyShown)), titleFont, x, y, c.Money)

        -- salary on the right, on the same baseline as the money
        local salaryY = y + math.Round(titleH * D.BASELINE) - math.Round(smallH * D.BASELINE)
        D.Text("+" .. format(salary), smallFont, x + w, salaryY, c.TextDim, TEXT_ALIGN_RIGHT)
    end,
})

------------------------------------------------------------------------
-- Health & armor
------------------------------------------------------------------------

-- value eases towards the real value, ghost briefly shows the part you lost
local function NewBar()
    return { value = 0, ghost = 0, last = 0, hold = 0 }
end

local bars = { health = NewBar(), armor = NewBar(), hunger = NewBar() }

local function UpdateBar(bar, target, dt)
    local now = RealTime()

    if target < bar.last then
        bar.hold = now + 0.6 -- took damage: keep the ghost bar in place for a moment
    end
    bar.last = target

    bar.value = D.Approach(bar.value, target, 10, dt)

    if now >= bar.hold then
        bar.ghost = D.Approach(bar.ghost, bar.value, 5, dt)
    end
    bar.ghost = math.max(bar.ghost, bar.value)
end

-- "ba-dum ... ba-dum" heartbeat at low health, faster the lower it gets
local beatPhase = 0

local function HeartScale(hpFrac, dt)
    local low = LovelyHud.Config.LowHealth
    if low <= 0 or hpFrac > low then
        beatPhase = 0
        return 1
    end

    beatPhase = (beatPhase + dt * (70 + 60 * (1 - hpFrac / low)) / 60) % 1

    local beat = math.exp(-((beatPhase - 0.12) / 0.06) ^ 2) + 0.55 * math.exp(-((beatPhase - 0.32) / 0.06) ^ 2)
    return 1 + 0.25 * beat
end

-- Icon, bar and the number on the right
local function BarRow(ctx, x, y, w, mat, iconScale, iconAlpha, bar, value, maxValue, barColor, ghostColor)
    local c, m = ctx.colors, Min(ctx)
    local h, font = S(m and 16 or 22), D.Font("LovelyHud_Value", m)
    D.Icon(mat, x + h / 2, y + h / 2, h * iconScale, barColor, iconAlpha)

    local valueText = tostring(value)
    local valueW = math.max(D.TextWidth(valueText, font), D.TextWidth("000", font))

    local barX = x + h + S(m and 8 or 10)
    local barW = x + w - barX - valueW - S(m and 8 or 12)
    local barH = S(m and 6 or 10)
    local barY = y + math.floor((h - barH) / 2)

    D.Meter(barX, barY, barW, barH, bar.value / maxValue, bar.ghost / maxValue, barColor, ghostColor, c.Track)

    D.Text(valueText, font, x + w, y + h / 2, c.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function BarHeight(ctx) return S(Min(ctx) and 16 or 22) end

Register("health", {
    label = "Health",
    group = "bars",
    Available = Always,
    Height = BarHeight,
    Draw = function(ctx, x, y, w)
        local hp, maxHp = math.max(ctx.ply:Health(), 0), math.max(ctx.ply:GetMaxHealth(), 1)
        UpdateBar(bars.health, hp, ctx.dt)
        BarRow(ctx, x, y, w, D.Mat.Heart, HeartScale(hp / maxHp, ctx.dt), nil, bars.health, hp, maxHp, ctx.colors.Health, ctx.colors.HealthGhost)
    end,
})

Register("armor", {
    label = "Armor",
    group = "bars",
    Available = Always,
    Height = BarHeight,
    Draw = function(ctx, x, y, w)
        local armor, maxArmor = math.max(ctx.ply:Armor(), 0), math.max(ctx.ply:GetMaxArmor(), 1)
        UpdateBar(bars.armor, armor, ctx.dt)
        -- the shield fades out when you have no armor
        BarRow(ctx, x, y, w, D.Mat.Shield, 1, armor > 0 and 255 or 70, bars.armor, armor, maxArmor, ctx.colors.Armor, ctx.colors.ArmorGhost)
    end,
})

-- DarkRP's hunger (only when the server uses its hunger mod)
local hungerGhost = Color(0, 0, 0)

Register("hunger", {
    label = "Hunger",
    group = "bars",
    Available = function(ctx) return ctx.darkrp and ctx.ply:getDarkRPVar("Energy") ~= nil end,
    Height = BarHeight,
    Draw = function(ctx, x, y, w)
        local energy = 72
        if ctx.darkrp and ctx.ply:getDarkRPVar("Energy") ~= nil then
            energy = math.Clamp(math.ceil(ctx.ply:getDarkRPVar("Energy")), 0, 100)
        end
        UpdateBar(bars.hunger, energy, ctx.dt)

        local c = ctx.colors.Hunger
        hungerGhost.r, hungerGhost.g, hungerGhost.b, hungerGhost.a = c.r, c.g, c.b, 90
        BarRow(ctx, x, y, w, D.Mat.Food, 1, nil, bars.hunger, energy, 100, c, hungerGhost)
    end,
})

------------------------------------------------------------------------
-- Ammo
------------------------------------------------------------------------

local function Count(n)
    return isnumber(n) and n >= 0 and n or nil
end

-- Returns clip, reserve, alt (each a number or nil)
local function GetAmmo(ply, wep)
    if wep.DrawAmmo == false then return end

    -- Weapon addons can provide their own ammo display
    if wep.CustomAmmoDisplay then
        local custom = wep:CustomAmmoDisplay()
        if istable(custom) then
            if not custom.Draw then return end
            return Count(custom.PrimaryClip), Count(custom.PrimaryAmmo), Count(custom.SecondaryAmmo)
        end
    end

    local primary, secondary = wep:GetPrimaryAmmoType(), wep:GetSecondaryAmmoType()

    return Count(wep:Clip1()),
        primary > 0 and ply:GetAmmoCount(primary) or nil,
        secondary > 0 and ply:GetAmmoCount(secondary) or nil
end

local ammoInfo = {}

-- What the ammo row shows, or nil when the current weapon has no ammo
function LovelyHud.AmmoInfo(ply)
    if ply:InVehicle() and not ply:GetAllowWeaponsInVehicle() then return end

    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return end

    local clip, reserve, alt = GetAmmo(ply, wep)
    local big = clip or reserve -- weapons without a clip (grenade, RPG) only show their reserve
    if not big then return end

    local maxClip = wep:GetMaxClip1()
    ammoInfo.name = language.GetPhrase((string.gsub(wep:GetPrintName(), "^#", ""))) -- "#HL2_Pistol" -> "9MM PISTOL"
    ammoInfo.big = big
    ammoInfo.small = clip and reserve
    ammoInfo.alt = alt
    ammoInfo.low = big == 0 or (clip and maxClip > 0 and clip <= maxClip * LovelyHud.Config.LowAmmo) or false
    return ammoInfo
end

local sampleAmmo = { name = "SMG", big = 45, small = 225, alt = 3, low = false }
local badgeColor = Color(0, 0, 0, 40)

Register("ammo", {
    label = "Ammo",
    group = "weapon",
    Available = function(ctx) return ctx.ammo ~= nil end,
    Height = function(ctx)
        local m = Min(ctx)
        local bigH = D.FontHeight(D.Font("LovelyHud_Ammo", m))
        return D.FontHeight(D.Font("LovelyHud_Small", m)) + S(m and 2 or 4) + math.Round(bigH * D.BASELINE) - math.Round(bigH * D.CAP_TOP)
    end,
    Draw = function(ctx, x, y, w)
        local a, c, m = ctx.ammo or sampleAmmo, ctx.colors, Min(ctx)
        local smallFont, bigFont, reserveFont = D.Font("LovelyHud_Small", m), D.Font("LovelyHud_Ammo", m), D.Font("LovelyHud_Reserve", m)
        local smallH, bigH, reserveH = D.FontHeight(smallFont), D.FontHeight(bigFont), D.FontHeight(reserveFont)

        -- secondary ammo (e.g. SMG grenades) as a small badge next to the weapon name
        local badgeW = 0
        if a.alt then
            local altText = tostring(a.alt)
            badgeW = D.TextWidth(altText, smallFont) + S(m and 10 or 14)
            badgeColor.r, badgeColor.g, badgeColor.b = c.Accent.r, c.Accent.g, c.Accent.b
            D.Badge(x + w - badgeW, y, badgeW, smallH, badgeColor)
            D.Text(altText, smallFont, x + w - badgeW / 2, y + smallH / 2, c.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local nameW = w - (badgeW > 0 and badgeW + S(m and 8 or 10) or 0)
        D.Text(D.FitText(D.Case(a.name), smallFont, nameW), smallFont, x, y, c.TextDim)

        -- clip big, reserve small next to it, both on the same baseline
        local bigY = y + smallH + S(m and 2 or 4) - math.Round(bigH * D.CAP_TOP)
        local bigText = tostring(a.big)
        D.Text(bigText, bigFont, x, bigY, a.low and c.LowAmmo or c.Text)

        if a.small then
            local baseline = bigY + math.Round(bigH * D.BASELINE)
            local smallX = x + D.TextWidth(bigText, bigFont) + S(m and 6 or 8)
            D.Text("/ " .. a.small, reserveFont, smallX, baseline - math.Round(reserveH * D.BASELINE), c.TextDim)
        end
    end,
})

------------------------------------------------------------------------
-- Time, frame rate, ping
------------------------------------------------------------------------

local function StatHeight(ctx)
    local m = Min(ctx)
    return math.max(D.FontHeight(D.Font("LovelyHud_Value", m)), S(m and 14 or 18))
end

-- Icon and label on the left, the value on the right
local function StatRow(ctx, x, y, w, mat, label, value, valueColor)
    local c, m = ctx.colors, Min(ctx)
    local h, icon = StatHeight(ctx), S(m and 14 or 18)
    D.Icon(mat, x + icon / 2, y + h / 2, icon, c.TextDim)
    D.Text(D.Case(L(label)), D.Font("LovelyHud_Small", m), x + icon + S(m and 8 or 10), y + h / 2, c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    D.Text(value, D.Font("LovelyHud_Value", m), x + w, y + h / 2, valueColor or c.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

-- Normal while it's fine, yellow when it gets worse, red when it's bad
local function Rating(ctx, good, bad)
    return good and ctx.colors.Text or bad and ctx.colors.LowAmmo or ctx.colors.License
end

Register("time", {
    label = "Time",
    group = "stats",
    Available = Always,
    Height = StatHeight,
    Draw = function(ctx, x, y, w)
        StatRow(ctx, x, y, w, D.Mat.Clock, "Time", os.date("%H:%M"))
    end,
})

-- frames counted over half a second, so the number stays readable
local frames = { count = 0, since = 0, shown = 0 }

Register("fps", {
    label = "FPS",
    group = "stats",
    Available = Always,
    Height = StatHeight,
    Draw = function(ctx, x, y, w)
        local now = SysTime()
        frames.count = frames.count + 1
        if now - frames.since > 2 then -- the HUD was hidden: start over
            frames.count, frames.since = 0, now
        elseif now - frames.since >= 0.5 then
            frames.shown = math.Round(frames.count / (now - frames.since))
            frames.count, frames.since = 0, now
        end
        StatRow(ctx, x, y, w, D.Mat.Gauge, "FPS", tostring(frames.shown), Rating(ctx, frames.shown >= 60, frames.shown < 30))
    end,
})

Register("ping", {
    label = "Ping",
    group = "stats",
    Available = Always,
    Height = StatHeight,
    Draw = function(ctx, x, y, w)
        local ping = ctx.ply:Ping()
        StatRow(ctx, x, y, w, D.Mat.Signal, "Ping", ping .. " ms", Rating(ctx, ping < 80, ping >= 150))
    end,
})

