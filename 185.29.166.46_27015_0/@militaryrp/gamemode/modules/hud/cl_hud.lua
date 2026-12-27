-- oink.industries
-- lua source: @militaryrp/gamemode/modules/hud/cl_hud.lua

local UI = Paradox.UI
local HUD = ParadoxMRP.HUD
local K = HUD.Colors
local CL = HUD._cl
local hudFonts = CL.hudFonts
local closeWeaponSelector = CL.closeWeaponSelector
local drawCompass = CL.drawCompass
local drawOperatorBlock = CL.drawOperatorBlock
local drawVoiceModeCenter = CL.drawVoiceModeCenter
local drawActiveSpeakers = CL.drawActiveSpeakers
local drawWeaponAmmo = CL.drawWeaponAmmo
local drawVehicleHUD = CL.drawVehicleHUD
local drawWeaponPickups = CL.drawWeaponPickups
local drawWeaponSelector = CL.drawWeaponSelector

local deathStartedAt = 0
local lastRespawnRem = -1
local respawnTimerStr = "00:00"

local cachedComputerPanel = nil
local cachedCarDealerPanel = nil
local nextOverlayProbeAt = 0

local function isNamedOverlayVisible(cached, name, now)
if IsValid(cached) then
return cached:IsVisible(), cached
end

if not (vgui and vgui.CursorVisible and vgui.CursorVisible()) then
return false, nil
end

if now < nextOverlayProbeAt then
return false, nil
end

local world = vgui.GetWorldPanel and vgui.GetWorldPanel() or nil

if IsValid(world) and world.Find then
local found = world:Find(name)

if IsValid(found) then
return found:IsVisible(), found
end
end

return false, nil
end

local function isExternalOverlayOpen()
local comp = ParadoxMRP.Computer

if comp and comp.IsOpen and comp.IsOpen() then
return true
end

local dealer = ParadoxMRP.CarDealer

if dealer and dealer.IsOpen and dealer.IsOpen() then
return true
end

local now = CurTime()
local compOpen
compOpen, cachedComputerPanel = isNamedOverlayVisible(cachedComputerPanel, "ParadoxMRPComputerOS", now)

if compOpen then return true end

local dealerOpen
dealerOpen, cachedCarDealerPanel = isNamedOverlayVisible(cachedCarDealerPanel, "ParadoxMRPCarDealer", now)

if now >= nextOverlayProbeAt and vgui and vgui.CursorVisible and vgui.CursorVisible() then
nextOverlayProbeAt = now + 0.1
end

return dealerOpen
end

local function drawDeathScreen(sw, sh, S)
if deathStartedAt == 0 then
deathStartedAt = CurTime()
lastRespawnRem = -1
end

surface.SetDrawColor(K.veil.r, K.veil.g, K.veil.b, K.veil.a)
surface.DrawRect(0, 0, sw, sh)

local cx, cy = sw * 0.5, sh * 0.48

if UI.Icon and UI.Icons and UI.Icons.heart then
UI.Icon("heart", cx - S(14), cy - S(58), S(28), K.meta)
end

draw.SimpleText("HORS DE COMBAT", hudFonts.deathBig, cx, cy, K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

local respawnSec = (ParadoxMRP.Settings and ParadoxMRP.Settings.respawnTime) or 1
local rem = math.max(0, math.ceil((deathStartedAt + respawnSec) - CurTime()))

if rem > 0 then
if rem ~= lastRespawnRem then
lastRespawnRem = rem
respawnTimerStr = string.format("%02d:%02d", math.floor(rem / 60), rem % 60)
end

draw.SimpleText("Réapparition dans", hudFonts.announce, cx, cy + S(36),
K.meta, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(respawnTimerStr, hudFonts.deathTim, cx, cy + S(62),
K.lifeCrit, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
else
draw.SimpleText("Cliquez pour réapparaître", hudFonts.announce, cx, cy + S(36),
K.meta, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end

local function isHUDContextVisible()
local charUI = ParadoxMRP.Characters and ParadoxMRP.Characters._cl
if charUI and IsValid(charUI.overlay) then return false end

local board = ParadoxMRP.Scoreboard and ParadoxMRP.Scoreboard._cl
if board and IsValid(board.rootOverlay) then return false end

if ParadoxMRP.F4 and ParadoxMRP.F4.IsOpen and ParadoxMRP.F4.IsOpen() then return false end
if isExternalOverlayOpen() then return false end
if ParadoxMRP.Spectate and ParadoxMRP.Spectate.IsActive() then return false end

local ply = LocalPlayer()
if not IsValid(ply) or not ply:GetChar() then return false end

local wep = ply:GetActiveWeapon()
if IsValid(wep) and wep:GetClass() == "gmod_camera" then return false end

if IsValid(wep) and wep.GetInspectingProgress and wep:GetInspectingProgress() > 0.05 then
return false
end

return true, ply
end


local paintVisibleFrame = -1

function HUD.ShouldDraw()
if paintVisibleFrame == FrameNumber() then return true end

local visible, ply = isHUDContextVisible()

if not visible then return false end

return ply:Alive()
end

hook.Add("HUDPaint", "ParadoxMRP:TacticalHUD", function()
local visible, ply = isHUDContextVisible()

if not visible then return end

local char = ply:GetChar()
local sw, sh = ScrW(), ScrH()
local S = UI.Scale

if not ply:Alive() then
closeWeaponSelector()

if not (HUD.DrawHeadshotDeath and HUD.DrawHeadshotDeath(sw, sh, S)) then
drawDeathScreen(sw, sh, S)
end

return
end

deathStartedAt = 0
paintVisibleFrame = FrameNumber()

local theme = HUD.GetTheme(ply)
drawCompass(ply, theme, sw, S)
drawOperatorBlock(ply, char, theme, S(36), sh - S(32), S)
drawVoiceModeCenter(ply, sw, sh, S)

local radioSpeaker = ParadoxMRP.Radio and ParadoxMRP.Radio.ActiveSpeaker
and ParadoxMRP.Radio.ActiveSpeaker() or nil
drawActiveSpeakers(ply, sw, sh, S, radioSpeaker)

if ParadoxMRP.Radio and ParadoxMRP.Radio.DrawHUD then
ParadoxMRP.Radio.DrawHUD(sw, sh, S, radioSpeaker)
end

if not (ply:InVehicle() and drawVehicleHUD(ply, sw, sh, S)) then
drawWeaponAmmo(ply, theme, sw, sh, S)
end

drawWeaponPickups(ply, theme, sw, sh, S)
drawWeaponSelector(ply, theme, sw, sh, S)

if ParadoxMRP.Medical and ParadoxMRP.Medical.DrawHUD then
ParadoxMRP.Medical.DrawHUD(ply, sw, sh, S)
end

paintVisibleFrame = -1
end)

