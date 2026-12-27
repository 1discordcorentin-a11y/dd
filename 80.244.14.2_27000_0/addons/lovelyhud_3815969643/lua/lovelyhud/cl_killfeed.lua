-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_killfeed.lua
--[[
    lovelyHud – Kill feed

    Who killed whom and with what, at the top right in the look of the HUD, instead of GMod's
    death notices. Kills you're part of stand out. Entries slide in and fade out after
    hud_deathnotice_time seconds (6 by default). DarkRP's "showdeaths" setting still applies.
]]

local D = LovelyHud.Draw
local S = D.S

local cvEnabled = GetConVar("lovelyhud_enabled")
local cvDrawHud = GetConVar("cl_drawhud")

local MAX_SHOWN = 6
local ENEMY, FRIEND = Color(255, 80, 70), Color(90, 220, 110) -- NPCs: hostile, friendly

local entries = {} -- oldest first

local function Active()
    return LovelyHud.Config.Killfeed ~= false and LovelyHud.IsSupported() and cvEnabled:GetBool()
end

-- DarkRP can turn the kill feed off for everyone (showdeaths in its config)
local function Allowed()
    local config = DarkRP and GAMEMODE and GAMEMODE.Config
    return not config or config.showdeaths ~= false
end

-- "#npc_zombie" is a name from GMod's language files
local function Name(name)
    if not isstring(name) or name == "" then return nil end
    if string.sub(name, 1, 1) == "#" then return language.GetPhrase(string.sub(name, 2)) end
    return name
end

local function TeamColor(id)
    if id == -1 then return ENEMY end
    if id == -2 then return FRIEND end
    return team.GetColor(id or 0)
end

local tint = Color(0, 0, 0)
local function Tint(color, alpha)
    tint.r, tint.g, tint.b, tint.a = color.r, color.g, color.b, alpha
    return tint
end

------------------------------------------------------------------------
-- Collecting kills
------------------------------------------------------------------------

-- Nothing is returned, so the gamemode and other addons still get every kill
hook.Add("AddDeathNotice", "LovelyHud_Killfeed", function(attacker, attackerTeam, inflictor, victim, victimTeam)
    if not Active() then return end
    if inflictor == "suicide" then attacker = nil end

    local entry = {
        attacker = Name(attacker), attackerColor = TeamColor(attackerTeam),
        victim = Name(victim) or "?", victimColor = TeamColor(victimTeam),
        icon = LovelyHud.KillIcon(inflictor),
        time = RealTime(), anim = 0,
    }
    if entry.attacker == entry.victim then entry.attacker = nil end -- killed themselves

    local me = IsValid(LocalPlayer()) and LocalPlayer():Name() or nil
    entry.mine = me ~= nil and (attacker == me or victim == me)

    entries[#entries + 1] = entry
    while #entries > MAX_SHOWN * 2 do table.remove(entries, 1) end
end)

-- GMod's own feed stays hidden while this one runs
hook.Add("DrawDeathNotice", "LovelyHud_Killfeed", function()
    if Active() then return true end
end)

------------------------------------------------------------------------
-- Drawing
------------------------------------------------------------------------

-- Where the feed starts: at the top right, below HUD boxes up there
local function StartY(columnLeft)
    local y = S(24)
    for _, box in ipairs(LovelyHud.Boxes or {}) do
        if box.x + box.w > columnLeft and box.y < ScrH() / 3 then y = math.max(y, box.y + box.h + S(12)) end
    end
    return y
end

hook.Add("HUDPaint", "LovelyHud_Killfeed", function()
    if #entries == 0 then return end
    if not Active() or not Allowed() then
        entries = {}
        return
    end

    local now, dt = RealTime(), RealFrameTime()
    local cvTime = GetConVar("hud_deathnotice_time")
    local life = cvTime and cvTime:GetFloat() or 6

    -- in when they come, out when they're old (or too many are shown)
    local shown = 0
    for i = #entries, 1, -1 do
        local e = entries[i]
        local leaving = now - e.time > life or shown >= MAX_SHOWN
        if not leaving then shown = shown + 1 end
        e.anim = D.Approach(e.anim, leaving and 0 or 1, leaving and 8 or 12, dt)
        if leaving and e.anim < 0.02 then table.remove(entries, i) end
    end
    if #entries == 0 or not cvDrawHud:GetBool() or hook.Run("HUDShouldDraw", "LovelyHud_Killfeed") == false then return end

    local settings = LovelyHud.GetSettings()
    local theme = LovelyHud.GetTheme(settings)
    local c, minimal = theme.Colors, settings.minimal == true
    local font = D.Font("LovelyHud_Value", minimal)
    local fontH = D.FontHeight(font)
    local iconW = S(minimal and 32 or 40)
    local padX, gap = S(minimal and 10 or 12), S(minimal and 8 or 10)
    local h = math.max(fontH, iconW / 2) + S(minimal and 10 or 14)
    local radius = S(math.min(theme.Radius, 10))
    local right = ScrW() - S(24)
    local y = StartY(right - S(420))
    local fade = LovelyHud.Fade() * LovelyHud.VehicleFade("killfeed")

    for _, e in ipairs(entries) do
        local attackerW = e.attacker and D.TextWidth(e.attacker, font) + gap or 0
        local victimW = D.TextWidth(e.victim, font)
        local w = padX + attackerW + iconW + gap + victimW + padX

        -- glides up when older ones leave, slides in from the right
        e.y = e.y and D.Approach(e.y, y, 14, dt) or y
        local x = right - w + math.Round((1 - e.anim) * S(40))
        local ey = math.Round(e.y)

        surface.SetAlphaMultiplier(e.anim * fade)
        D.Panel(x, ey, w, h, radius, c.Background, e.mine and c.Accent or nil, true)
        if e.mine then D.Panel(x, ey, w, h, radius, Tint(c.Accent, 34), nil, true) end

        local cx, cy = x + padX, ey + h / 2
        if e.attacker then
            D.Text(e.attacker, font, cx, cy, e.attackerColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            cx = cx + attackerW
        end
        if not e.icon:IsError() then
            surface.SetMaterial(e.icon)
            surface.SetDrawColor(c.Text.r, c.Text.g, c.Text.b, 255)
            surface.DrawTexturedRectRotated(cx + iconW / 2, cy, iconW, iconW / 2, 0)
        end
        D.Text(e.victim, font, cx + iconW + gap, cy, e.victimColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        y = y + (h + S(6)) * math.min(e.anim * 1.5, 1)
    end
    surface.SetAlphaMultiplier(1)

    -- pop-ups at the top go below the feed (cl_notify.lua)
    LovelyHud.KillfeedArea = { left = right - S(420), bottom = y, frame = FrameNumber() }
end)

