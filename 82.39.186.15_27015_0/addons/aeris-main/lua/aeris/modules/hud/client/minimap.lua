-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/minimap.lua
local iBlipSize = 14
local BLIP_RANGE = 5000
local flYawLerpSpeed = 14
local flRadiusLerpSpeed = 10

local fRadiusNormal = Aeris.HUD.Config.MinimapZoom.default
local fRadiusSprint = Aeris.HUD.Config.MinimapZoom.sprint

local cWater = Color(126, 200, 240)
local cSafe = Color(47, 191, 113)
local cUnsafe = Color(242, 176, 30)

local sPokemonMinimapIcon = "aeris/scoreboard/pokemon.png"
local sTrainerMinimapIcon = "aeris/scoreboard/trainer.png"

local fLerpedYaw = 0
local fLerpedRadius = fRadiusNormal
local bLerpReady = false

local tBlipMaterials = {}

local CAMP_CLASS = "ent_aeris_camp"
local CAMP_REFRESH_DELAY = 1
local CAMP_OUTER_SIZE = 12
local CAMP_INNER_SIZE = 8
local PIN_SIZE = 20
local PIN_DOWN = 90

local tCampMarkers = {}

timer.Create("Aeris.HUD.Minimap.Camps", CAMP_REFRESH_DELAY, 0, function()
	tCampMarkers = ents.FindByClass(CAMP_CLASS)
end)

local function IsPlayerSprinting(ply)
	if not ply:KeyDown(IN_SPEED) then return false end
	if ply:Crouching() then return false end
	if not ply:OnGround() then return false end

	return ply:GetVelocity():Length2D() > 50
end

local function GetBlipMaterial(sIcon)
	if not tBlipMaterials[sIcon] then
		tBlipMaterials[sIcon] = Material(sIcon, "smooth noclamp")
	end

	local mat = tBlipMaterials[sIcon]
	if mat:IsError() then return end

	return mat
end

local function GetArrowPoly(iCX, iCY, iH)
	local iHalfW = iH * 0.45

	return {
		{x = iCX, y = iCY - iH * 0.6},
		{x = iCX + iHalfW, y = iCY + iH * 0.4},
		{x = iCX - iHalfW, y = iCY + iH * 0.4}
	}
end

local function WorldToMinimap(vWorldPos, vCamPos, fYaw, fViewRadius, iMapRadius, bNoClamp)
	local fX, fY = vWorldPos.x - vCamPos.x, vWorldPos.y - vCamPos.y
	local fCos, fSin = math.cos(math.rad(fYaw)), math.sin(math.rad(fYaw))
	local fScale = iMapRadius / fViewRadius

	local fPX = (fX * fSin - fY * fCos) * fScale
	local fPY = -(fX * fCos + fY * fSin) * fScale
	if bNoClamp then return fPX, fPY end

	local fDist = math.sqrt(fPX * fPX + fPY * fPY)
	if fDist > iMapRadius then
		fPX = fPX / fDist * iMapRadius
		fPY = fPY / fDist * iMapRadius
	end

	return fPX, fPY
end

local function DrawFloorImage(tFloor, iCX, iCY, vCamPos, fYaw, fViewRadius, iMapRadius)
	local fScale = iMapRadius / fViewRadius
	local vMins, vMaxs = tFloor.mins, tFloor.maxs
	local vImageCenter = (vMins + vMaxs) * 0.5
	local fPX, fPY = WorldToMinimap(vImageCenter, vCamPos, fYaw, fViewRadius, iMapRadius, true)

	local iX, iY = iCX + fPX, iCY + fPY
	local iW, iH = (vMaxs.x - vMins.x) * fScale, (vMaxs.y - vMins.y) * fScale

	surface.SetDrawColor(255, 255, 255)
	local mFloor = Aeris.HUD.GetMapFloorMaterial(tFloor)
	if mFloor:IsError() == false then
		surface.SetMaterial(mFloor)
		surface.DrawTexturedRectRotated(iX, iY, iW, iH, 90 - fYaw)
	end
	surface.SetMaterial(Aeris.HUD.GetMapFogMaterial(tFloor))
	surface.DrawTexturedRectRotated(iX, iY, iW, iH, 90 - fYaw)
end

local function DrawWaypoints(iCX, iCY, vCamPos, fYaw, fViewRadius, iMapRadius, tFloor)
	local tBlips = Aeris.HUD.Config and Aeris.HUD.Config.MinimapBlips
	if not tBlips then return end

	local RNDX = Argon.RNDX

	for _, tBlip in ipairs(tBlips) do
		if not tBlip.pos then continue end

		local iSize = RY(tBlip.size or iBlipSize)
		iSize = iSize * 2

		if not tBlip.far and vCamPos:Distance(tBlip.pos) > (tBlip.range or BLIP_RANGE) then continue end

		if not Aeris.HUD.IsOnMapFloor(tBlip.pos, tFloor) then continue end
		if not Aeris.HUD.IsDiscovered(tBlip.pos) then continue end

		local fPX, fPY = WorldToMinimap(tBlip.pos, vCamPos, fYaw, fViewRadius, iMapRadius)
		local iX = iCX + fPX - iSize / 2
		local iY = iCY + fPY - iSize / 2
		local mat = GetBlipMaterial(tBlip.icon)

		if mat then
			RNDX.DrawMaterial(0, iX, iY, iSize, iSize, color_white, mat)
		else
			RNDX.DrawCircle(iCX + fPX, iCY + fPY, iSize, color_black)
		end
	end
end

local function DrawCamps(iCX, iCY, vCamPos, fYaw, fViewRadius, iMapRadius, tFloor)
	local RNDX = Argon.RNDX
	local iOuter, iInner = RY(CAMP_OUTER_SIZE), RY(CAMP_INNER_SIZE)

	for _, eCamp in ipairs(tCampMarkers) do
		if not IsValid(eCamp) then continue end

		local vPos = eCamp:GetPos()
		if not Aeris.HUD.IsOnMapFloor(vPos, tFloor) then continue end
		if not Aeris.HUD.IsDiscovered(vPos) then continue end

		local tDifficulty = Aeris.Camps:GetDifficulty(eCamp:GetMaxLevel())
		local fPX, fPY = WorldToMinimap(vPos, vCamPos, fYaw, fViewRadius, iMapRadius)
		RNDX.DrawCircle(iCX + fPX, iCY + fPY, iOuter, color_white)
		RNDX.DrawCircle(iCX + fPX, iCY + fPY, iInner, tDifficulty.color)
	end
end

local function DrawPlayers(iCX, iCY, vCamPos, fYaw, fViewRadius, iMapRadius, tFloor)
	local pLocal = LocalPlayer()
	if not IsValid(pLocal) then return end

	local RNDX = Argon.RNDX
	local iPokemonSize = RY(18)
	local matPokemon = Argon:Material(sPokemonMinimapIcon)
	local matTrainer = Argon:Material(sTrainerMinimapIcon)

	for _, pPlayer in ipairs(player.GetAll()) do
		if pPlayer == pLocal then continue end
		if not IsValid(pPlayer) or not pPlayer:Alive() then continue end

		local sType = pPlayer:GetCharacterType()
		if not sType then continue end
		if pPlayer:GetNWBool("Aeris.HUD:MapHidden") then continue end

		local vPos = pPlayer:GetPos()
		if not Aeris.HUD.IsOnMapFloor(vPos, tFloor) then continue end
		if not Aeris.HUD.IsDiscovered(vPos) then continue end

		local fPX, fPY = WorldToMinimap(vPos, vCamPos, fYaw, fViewRadius, iMapRadius)

		if sType == "trainer" then
			local iX = iCX + fPX - iPokemonSize / 2
			local iY = iCY + fPY - iPokemonSize / 2
			RNDX.DrawMaterial(0, iX, iY, iPokemonSize, iPokemonSize, Aeris:Color(228, 53, 46), matTrainer)
		elseif sType == "pokemon" then
			local iX = iCX + fPX - iPokemonSize / 2
			local iY = iCY + fPY - iPokemonSize / 2
			RNDX.DrawMaterial(0, iX, iY, iPokemonSize, iPokemonSize, Aeris:Color(27, 106, 248), matPokemon)
		end
	end
end

local function DrawPin(iCX, iCY, vCamPos, fYaw, fViewRadius, iMapRadius)
	local fPX, fPY = WorldToMinimap(Aeris.HUD.vWaypoint, vCamPos, fYaw, fViewRadius, iMapRadius, true)
	local fDist = math.sqrt(fPX * fPX + fPY * fPY)
	local fAngle = PIN_DOWN
	if fDist > iMapRadius then
		fAngle = math.deg(math.atan2(fPY, fPX))
		fPX, fPY = fPX / fDist * iMapRadius, fPY / fDist * iMapRadius
	end

	local _, iFloorSide = Aeris.HUD.GetWaypointLabel()
	Aeris.HUD.DrawWaypointPin(iCX + fPX, iCY + fPY, RY(PIN_SIZE), fAngle, iFloorSide)
end

hook.Add("Think", "Aeris.HUD.Minimap.Update", function()
	if IsValid(Aeris.NPC.vDialog) then return end

	local pLocal = LocalPlayer()
	if not IsValid(pLocal) or not pLocal:Alive() then return end

	local fTargetYaw = pLocal:EyeAngles().y
	local fTargetRadius = IsPlayerSprinting(pLocal) and fRadiusSprint or fRadiusNormal

	if not bLerpReady then
		fLerpedYaw = fTargetYaw
		fLerpedRadius = fTargetRadius
		bLerpReady = true
	end

	local flFrame = FrameTime()
	fLerpedYaw = LerpAngle(flFrame * flYawLerpSpeed, Angle(0, fLerpedYaw, 0), Angle(0, fTargetYaw, 0)).y
	fLerpedRadius = Lerp(flFrame * flRadiusLerpSpeed, fLerpedRadius, fTargetRadius)
end)

local function DrawPill(sText, iCX, iY, cDot)
	local RNDX = Argon.RNDX
	local tColors = Aeris.HUD.Colors
	local sFont = Aeris.HUD.Font(13, "Bold")
	surface.SetFont(sFont)

	local iTextW, iTextH = surface.GetTextSize(sText)
	local iDot = cDot and RY(9) or 0
	local iDotW = cDot and iDot + RY(7) or 0
	local iW, iH = iTextW + iDotW + RY(24), iTextH + RY(8)
	local iX = iCX - iW / 2

	RNDX.DrawShadows(iH / 2, iX, iY, iW, iH, tColors.Shadow, RY(6), RY(16))
	RNDX.Draw(iH / 2, iX, iY, iW, iH, tColors.Panel)
	if cDot then RNDX.DrawCircle(iX + RY(12) + iDot / 2, iY + iH / 2, iDot, cDot) end
	draw.SimpleText(sText, sFont, iX + RY(12) + iDotW, iY + iH / 2, tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return iY + iH + RY(3)
end

hook.Add("HUDPaint", "Aeris.HUD.Minimap", function()
	if not Aeris.HUD.ShouldDraw() then return end
	if IsValid(Aeris.NPC.vDialog) then return end

	local pLocal = LocalPlayer()
	if not IsValid(pLocal) or not pLocal:Alive() then return end
	if not bLerpReady then return end

	local RNDX = Argon.RNDX

	local tColors = Aeris.HUD.Colors
	local iOuterSize = RY(220)
	local iBorder = RY(6)
	local iOuterX = ScrW() - RY(260)
	local iOuterY = RY(40)
	local iSize = iOuterSize - iBorder * 2
	local iX = iOuterX + iBorder
	local iY = iOuterY + iBorder
	local iCX = iX + iSize / 2
	local iCY = iY + iSize / 2
	local iMapRadius = iSize / 2

	local vCamPos = pLocal:GetPos()
	local tFloor = Aeris.HUD.GetMapFloor(vCamPos.z)

	RNDX.DrawShadows(iOuterSize / 2, iOuterX, iOuterY, iOuterSize, iOuterSize, tColors.Shadow, RY(10), RY(24))
	RNDX.DrawCircle(iCX, iCY, iOuterSize, color_white)

	Argon:StencilMask(function()
		RNDX.DrawCircle(iCX, iCY, iSize, color_white)
	end, function()
		RNDX.DrawCircle(iCX, iCY, iSize, cWater)
		if tFloor then
			DrawFloorImage(tFloor, iCX, iCY, vCamPos, fLerpedYaw, fLerpedRadius, iMapRadius)
		end
	end)

	DrawWaypoints(iCX, iCY, vCamPos, fLerpedYaw, fLerpedRadius, iMapRadius, tFloor)
	DrawCamps(iCX, iCY, vCamPos, fLerpedYaw, fLerpedRadius, iMapRadius, tFloor)
	DrawPlayers(iCX, iCY, vCamPos, fLerpedYaw, fLerpedRadius, iMapRadius, tFloor)

	local iArrowH, iArrowOutline = RY(16), RY(3)
	draw.NoTexture()
	surface.SetDrawColor(color_white)
	surface.DrawPoly(GetArrowPoly(iCX, iCY, iArrowH + iArrowOutline * 2))
	surface.SetDrawColor(tColors.Brand)
	surface.DrawPoly(GetArrowPoly(iCX, iCY, iArrowH))

	local iBadge = RY(28)
	local fYawRad = math.rad(fLerpedYaw)
	local fBadgeR = iOuterSize / 2 - RY(4)
	local iBadgeCX = iCX - math.cos(fYawRad) * fBadgeR
	local iBadgeCY = iCY - math.sin(fYawRad) * fBadgeR
	RNDX.DrawCircle(iBadgeCX, iBadgeCY, iBadge, tColors.Brand)
	draw.SimpleText("N", Aeris.HUD.Font(13, "Bold"), iBadgeCX, iBadgeCY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if Aeris.HUD.vWaypoint then DrawPin(iCX, iCY, vCamPos, fLerpedYaw, fLerpedRadius, iMapRadius) end

	local iPillY = iOuterY + iOuterSize + RY(5)
	local sZone = Aeris.ZonesPopups and Aeris.ZonesPopups.CurrentZone
	if sZone and sZone ~= "" then iPillY = DrawPill(sZone, iCX, iPillY) end
	if not Aeris.SafeZones.IsPlayerInside(pLocal) then return end

	local iDelay = math.ceil(Aeris.SafeZones.GetProtectionDelay(pLocal))
	if iDelay > 0 then
		DrawPill("Zone sûre dans " .. iDelay .. " s", iCX, iPillY, cUnsafe)
	else
		DrawPill("Zone sûre", iCX, iPillY, cSafe)
	end
end)

