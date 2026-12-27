-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_banners.lua
--[[
    lovelyHud – DarkRP banners

    Wanted, arrested (with the time left) and lockdown as banners at the top of the screen, and
    your job's agenda as a card at the top left, all in the look of the HUD. They replace DarkRP's
    own texts for these.
]]

local D = LovelyHud.Draw
local S = D.S
local L = LovelyHud.L

local cvEnabled = GetConVar("lovelyhud_enabled")

local WANTED, ARRESTED, LOCKDOWN = Color(255, 69, 58), Color(90, 160, 255), Color(255, 176, 40)
local ORDER = { "wanted", "arrested", "lockdown" }

local function Active()
    return LovelyHud.Config.Banners ~= false and DarkRP ~= nil and LovelyHud.IsSupported() and cvEnabled:GetBool()
end

local HIDE = { DarkRP_Agenda = true, DarkRP_LockdownHUD = true, DarkRP_ArrestedHUD = true }
hook.Add("HUDShouldDraw", "LovelyHud_Banners", function(name)
    if HIDE[name] and Active() then return false end
end)

local tint = Color(0, 0, 0)
local function Tint(color, alpha)
    tint.r, tint.g, tint.b, tint.a = color.r, color.g, color.b, alpha
    return tint
end

-- "1:45"
local function Clock(seconds)
    seconds = math.ceil(seconds)
    return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

------------------------------------------------------------------------
-- How long you're arrested for
------------------------------------------------------------------------

-- DarkRP sends it once, as a user message when you get arrested: it's read on the way through
-- (kept in LovelyHud so a Lua refresh doesn't lose it)
local arrest = LovelyHud.ArrestTime or {}
LovelyHud.ArrestTime = arrest

local function CatchArrest()
    local message = usermessage.GetTable()["GotArrested"]
    if not message or message.LovelyHud then return end

    local original = message.Function
    message.Function = function(msg, ...)
        arrest.start, arrest.length = CurTime(), msg:ReadFloat()
        msg:Reset()
        return original(msg, ...)
    end
    message.LovelyHud = true
end
CatchArrest()
hook.Add("InitPostEntity", "LovelyHud_Banners", CatchArrest)

------------------------------------------------------------------------
-- Banners
------------------------------------------------------------------------

-- What each banner says right now (missing: not shown)
local function Current(ply)
    local list = {}

    if ply:getDarkRPVar("wanted") then
        local reason = ply:getDarkRPVar("wantedReason")
        list.wanted = {
            icon = D.Mat.Star, color = WANTED, title = L"Wanted", pulse = true,
            text = isstring(reason) and reason ~= "" and L("Reason: {1}", reason) or nil,
        }
    end

    if ply:getDarkRPVar("Arrested") then
        local banner = { icon = D.Mat.Cuffs, color = ARRESTED, title = L"Arrested" }
        if arrest.start and (arrest.length or 0) > 0 then
            local passed = CurTime() - arrest.start
            if passed <= arrest.length then
                banner.right = Clock((arrest.length - passed) / game.GetTimeScale())
                banner.frac = 1 - passed / arrest.length
            end
        end
        list.arrested = banner
    end

    if GetGlobalBool("DarkRP_LockDown") then
        list.lockdown = {
            icon = D.Mat.Lock, color = LOCKDOWN, title = L"Lockdown",
            text = DarkRP.getPhrase and DarkRP.getPhrase("lockdown_started") or nil,
        }
    end

    return list
end

-- Returns the room it takes
local function DrawBanner(b, y, anim, c, radius, minimal, now)
    local padX, padY = S(minimal and 12 or 16), S(minimal and 8 or 11)
    local icon = S(minimal and 22 or 28)
    local titleFont, textFont = D.Font("LovelyHud_Title", minimal), D.Font("LovelyHud_Small", minimal)
    local titleH, textH = D.FontHeight(titleFont), D.FontHeight(textFont)

    local title = D.Case(b.title)
    local text = b.text and D.FitText(b.text, textFont, S(440))
    local rightW = b.right and D.TextWidth(b.right, titleFont) + S(24) or 0
    local contentW = math.max(D.TextWidth(title, titleFont) + rightW, text and D.TextWidth(text, textFont) or 0)

    local w = math.max(padX + icon + S(12) + contentW + padX, S(minimal and 220 or 260))
    local h = padY * 2 + titleH + (text and textH + S(2) or 0) + (b.frac and S(10) or 0)
    local x = math.Round((ScrW() - w) / 2)
    y = math.Round(y - (1 - anim) * S(16)) -- slides down into place

    D.Panel(x, y, w, h, radius, c.Background, b.color)
    if b.pulse then D.Panel(x, y, w, h, radius, Tint(b.color, 22 + 22 * math.sin(now * 5)), nil, true) end

    local scale = b.pulse and 1 + 0.08 * math.max(math.sin(now * 5), 0) or 1
    D.Icon(b.icon, x + padX + icon / 2, y + h / 2, icon * scale, b.color)

    local tx = x + padX + icon + S(12)
    D.Text(title, titleFont, tx, y + padY, b.color)
    if b.right then D.Text(b.right, titleFont, x + w - padX, y + padY, c.Text, TEXT_ALIGN_RIGHT) end
    if text then D.Text(text, textFont, tx, y + padY + titleH + S(2), c.Text) end
    if b.frac then
        D.Meter(tx, y + h - padY - S(4), x + w - padX - tx, S(4), b.frac, b.frac, b.color, b.color, c.Track)
    end

    return h + S(8)
end

------------------------------------------------------------------------
-- Agenda
------------------------------------------------------------------------

-- Where the card starts: at the top left, below HUD boxes up there
local function AgendaY(columnRight)
    local y = S(24)
    for _, box in ipairs(LovelyHud.Boxes or {}) do
        if box.x < columnRight and box.y < ScrH() / 3 then y = math.max(y, box.y + box.h + S(12)) end
    end
    return y
end

local agenda = { anim = 0 }

local function DrawAgenda(ply, c, radius, minimal, dt)
    local data = ply.getAgendaTable and ply:getAgendaTable()
    if data then
        -- DarkRP agendas use "//" or "\n" for new lines
        local text = ply:getDarkRPVar("agenda") or ""
        agenda.title = data.Title or L"Agenda"
        agenda.text = string.Trim((string.gsub(string.gsub(text, "//", "\n"), "\\n", "\n")))
    end
    agenda.anim = D.Approach(agenda.anim, data and 1 or 0, 10, dt)
    if agenda.anim < 0.01 or not agenda.title then return end

    local maxW = S(minimal and 300 or 360)
    local padX, padY, icon = S(minimal and 12 or 16), S(minimal and 10 or 13), S(minimal and 18 or 22)
    local titleFont, textFont = D.Font("LovelyHud_Value", minimal), D.Font("LovelyHud_Small", minimal)
    local titleH, textH = D.FontHeight(titleFont), D.FontHeight(textFont)

    -- wrapped once, again when it or the size changes
    local key = agenda.text .. "/" .. textFont .. "/" .. D.GetScale()
    if agenda.key ~= key then
        agenda.key = key
        agenda.lines = agenda.text ~= "" and D.Wrap(agenda.text, textFont, maxW - padX * 2, 8) or {}
        agenda.linesW = 0
        for _, line in ipairs(agenda.lines) do agenda.linesW = math.max(agenda.linesW, D.TextWidth(line, textFont)) end
    end

    local title = D.Case(agenda.title)
    local titleW = math.min(icon + S(10) + D.TextWidth(title, titleFont), maxW - padX * 2)
    local w = math.Clamp(math.max(titleW, agenda.linesW) + padX * 2, S(minimal and 200 or 240), maxW)
    local h = padY * 2 + titleH + (#agenda.lines > 0 and S(6) + #agenda.lines * textH or 0)
    local x, y = S(24), AgendaY(S(24) + maxW) - math.Round((1 - agenda.anim) * S(12))

    surface.SetAlphaMultiplier(agenda.anim * LovelyHud.Fade() * LovelyHud.VehicleFade("banners"))
    D.Panel(x, y, w, h, radius, c.Background, c.Accent)
    D.Icon(D.Mat.Agenda, x + padX + icon / 2, y + padY + titleH / 2, icon, c.Accent)
    D.Text(D.FitText(title, titleFont, w - padX * 2 - icon - S(10)), titleFont, x + padX + icon + S(10), y + padY, c.Text)
    for i, line in ipairs(agenda.lines) do
        D.Text(line, textFont, x + padX, y + padY + titleH + S(6) + (i - 1) * textH, c.TextDim)
    end
    surface.SetAlphaMultiplier(1)
end

------------------------------------------------------------------------
-- Drawing
------------------------------------------------------------------------

local states = {}
local top

-- Where the banners end at the top of the screen, for other addons' own things up there to go
-- below them (Need for Speed's way home of a car broken into); nil while none shows
LovelyHud.BannersBottom = nil

hook.Add("HUDPaint", "LovelyHud_Banners", function()
    LovelyHud.BannersBottom = nil
    if not Active() then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply.getDarkRPVar then return end
    if hook.Run("HUDShouldDraw", "LovelyHud_Banners") == false then return end

    local now, dt = RealTime(), RealFrameTime()
    local settings = LovelyHud.GetSettings()
    local theme = LovelyHud.GetTheme(settings)
    local c, minimal = theme.Colors, settings.minimal == true
    local radius = S(math.min(theme.Radius, minimal and 10 or 12))

    DrawAgenda(ply, c, radius, minimal, dt)

    -- below the weapon selection while it's open
    local target = math.max(S(24), (LovelyHud.WeaponSelectBottom or 0) + S(12))
    top = top and D.Approach(top, target, 12, dt) or target

    local current = Current(ply)
    local y, fade = top, LovelyHud.Fade() * LovelyHud.VehicleFade("banners")
    for _, id in ipairs(ORDER) do
        local state = states[id] or { anim = 0 }
        states[id] = state

        local banner = current[id]
        if banner then state.banner = banner end
        state.anim = D.Approach(state.anim, banner and 1 or 0, banner and 10 or 12, dt)

        if state.anim > 0.01 and state.banner then
            surface.SetAlphaMultiplier(state.anim * fade)
            local room = DrawBanner(state.banner, y, state.anim, c, radius, minimal, now)
            y = y + room * math.min(state.anim * 1.5, 1)
        end
    end
    surface.SetAlphaMultiplier(1)

    if y > top and fade > 0.01 then LovelyHud.BannersBottom = y end
end)

