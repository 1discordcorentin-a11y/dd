-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_hud.lua
--[[
    lovelyHud – Draws the boxes and their rows from the active layout
]]

local D = LovelyHud.Draw
local S = D.S

local cvEnabled = CreateClientConVar("lovelyhud_enabled", "1", true, false, "Enable (1) or disable (0) lovelyHud", 0, 1)

------------------------------------------------------------------------
-- Hide the default HUD
------------------------------------------------------------------------

local hideDefault = {
    CHudHealth = true,
    CHudBattery = true,
    CHudAmmo = true,
    CHudSecondaryAmmo = true,
    DarkRP_LocalPlayerHUD = true, -- DarkRP's bottom-left box
}

-- Whether lovelyHud draws its HUD boxes right now. Off ("lovelyhud_enabled 0", or the Server tab's
-- "HUD display" switch), GMod's HUD comes back or another HUD addon takes over: other addons can ask
-- this to know when to step in.
function LovelyHud.HudActive()
    return cvEnabled:GetBool() and LovelyHud.IsSupported() and LovelyHud.Config.Hud ~= false
end

hook.Add("HUDShouldDraw", "LovelyHud_HideDefault", function(name)
    local hunger = name == "DarkRP_Hungermod"
    if not hideDefault[name] and not hunger then return end -- (asked for every element, many times a frame)
    if not LovelyHud.HudActive() then return end
    -- DarkRP's hunger bar only goes once the HUD has its own hunger row
    if not hunger or LovelyHud.LayoutHas("hunger") then return false end
end)

------------------------------------------------------------------------
-- Layout
------------------------------------------------------------------------

-- space between rows of the same kind, and around the line between different kinds
local GAPS = { info = 3, bars = 10, weapon = 6, stats = 5 }
local GAPS_MINIMAL = { info = 2, bars = 6, weapon = 4, stats = 3 }
local DIVIDER, DIVIDER_MINIMAL = 8, 5
local MINIMAL_WIDTH = 0.78 -- boxes are narrower in the minimal style

local function Divider(minimal)
    return S(minimal and DIVIDER_MINIMAL or DIVIDER)
end

-- Space above a row, and whether a divider line goes there
local function Gap(prev, mod, minimal)
    if prev.group == mod.group then return S((minimal and GAPS_MINIMAL or GAPS)[mod.group] or 6), false end
    return Divider(minimal) * 2 + 1, true
end

-- Box width on screen, and the other way round (for resizing in the editor)
function LovelyHud.BoxWidth(panel, minimal)
    return S(panel.w * (minimal and MINIMAL_WIDTH or 1))
end

function LovelyHud.WidthFromPixels(px, minimal)
    return px / D.GetScale() / (minimal and MINIMAL_WIDTH or 1)
end

-- The HUD fades out while the spawn menu (Q) or the context menu (C) is open, so it doesn't
-- get in the way. Shared by every part of the HUD, updated once per frame.
local fade, fadeFrame = 1, -1

local function MenuOpen()
    return IsValid(g_SpawnMenu) and g_SpawnMenu:IsVisible() or IsValid(g_ContextMenu) and g_ContextMenu:IsVisible()
end

function LovelyHud.Fade()
    if fadeFrame ~= FrameNumber() then
        fadeFrame = FrameNumber()
        local hidden = MenuOpen() and not LovelyHud.Editing
        fade = D.Approach(fade, hidden and 0 or 1, 14, RealFrameTime())
    end
    return fade
end

-- Whether a row or a part of the screen (LovelyHud.VehicleParts) is set to hide while you sit in a
-- vehicle, and you do. Never in the editor, it shows everything.
function LovelyHud.HiddenInVehicle(id)
    if LovelyHud.Editing then return false end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:InVehicle() then return false end
    return table.HasValue(LovelyHud.GetSettings().vehicleHidden, id)
end

-- The same as an alpha that fades (0 = hidden), for the parts that fade instead of popping away
local vehicleFades = {}
function LovelyHud.VehicleFade(id)
    local fade = vehicleFades[id]
    if not fade then
        fade = { value = 1, frame = -1 }
        vehicleFades[id] = fade
    end
    if fade.frame ~= FrameNumber() then
        fade.frame = FrameNumber()
        fade.value = D.Approach(fade.value, LovelyHud.HiddenInVehicle(id) and 0 or 1, 10, RealFrameTime())
    end
    return fade.value
end

-- Top-left corner of a box on screen (always kept inside the screen)
function LovelyHud.PanelPosition(panel, w, h)
    local x = panel.ax * (ScrW() - w) + S(panel.ox)
    local y = panel.ay * (ScrH() - h) + S(panel.oy)
    return math.Round(math.Clamp(x, 0, ScrW() - w)), math.Round(math.Clamp(y, 0, ScrH() - h))
end

------------------------------------------------------------------------
-- Drawing
------------------------------------------------------------------------

local ctx = {}

-- While editing, every box and row drawn this frame ends up here so the editor can find them
LovelyHud.Rects = {}

-- Where the boxes were drawn last, so notifications can stay clear of them.
-- homeY: where a box sits outside of vehicles (the chat stays put when it moves up in one).
LovelyHud.Boxes = {}

local function Shown(mod, editing)
    return editing or mod.Available(ctx) and not LovelyHud.HiddenInVehicle(mod.id)
end

-- Rows with mod.Animated (the area you're in) come and go smoothly instead of popping: their
-- progress runs from 0 (gone) to 1 (there) at a steady pace, backwards when they leave. On the
-- way in the space opens first, then the content wipes in from the left; leaving does the same
-- the other way round. A box of only such rows wipes open as a whole.
local IN_TIME, OUT_TIME = 0.6, 0.45 -- seconds
local rowProgress = {}

local function Stage(p, from, to) return math.Clamp((p - from) / (to - from), 0, 1) end
local function EaseOut(t) return 1 - (1 - t) ^ 3 end
local function EaseInOut(t) return t < 0.5 and 4 * t ^ 3 or 1 - (2 - 2 * t) ^ 3 / 2 end

-- Once per frame. The editor shows everything as it is, without animating.
local function UpdateProgress(settings, editing)
    for _, panel in ipairs(settings.panels) do
        for _, id in ipairs(panel.modules) do
            local mod = LovelyHud.Modules[id]
            if mod and mod.Animated then
                local was = rowProgress[id] or 0
                local p = editing and 1
                    or Shown(mod, editing) and math.min(was + ctx.dt / IN_TIME, 1)
                    or math.max(was - ctx.dt / OUT_TIME, 0)
                rowProgress[id] = p
                if p == 0 and was > 0 and mod.OnGone then mod.OnGone() end
            end
        end
    end
end

local function Progress(mod, editing)
    if mod.Animated then return rowProgress[mod.id] or 0 end
    return Shown(mod, editing) and 1 or 0
end

-- The rows of a box that are on screen: rows[i], their progress, how far their space is open, the
-- space above each and how much of a divider line goes there. Returns the count, the box height
-- and how far the box itself is in (below 1 only for a box of animated rows on its way in or out).
local rows, progress, opens, gaps, lines = {}, {}, {}, {}, {}

local function CollectRows(panel, editing)
    local minimal = ctx.minimal
    local count, steady, boxIn = 0, false, 0
    for _, id in ipairs(panel.modules) do
        local mod = LovelyHud.Modules[id]
        local p = mod and Progress(mod, editing) or 0
        if p > 0 then
            count = count + 1
            rows[count], progress[count] = mod, p
            steady = steady or not mod.Animated
            boxIn = math.max(boxIn, p)
        end
    end

    -- next to steady rows an animated row opens its own space; alone, the whole box comes and goes
    local h = S(minimal and D.PAD_MINIMAL or D.PAD) * 2
    for i = 1, count do
        local open = steady and EaseInOut(Stage(progress[i], 0, 0.6)) or 1
        opens[i] = open
        if i > 1 then
            local gap, divider = Gap(rows[i - 1], rows[i], minimal)
            local line = divider and 1 or 0
            local above = opens[i - 1]
            if above < 1 then
                -- the row above opens or closes: the space blends into what it is without that row
                local gapWithout, dividerWithout = 0, false
                if rows[i - 2] then gapWithout, dividerWithout = Gap(rows[i - 2], rows[i], minimal) end
                gap = gap * above + gapWithout * (1 - above)
                line = line * above + (dividerWithout and 1 or 0) * (1 - above)
            end
            gaps[i], lines[i] = gap * open, line * open
            h = h + gaps[i]
        end
        h = h + rows[i].Height(ctx) * open
    end
    return count, h, steady and 1 or boxIn
end

-- How wide an animated row's content was last frame (its Draw returns it), so the wipe runs
-- across the content and not across the whole box
local contentW = {}

-- render.SetScissorRect, kept inside the box's own clip while the box wipes open
local boxClip

local function Clip(x1, y1, x2, y2)
    if boxClip then
        x1, y1 = math.max(x1, boxClip[1]), math.max(y1, boxClip[2])
        x2, y2 = math.min(x2, boxClip[3]), math.min(y2, boxClip[4])
    end
    render.SetScissorRect(x1, y1, math.max(x1, x2), math.max(y1, y2), true)
end

local function Unclip()
    if boxClip then
        render.SetScissorRect(boxClip[1], boxClip[2], boxClip[3], boxClip[4], true)
    else
        render.SetScissorRect(0, 0, 0, 0, false)
    end
end

local function BottomLeft(panel)
    return panel.ax == 0 and panel.ay == 1
end

-- In a vehicle the boxes in the bottom left corner (health, armor, …) glide up to the middle of the
-- left edge, out of the way of speedometers, but not down into the chat. Returns how far they move.
local vehicle = 0

local function VehicleShift(settings, editing)
    local move = not editing and settings.vehicleMove ~= false and ctx.ply:InVehicle()
    vehicle = D.Approach(vehicle, move and 1 or 0, 6, ctx.dt)
    if vehicle < 0.001 then return 0 end

    local top, bottom = math.huge, -math.huge
    for _, panel in ipairs(settings.panels) do
        if BottomLeft(panel) then
            local count, h = CollectRows(panel, editing)
            if count > 0 then
                local _, y = LovelyHud.PanelPosition(panel, LovelyHud.BoxWidth(panel, ctx.minimal), h)
                top, bottom = math.min(top, y), math.max(bottom, y + h)
            end
        end
    end
    if top > bottom then return 0 end

    local height = bottom - top
    local target = math.Round((ScrH() - height) / 2)
    local chatTop = LovelyHud.Config.Chat ~= false and LovelyHud.ChatTop
    if chatTop then target = math.min(target, chatTop - S(16) - height) end
    target = math.max(target, S(24))
    return math.Round((target - top) * vehicle)
end

local function DrawPanel(panel, theme, editing, shift)
    local minimal = ctx.minimal
    local pad = S(minimal and D.PAD_MINIMAL or D.PAD)

    local count, h, boxIn = CollectRows(panel, editing)
    if count == 0 then return end

    local w = LovelyHud.BoxWidth(panel, minimal)
    local x, homeY = LovelyHud.PanelPosition(panel, w, h)
    local y = homeY + shift
    local alpha = surface.GetAlphaMultiplier()

    -- a box of only animated rows wipes open from its side of the screen (from the middle when
    -- it's centered) and fades in quickly, then its rows come in
    if boxIn < 1 then
        local open = EaseOut(Stage(boxIn, 0, 0.6))
        local openW = math.Round(w * open)
        local openX = x + math.Round((w - openW) * panel.ax)
        -- room around it for the styles' shadows, on the moving sides once it's open
        local room = S(12)
        boxClip = {
            openX - room * (panel.ax == 0 and 1 or open), y - room,
            openX + openW + room * (panel.ax == 1 and 1 or open), y + h + room,
        }
        Clip(boxClip[1], boxClip[2], boxClip[3], boxClip[4])
        surface.SetAlphaMultiplier(alpha * Stage(boxIn, 0, 0.25))
    end

    D.Panel(x, y, w, h, S(minimal and math.min(theme.Radius, 10) or theme.Radius), ctx.colors.Background, ctx.colors.Accent)
    table.insert(LovelyHud.Boxes, { x = x, y = y, w = w, h = h, homeY = homeY })

    local rect = editing and { panel = panel, x = x, y = y, w = w, h = h, rows = {} }
    local left, innerW = x + pad, w - pad * 2
    local cy = y + pad
    local text = ctx.colors.Text
    local boxAlpha = surface.GetAlphaMultiplier()

    for i = 1, count do
        local mod = rows[i]

        if i > 1 then
            if lines[i] > 0.01 then
                surface.SetDrawColor(text.r, text.g, text.b, 18 * lines[i])
                surface.DrawRect(left, cy + math.floor(gaps[i] / 2), innerW, 1)
            end
            cy = cy + gaps[i]
        end

        local rowH = mod.Height(ctx)
        local slotH = rowH * opens[i]
        if mod.Animated then
            -- inside its space, the content wipes in from the left and fades in (or out, leaving).
            -- Once it's all there only the row's top and bottom clip it (a new name rises through).
            local p = progress[i]
            local reveal = EaseOut(Stage(p, 0.35, 1))
            if reveal > 0.001 then
                local right = reveal < 1 and left + math.ceil(((contentW[mod.id] or innerW) + S(4)) * reveal) or left + innerW
                surface.SetAlphaMultiplier(boxAlpha * Stage(p, 0.35, 0.75))
                Clip(left - S(4), cy, right, cy + slotH)
                contentW[mod.id] = math.min(mod.Draw(ctx, left, cy, innerW) or innerW, innerW)
                Unclip()
                surface.SetAlphaMultiplier(boxAlpha)
            end
        else
            mod.Draw(ctx, left, cy, innerW)
        end
        if rect then table.insert(rect.rows, { id = mod.id, y = cy, h = rowH }) end
        cy = cy + slotH
    end

    if boxClip then
        boxClip = nil
        Unclip()
        surface.SetAlphaMultiplier(alpha)
    end
    if rect then table.insert(LovelyHud.Rects, rect) end
end

hook.Add("HUDPaint", "LovelyHud_Paint", function()
    local editing = LovelyHud.Editing ~= nil
    if not LovelyHud.IsSupported() or not editing and (not cvEnabled:GetBool() or LovelyHud.Config.Hud == false) then
        -- no boxes on screen: notifications and the chat needn't stay clear of any
        if #LovelyHud.Boxes > 0 then LovelyHud.Boxes = {} end
        return
    end
    if not editing and hook.Run("HUDShouldDraw", "LovelyHud") == false then return end -- e.g. while holding the camera

    local ply = LocalPlayer()
    if not IsValid(ply) or (not ply:Alive() and not editing) then return end

    local alpha = LovelyHud.Fade()
    if alpha < 0.01 then return end

    D.UpdateFonts()

    local settings = LovelyHud.GetSettings()
    local theme = LovelyHud.GetTheme(settings)

    ctx.ply = ply
    ctx.dt = RealFrameTime()
    ctx.colors = theme.Colors
    ctx.darkrp = LovelyHud.Config.ShowDarkRP and DarkRP ~= nil and ply.getDarkRPVar ~= nil
    ctx.ammo = LovelyHud.AmmoInfo(ply)
    ctx.preview = editing
    ctx.minimal = settings.minimal == true

    if editing then LovelyHud.Rects = {} end
    LovelyHud.Boxes = {}

    UpdateProgress(settings, editing)
    local shift = VehicleShift(settings, editing)

    surface.SetAlphaMultiplier(alpha)
    for _, panel in ipairs(settings.panels) do
        DrawPanel(panel, theme, editing, BottomLeft(panel) and shift or 0)
    end
    surface.SetAlphaMultiplier(1)
end)

