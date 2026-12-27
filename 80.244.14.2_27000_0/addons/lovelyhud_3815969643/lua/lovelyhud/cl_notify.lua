-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_notify.lua
--[[
    lovelyHud – Notifications

    Takes over the pop-ups of GMod, DarkRP and FAdmin (notification.AddLegacy, notification.AddProgress
    and FAdmin's messages) and shows them in the look of the HUD: small, tidy and only for a few
    seconds. In the editor they can go to the top of the screen or be turned off completely.
    Other addons can use LovelyHud.Notify(text, kind, seconds) too.
]]

local D = LovelyHud.Draw
local S = D.S

local cvEnabled = GetConVar("lovelyhud_enabled")

local MIN_TIME, MAX_TIME = 2, 4 -- seconds on screen, whatever the message asks for
local MAX_SHOWN = 5             -- older ones make room for new ones
local MAX_TEXT = 360            -- text width before it wraps (pixels at 1080p)
local DANGER = Color(255, 69, 58)

local notices = {} -- on screen, oldest first

-- GMod's NOTIFY_* types, and FAdmin's (ERROR, NOTIFY, QUESTION, GOOD, BAD)
local KINDS = { [0] = "info", [1] = "error", [2] = "undo", [3] = "hint", [4] = "undo" }
local FADMIN_KINDS = { "error", "info", "hint", "good", "error" }

local function Settings()
    return LovelyHud.GetSettings()
end

-- lovelyHud shows the pop-ups while it's on in this gamemode (and in the editor's preview)
local function TakesOver()
    return LovelyHud.IsSupported() and (cvEnabled:GetBool() or LovelyHud.Editing ~= nil)
end

-- "#Undone_Prop" and friends are language tokens
local function Translate(text)
    text = tostring(text or "")
    if string.sub(text, 1, 1) == "#" then text = language.GetPhrase(string.sub(text, 2)) end
    return string.Trim(text)
end

------------------------------------------------------------------------
-- Adding and removing
------------------------------------------------------------------------

local function Add(text, kind, seconds)
    text = Translate(text)
    if text == "" or Settings().notifications == false then return end -- turned off: nothing at all

    local now = RealTime()
    local life = math.Clamp(tonumber(seconds) or 3, MIN_TIME, MAX_TIME)

    -- the same message again: count it instead of stacking copies
    for _, n in ipairs(notices) do
        if n.text == text and not n.progress and now < n.dieAt then
            n.count = n.count + 1
            n.dieAt = now + life
            n.bump = 1
            return
        end
    end

    table.insert(notices, { text = text, kind = kind or "info", count = 1, dieAt = now + life, anim = 0, bump = 0 })

    -- only a few at once: the oldest leave early
    local shown = 0
    for i = #notices, 1, -1 do
        if now < notices[i].dieAt then
            shown = shown + 1
            if shown > MAX_SHOWN then notices[i].dieAt = now end
        end
    end
end

local function FindProgress(id)
    for _, n in ipairs(notices) do
        if n.progress and n.id == id then return n end
    end
end

-- Stays until it's killed. frac: 0-1, or nil when nobody knows how long it takes
local function AddProgress(id, text, frac)
    if Settings().notifications == false then return end

    local n = FindProgress(id)
    if not n then
        n = { id = id, progress = true, kind = "info", count = 1, anim = 0, bump = 0 }
        table.insert(notices, n)
    end
    n.text, n.frac, n.dieAt, n.lines = Translate(text), tonumber(frac), math.huge, nil
end

local function KillProgress(id)
    local n = FindProgress(id)
    if n then n.dieAt = math.min(n.dieAt, RealTime()) end
end

-- For other addons too. kind: "info", "error", "hint", "undo" or "good"
function LovelyHud.Notify(text, kind, seconds)
    Add(text, kind, seconds)
end

------------------------------------------------------------------------
-- Taking over from GMod, DarkRP and FAdmin
------------------------------------------------------------------------

local original = {}

-- DarkRP and Sandbox show their messages through GMod's notification library
local function TakeOverGMod()
    if not notification or original.AddLegacy then return end
    original.AddLegacy, original.AddProgress, original.Kill = notification.AddLegacy, notification.AddProgress, notification.Kill

    function notification.AddLegacy(text, kind, length)
        if not TakesOver() then return original.AddLegacy(text, kind, length) end
        Add(text, KINDS[kind] or "info", length)
    end

    function notification.AddProgress(id, text, frac)
        if not TakesOver() then return original.AddProgress(id, text, frac) end
        AddProgress(id, text, frac)
    end

    function notification.Kill(id)
        if original.Kill then original.Kill(id) end -- in case GMod still shows it from before
        KillProgress(id)
    end
end

-- FAdmin draws its own ("No access!", "Player not found", …). It loads with DarkRP, after this file.
local function TakeOverFAdmin()
    if not FAdmin or not FAdmin.Messages or not FAdmin.Messages.AddMessage or original.FAdmin then return end
    original.FAdmin = FAdmin.Messages.AddMessage

    FAdmin.Messages.AddMessage = function(kind, text)
        if not TakesOver() then return original.FAdmin(kind, text) end
        Add(text, FADMIN_KINDS[kind] or "info", 4)
    end
end

TakeOverGMod()
hook.Add("Initialize", "LovelyHud_Notify", TakeOverGMod)
hook.Add("InitPostEntity", "LovelyHud_Notify", function()
    TakeOverGMod()
    TakeOverFAdmin()
end)
if GAMEMODE then TakeOverFAdmin() end -- this file was reloaded while playing

------------------------------------------------------------------------
-- Drawing
------------------------------------------------------------------------

local tint = Color(0, 0, 0)
local function Tint(color, alpha)
    tint.r, tint.g, tint.b, tint.a = color.r, color.g, color.b, alpha
    return tint
end

local function KindColor(kind, c)
    if kind == "error" then return DANGER end
    if kind == "hint" then return c.Armor end
    if kind == "undo" then return c.TextDim end
    if kind == "good" then return c.Money end
    return c.Accent
end

local KIND_ICONS = { info = "info", error = "error", undo = "undo", hint = "hint", good = "good" }

-- Lines that fit into maxW, at most three (the last one gets shortened with "…")
local function Wrap(text, font, maxW)
    local lines, line = {}, ""
    for word in string.gmatch(text, "%S+") do
        local try = line == "" and word or line .. " " .. word
        if line ~= "" and D.TextWidth(try, font) > maxW then
            lines[#lines + 1] = line
            line = word
        else
            line = try
        end
    end
    if line ~= "" then lines[#lines + 1] = line end

    if #lines > 3 then
        lines[3] = table.concat(lines, " ", 3)
        for i = #lines, 4, -1 do lines[i] = nil end
    end
    for i, l in ipairs(lines) do lines[i] = D.FitText(l, font, maxW) end
    return lines
end

-- Where the stack starts: at the right edge, but next to HUD boxes there instead of on top of them
local function StartY(top, columnLeft)
    local margin = S(24)
    local y = top and margin or ScrH() - margin
    for _, box in ipairs(LovelyHud.Boxes or {}) do
        if box.x + box.w > columnLeft then
            if top and box.y < ScrH() / 2 then
                y = math.max(y, box.y + box.h + S(12))
            elseif not top and box.y + box.h > ScrH() / 2 then
                y = math.min(y, box.y - S(12))
            end
        end
    end

    -- at the top they go below the kill feed (cl_killfeed.lua)
    local feed = LovelyHud.KillfeedArea
    if top and feed and feed.frame == FrameNumber() and feed.left < ScrW() and feed.bottom > y - S(12) then
        y = math.max(y, feed.bottom + S(12))
    end
    return y
end

-- Drawn after the menus, like GMod's own pop-ups: they stay visible over the spawn menu
-- (e.g. "You've hit the props limit!") and don't fade with the HUD.
hook.Add("PostRenderVGUI", "LovelyHud_Notify", function()
    if #notices == 0 then return end
    if not TakesOver() then
        notices = {}
        return
    end

    local settings = Settings()
    local now, dt = RealTime(), RealFrameTime()
    local off = settings.notifications == false

    -- fade in, fade out when the time is up (or when they were just turned off)
    for i = #notices, 1, -1 do
        local n = notices[i]
        local leaving = off or now >= n.dieAt
        n.anim = D.Approach(n.anim, leaving and 0 or 1, leaving and 10 or 12, dt)
        n.bump = D.Approach(n.bump, 0, 6, dt)
        if leaving and n.anim < 0.02 then table.remove(notices, i) end
    end
    if #notices == 0 or hook.Run("HUDShouldDraw", "LovelyHud_Notify") == false then return end

    local theme = LovelyHud.GetTheme(settings)
    local c = theme.Colors
    local minimal = settings.minimal == true
    local font, badgeFont = D.Font("LovelyHud_Small", minimal), "LovelyHud_Caption"
    local padX, padY = S(minimal and 11 or 14), S(minimal and 7 or 10)
    local icon, iconGap, lineH = S(minimal and 14 or 16), S(minimal and 8 or 10), D.FontHeight(font)
    local radius = S(math.min(theme.Radius, minimal and 10 or 12))
    local maxText, gap = S(MAX_TEXT), S(minimal and 6 or 8)
    local right = ScrW() - S(24)
    local top = settings.notifyPosition == "top"
    local vehicleFade = LovelyHud.VehicleFade("notify")
    local y = StartY(top, right - maxText - padX * 2 - S(60))

    -- the newest sits next to where the stack starts, older ones move further away
    for i = #notices, 1, -1 do
        local n = notices[i]

        -- wrapped once, again when the font size changes
        if n.lines == nil or n.font ~= font or n.scale ~= D.GetScale() then
            n.lines, n.font, n.scale = Wrap(n.text, font, maxText), font, D.GetScale()
            n.textW = 0
            for _, l in ipairs(n.lines) do n.textW = math.max(n.textW, D.TextWidth(l, font)) end
        end

        local badge = n.count > 1 and "×" .. n.count
        local badgeW = badge and D.TextWidth(badge, badgeFont) + S(12) or 0
        local w = padX + icon + iconGap + n.textW + (badge and S(10) + badgeW or 0) + padX
        local h = padY * 2 + #n.lines * lineH + (n.progress and S(10) or 0)
        if n.progress then w = math.max(w, S(240)) end -- room for the bar

        -- glides to its place when others come and go, slides in from the right
        local targetY = top and y or y - h
        n.y = n.y and D.Approach(n.y, targetY, 14, dt) or targetY
        local x = right - w + math.Round((1 - n.anim) * S(40))
        local ny = math.Round(n.y)

        if n.anim > 0.01 then
            surface.SetAlphaMultiplier(n.anim * vehicleFade)
            local color = KindColor(n.kind, c)

            D.Panel(x, ny, w, h, radius, c.Background, color)
            if n.bump > 0.01 then D.Panel(x, ny, w, h, radius, Tint(color, 45 * n.bump), nil, true) end
            D.Icon(D.Icons[KIND_ICONS[n.kind] or "info"], x + padX + icon / 2, ny + padY + lineH / 2, icon, color)

            local textX = x + padX + icon + iconGap
            for li, line in ipairs(n.lines) do
                D.Text(line, font, textX, ny + padY + (li - 1) * lineH, c.Text)
            end

            if badge then -- "×3": the same message came three times
                local bh = D.FontHeight(badgeFont) + S(6)
                local bx, by = x + w - padX - badgeW, ny + padY + math.floor((lineH - bh) / 2)
                D.Badge(bx, by, badgeW, bh, Tint(color, 40))
                D.Text(badge, badgeFont, bx + badgeW / 2, by + bh / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            if n.progress then
                local bx, by, bw, bh = x + padX, ny + h - padY - S(4), w - padX * 2, S(4)
                if n.frac then
                    D.Meter(bx, by, bw, bh, n.frac, n.frac, color, color, c.Track)
                else -- no idea how long: a piece runs back and forth
                    local piece = math.Round(bw * 0.3)
                    D.Badge(bx, by, bw, bh, c.Track)
                    D.Badge(bx + math.Round((bw - piece) * (math.sin(now * 3) + 1) / 2), by, piece, bh, color)
                end
            end
        end

        -- the next one goes past this one (gradually while this one comes or goes)
        local slot = (h + gap) * math.min(n.anim * 1.5, 1)
        y = top and y + slot or y - slot
    end

    surface.SetAlphaMultiplier(1)
end)

