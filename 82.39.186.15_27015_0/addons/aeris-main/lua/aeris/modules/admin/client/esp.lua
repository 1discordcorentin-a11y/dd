-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/esp.lua
local function getCoordonates(pPlayer)
    local min, max = pPlayer:OBBMins(), pPlayer:OBBMaxs()
    local corners = {
        Vector( min.x, min.y, min.z ),
        Vector( min.x, min.y, max.z ),
        Vector( min.x, max.y, min.z ),
        Vector( min.x, max.y, max.z ),
        Vector( max.x, min.y, min.z ),
        Vector( max.x, min.y, max.z ),
        Vector( max.x, max.y, min.z ),
        Vector( max.x, max.y, max.z )
    }
    local minX, minY, maxX, maxY = ScrW() * 2, ScrH() * 2, 0, 0
    for _, corner in pairs( corners ) do
        local onScreen = pPlayer:LocalToWorld( corner ):ToScreen()
        minX, minY = math.min( minX, onScreen.x ), math.min( minY, onScreen.y )
        maxX, maxY = math.max( maxX, onScreen.x ), math.max( maxY, onScreen.y )
    end
    return minX, minY, maxX, maxY
end

local MIN_SCALE = 0.7
local SCALE_DISTANCE = 1500
local PAD_X, PAD_Y = 12, 7
local SEGMENT_GAP = 8
local BAR_H, BAR_GAP = 5, 5
local POINT_SIZE = 14

local function isShown(sSetting)
	return Aeris.Admin.Settings[sSetting].get_value()
end

local function getLevel(pPlayer)
	local bPokemon = pPlayer:GetCharacterType() == "pokemon"

	return pPlayer:GetNWInt(bPokemon and "AerisPokemonLevel" or "AerisLevel")
end

local function getDetails(pPlayer, flHealth)
	local tColors = Aeris.HUD.Colors
	local tDetails = {}
	if isShown("affichage_usergroup") then
		tDetails[#tDetails + 1] = {text = pPlayer:GetUserGroup(), color = tColors.Muted}
	end
	if isShown("affichage_service") and Aeris.Admin:IsOnDuty(pPlayer) then
		tDetails[#tDetails + 1] = {text = "En service", color = tColors.Brand}
	end
	local iLevel = isShown("affichage_niveau") and getLevel(pPlayer) or 0
	if iLevel > 0 then
		tDetails[#tDetails + 1] = {text = "Niv. " .. iLevel, color = tColors.Text}
	end
	if isShown("affichage_hp") then
		local sHealth = math.Round(pPlayer:Health()) .. "/" .. math.Round(pPlayer:GetMaxHealth()) .. " PV"
		tDetails[#tDetails + 1] = {text = sHealth, color = Aeris.HUD.GetHealthColor(flHealth)}
	end

	return tDetails
end

local function measureDetails(tDetails, sFont, iGap)
	local iW = 0
	for i, tDetail in ipairs(tDetails) do
		tDetail.w = Argon:GetTextWidth(tDetail.text, sFont)
		iW = iW + tDetail.w + (i > 1 and iGap or 0)
	end

	return iW
end

local function drawPlate(RNDX, pPlayer, iCX, iBottom, flScale)
	local tColors = Aeris.HUD.Colors
	local flHealth = math.Clamp(pPlayer:Health() / math.max(pPlayer:GetMaxHealth(), 1), 0, 1)
	local sName = isShown("affichage_name") and (pPlayer:getDarkRPVar("rpname") or pPlayer:Nick())
	local tDetails = getDetails(pPlayer, flHealth)
	if not sName and #tDetails == 0 then return end

	local sNameFont, sFont = Aeris:Font(20 * flScale, "Bold"), Aeris:Font(16 * flScale, "Bold")
	local iGap, iPadX, iPadY = RY(SEGMENT_GAP) * flScale, RY(PAD_X) * flScale, RY(PAD_Y) * flScale
	local iNameH = sName and draw.GetFontHeight(sNameFont) or 0
	local iDetailsH = #tDetails > 0 and draw.GetFontHeight(sFont) or 0
	local iDetailsW = measureDetails(tDetails, sFont, iGap)
	local iInnerW = math.max(sName and Argon:GetTextWidth(sName, sNameFont) or 0, iDetailsW)
	local bBar = isShown("affichage_hp")
	local iBarH = RY(BAR_H) * flScale
	local iW = iInnerW + iPadX * 2
	local iH = iNameH + iDetailsH + iPadY * 2 + (bBar and iBarH + RY(BAR_GAP) * flScale or 0)
	local iX, iY = iCX - iW / 2, iBottom - iH

	RNDX.Draw(RY(10) * flScale, iX, iY, iW, iH, tColors.Panel)
	if sName then draw.SimpleText(sName, sNameFont, iCX, iY + iPadY, tColors.Text, TEXT_ALIGN_CENTER) end

	local iTextX = iCX - iDetailsW / 2
	for _, tDetail in ipairs(tDetails) do
		draw.SimpleText(tDetail.text, sFont, iTextX, iY + iPadY + iNameH, tDetail.color)
		iTextX = iTextX + tDetail.w + iGap
	end
	if not bBar then return end

	local iBarY = iY + iH - iPadY - iBarH
	RNDX.Draw(iBarH / 2, iX + iPadX, iBarY, iInnerW, iBarH, tColors.Surface)
	RNDX.Draw(iBarH / 2, iX + iPadX, iBarY, iInnerW * flHealth, iBarH, Aeris.HUD.GetHealthColor(flHealth))
end

hook.Add("HUDPaint", "Aeris.Admin:ESP", function()
	if not Aeris.HUD.ShouldDraw() then return end

	local pLocal = LocalPlayer()
	if not Aeris:IsStaff(pLocal) or not Aeris.Admin:IsOnDuty(pLocal) then return end

	local RNDX = Argon.RNDX
	local iMaxDistance = Aeris.Admin.Settings["distance_esp"].get_value()
	local bPoint = isShown("affichage_point")

	for _, pPlayer in player.Iterator() do
		if pPlayer == pLocal then continue end

		local flDistance = pLocal:GetPos():Distance(pPlayer:GetPos())
		if flDistance > iMaxDistance or not pPlayer:WorldSpaceCenter():ToScreen().visible then continue end

		local iMinX, iMinY, iMaxX = getCoordonates(pPlayer)
		local iCX = (iMinX + iMaxX) / 2
		local flScale = math.Clamp(1 - flDistance / SCALE_DISTANCE, MIN_SCALE, 1)
		local iPoint = RY(POINT_SIZE) * flScale
		if bPoint then
			RNDX.DrawCircle(iCX, iMinY, iPoint + RY(4), Aeris.HUD.Colors.Brand)
			RNDX.DrawCircle(iCX, iMinY, iPoint, color_white)
		end
		drawPlate(RNDX, pPlayer, iCX, iMinY - iPoint, flScale)
	end
end)

