-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rollers/client/cl_hud.lua
local tConfig = Aeris.Rollers.Config

local COLOR_PILL = Color(221, 243, 254)
local COLOR_KEY = Color(49, 49, 49)
local COLOR_TEXT = Color(49, 49, 49)

local flNextRequest = 0

hook.Add("PlayerButtonDown", "Aeris.Rollers:Toggle", function(ply, iButton)
	if iButton ~= tConfig.ToggleKey then return end
	if ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
	if Aeris.Rollers:IsEquipped(ply) == false then return end
	if ply:IsTyping() or gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) then return end

	local flNow = CurTime()
	if flNextRequest > flNow then return end
	flNextRequest = flNow + tConfig.ToggleCooldown

	net.Start("Aeris.Rollers:Toggle")
	net.SendToServer()
end)

hook.Add("HUDPaint", "Aeris.Rollers:Prompt", function()
	local RNDX = Argon and Argon.RNDX
	if not RNDX then return end
	if Aeris.HUD and Aeris.HUD.ShouldDraw and not Aeris.HUD.ShouldDraw() then return end
	if Aeris.NPC and IsValid(Aeris.NPC.vDialog) then return end

	local pLocal = LocalPlayer()
	if not IsValid(pLocal) or pLocal:Alive() == false or pLocal:InVehicle() then return end
	if Aeris.Rollers:IsEquipped(pLocal) == false then return end

	local sKey = (input.GetKeyName(tConfig.ToggleKey) or "?"):upper()
	local sAction = Aeris.Rollers:IsActive(pLocal) and "retirer les rollers" or "passer en mode roller"
	local sText = "Appuyer sur " .. sKey .. " pour " .. sAction
	local sFont = Aeris:Font(24, "Bold")

	surface.SetFont(sFont)
	local iTextW = surface.GetTextSize(sText)

	local iH = RY(52)
	local iKeySize = RY(37)
	local iPad = RY(9)
	local iW = iPad * 3 + iKeySize + iTextW + RY(12)
	local iX, iY = RY(38), RY(906)

	if Aeris.Fight and Aeris.Fight.PlayerCanFly and Aeris.Fight:PlayerCanFly(pLocal) then
		iY = iY - iH - RY(12)
	end

	RNDX.Draw(iH / 2, iX, iY, iW, iH, COLOR_PILL, RNDX.SHAPE_CIRCLE)

	local iKeyX = iX + iPad + iKeySize / 2
	local iCenterY = iY + iH / 2
	RNDX.DrawCircle(iKeyX, iCenterY, iKeySize, COLOR_KEY)
	draw.SimpleText(sKey, Aeris:Font(28, "Bold"), iKeyX, iCenterY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	draw.SimpleText(sText, sFont, iX + iPad * 2 + iKeySize, iCenterY, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)

