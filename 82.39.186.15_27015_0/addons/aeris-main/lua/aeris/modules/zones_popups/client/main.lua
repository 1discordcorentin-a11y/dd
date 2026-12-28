-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/zones_popups/client/main.lua
Aeris = Aeris or {}
Aeris.ZonesPopups = Aeris.ZonesPopups or {}
Aeris.ZonesPopups.Config = Aeris.ZonesPopups.Config or {}

local function RY(x)
    return ScrH() * (x / 1080)
end

local function GetZones()
    local cfg = Aeris.ZonesPopups.Config
    return (cfg and cfg.Zones) or {}
end

local state = {
    lastCheck = 0,
    checkInterval = 0.1,
    prevPos = nil,
    inside = {},

    displayZoneName = "",
    popupUntil = 0,
    popupDuration = 3.0,
    cooldownUntil = {},

    alpha = 0,
    alphaSpeedIn = 5,
    alphaSpeedOut = 10,
}

local function ShouldShowPopup()
    return state.displayZoneName ~= "" and CurTime() < state.popupUntil
end

function Aeris.ZonesPopups.Show(name, label, color)
    local now = CurTime()
    if not name or name == "" then return end
    if (state.cooldownUntil[name] or 0) > now then return end

    state.displayZoneName = name
    state.displayLabel = label or "NOUVELLE ZONE"
    state.displayColor = color or Aeris.HUD.Colors.BrandLight
    state.popupUntil = now + state.popupDuration
    state.cooldownUntil[name] = state.popupUntil
end

local function SyncInsideFlags(pos, zones)
    local inside = {}
    for i, zone in ipairs(zones) do
        local mins, maxs = Aeris.ZonesPopups.GetZoneAABB(zone)
        inside[i] = mins and Aeris.ZonesPopups.IsInsideZone(zone, pos, mins, maxs) or false
    end
    state.inside = inside
end

local function UpdateAlpha(ft)
    local targetAlpha = ShouldShowPopup() and 1 or 0
    local speed = targetAlpha > state.alpha and state.alphaSpeedIn or state.alphaSpeedOut

    state.alpha = Lerp(math.Clamp(ft * speed, 0, 1), state.alpha, targetAlpha)
end

local COLOR_LINE = Color(255, 255, 255, 255 * 0.9)
local COLOR_NAME_SHADOW = Color(11, 34, 82, 255 * 0.55)
local GRADIENT_TO_RIGHT = Material("vgui/gradient-r", "smooth noclamp")
local GRADIENT_TO_LEFT = Material("vgui/gradient-l", "smooth noclamp")

local function DrawPopup(alpha)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local centerX = ScrW() / 2
	local y = RY(150 + (Aeris.HUD.iTopInset or 0))

	surface.SetAlphaMultiplier(alpha)

	Aeris.HUD.DrawSpacedText(state.displayLabel, Aeris.HUD.Font(13, "Bold"), centerX, y, state.displayColor, 0.2,
		TEXT_ALIGN_CENTER)

	local rowY = y + RY(56)
	local nameFont = Aeris.HUD.Font(52, "Bold")
	draw.SimpleText(state.displayZoneName, Aeris.HUD.Font(52, "Bold", 16), centerX, rowY + RY(4), COLOR_NAME_SHADOW,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	local textW = draw.SimpleText(state.displayZoneName, nameFont, centerX, rowY, color_white, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)

	local gap, dotSize = RY(20), RY(10)
	local lineW, lineH = RY(140), RY(3)
	local dotOffset = textW / 2 + gap + dotSize / 2
	local lineOffset = dotOffset + dotSize / 2 + gap

	RNDX.DrawCircle(centerX - dotOffset, rowY, dotSize, state.displayColor)
	RNDX.DrawCircle(centerX + dotOffset, rowY, dotSize, state.displayColor)
	RNDX.DrawMaterial(0, centerX - lineOffset - lineW, rowY - lineH / 2, lineW, lineH, COLOR_LINE, GRADIENT_TO_RIGHT)
	RNDX.DrawMaterial(0, centerX + lineOffset, rowY - lineH / 2, lineW, lineH, COLOR_LINE, GRADIENT_TO_LEFT)

	surface.SetAlphaMultiplier(1)
end

hook.Add("Think", "Aeris.ZonesPopups.Think", function()
    local now = CurTime()
    if now - state.lastCheck < state.checkInterval then return end
    state.lastCheck = now

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local pos = ply:GetPos()
    local zones = GetZones()

    if not state.prevPos then
        state.prevPos = pos
        SyncInsideFlags(pos, zones)
        return
    end

    local prevPos = state.prevPos
    state.prevPos = pos

    local velocity = ply:GetVelocity()

    for i, zone in ipairs(zones) do
        local mins, maxs = Aeris.ZonesPopups.GetZoneAABB(zone)
        if not mins then
            state.inside[i] = false
            continue
        end

        local wasInside = state.inside[i] == true
        local isInside = Aeris.ZonesPopups.IsInsideZone(zone, pos, mins, maxs)
        local entered = isInside and not wasInside
        if not zone.sector then
            entered = Aeris.ZonesPopups.DidEnterVolume(wasInside, isInside, prevPos, pos, mins, maxs)
        end
        state.inside[i] = isInside

        if not entered then continue end

        local direction = Aeris.ZonesPopups.GetZoneDirection(zone)
        if direction and not Aeris.ZonesPopups.IsInwardMovement(prevPos, pos, direction, velocity) then
            continue
        end

        Aeris.ZonesPopups.CurrentZone = zone.name or "Zone"
        Aeris.ZonesPopups.Show(zone.name or "Zone", zone.label)
    end
end)

hook.Add("HUDPaint", "Aeris.ZonesPopups.HUD", function()
    if not Aeris.HUD.ShouldDraw() then return end
    UpdateAlpha(FrameTime())

    if state.alpha <= 0.001 then return end

    DrawPopup(state.alpha)
end)

