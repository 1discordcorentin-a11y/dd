-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/cl_overhead.lua
Aeris.HUD = Aeris.HUD or {}

local OVERHEAD_DISTANCE = 1500
local BEHIND_MARGIN = 300
local OUTLINE_OFFSETS = {{-1, -1}, {1, -1}, {-1, 1}, {1, 1}}

local function GetPlayerName(pPlayer)
	return pPlayer:Nick()
end

local function GetOverheadPos(pPlayer)
	return Aeris.Bones:GetDisplayOverheadPos(pPlayer)
end

function Aeris.HUD.IsBehindView(vPos, vEye)
	local fX, fY, fZ = vPos:Unpack()
	local fEyeX, fEyeY, fEyeZ = vEye:Unpack()
	local fDirX, fDirY, fDirZ = EyeVector():Unpack()

	return (fX - fEyeX) * fDirX + (fY - fEyeY) * fDirY + (fZ - fEyeZ) * fDirZ < -BEHIND_MARGIN
end

function Aeris.HUD.DrawOverheadText(sText, sFont, iY, cColor, iAlignY)
	surface.SetFont(sFont)
	local iW, iH = surface.GetTextSize(sText)
	local iX = math.ceil(-iW / 2)
	iY = iAlignY == TEXT_ALIGN_BOTTOM and math.ceil(iY - iH) or iY

	surface.SetTextColor(color_black)
	for _, tOffset in ipairs(OUTLINE_OFFSETS) do
		surface.SetTextPos(iX + tOffset[1], iY + tOffset[2])
		surface.DrawText(sText)
	end

	surface.SetTextColor(cColor)
	surface.SetTextPos(iX, iY)
	surface.DrawText(sText)
end

function Aeris.HUD.IsOverheadVisible(pPlayer, vEye)
	if pPlayer:IsDormant() or pPlayer:GetNoDraw() or not pPlayer:Alive() then return false end

	local vPos = pPlayer:GetPos()
	if vPos:DistToSqr(vEye) > OVERHEAD_DISTANCE * OVERHEAD_DISTANCE then return false end

	return not Aeris.HUD.IsBehindView(vPos, vEye)
end

function Aeris.HUD.DrawPokemonStats(iCurrHP, iMaxHP, iLevel, sLabel)
	local RNDX = Argon.RNDX
	local fHP = math.Clamp(iCurrHP / iMaxHP, 0, 1)
	local iHPW = RY(220)

	RNDX.Draw(RY(8), -iHPW/2, RY(10), iHPW, RY(12), Aeris:Color(20, 20, 20, 255*0.7))
	RNDX.Draw(RY(8), -iHPW/2, RY(10), iHPW*fHP, RY(12), Aeris:Color(40, 215, 129))

	local sLevelText = (sLabel or "") .. "Lv. " .. iLevel
	local iLevelW = Argon:GetTextWidth(sLevelText, Aeris:Font(30, "SemiBold")) + RY(50)

	local tPoly = {
		{ x = -iLevelW/2, y = -RY(70) },
		{ x = -iLevelW/2+RY(15), y = -RY(70)-RY(34)/2 },
		{ x = iLevelW/2-RY(15), y = -RY(70)-RY(34)/2 },
		{ x = iLevelW/2, y = -RY(70) },
		{ x = iLevelW/2-RY(15), y = -RY(70)+RY(34)/2 },
		{ x = -iLevelW/2+RY(15), y = -RY(70)+RY(34)/2 },
	}

	draw.NoTexture()
	surface.SetDrawColor(0, 0, 0, 200)
	surface.DrawPoly(tPoly)
	surface.SetDrawColor(255, 255, 255, 20)
	if surface.DrawPolyOutlined then
		surface.DrawPolyOutlined(tPoly, RY(1))
	end

	draw.SimpleText(sLevelText, Aeris:Font(30, "SemiBold"), 0, -RY(70)+RY(2), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("InitPostEntity", "Aeris.HUD.Overhead:PrecacheFonts", function()
	Aeris:Font(48, "SemiBold")
	Aeris:Font(30, "SemiBold")
end)

hook.Add("PostDrawTranslucentRenderables", "Aeris.HUD.Overhead", function(bDepth, bSkybox)
	if bSkybox then return end
	if not Aeris.HUD.ShouldDraw() then return end
	local pLocal = LocalPlayer()
	if not IsValid(pLocal) then return end

	local vEye = EyePos()
	local eyeAng = pLocal:EyeAngles()
	local renderAng = Angle(0, eyeAng.y - 90, 90)
	local sFont = Aeris:Font(48, "SemiBold")

	local RNDX = Argon.RNDX
	if not RNDX then return end

	for _, pPlayer in ipairs(player.GetAll()) do
		if not IsValid(pPlayer) then continue end
		if pPlayer == pLocal then continue end
		if not Aeris.HUD.IsOverheadVisible(pPlayer, vEye) then continue end
		if Aeris.PokemonCatch and Aeris.PokemonCatch.ShouldHideOverhead
			and Aeris.PokemonCatch:ShouldHideOverhead(pPlayer) then continue end

		local sType = pPlayer:GetCharacterType()
		if sType ~= "pokemon" and sType ~= "trainer" then continue end

		local vPos = GetOverheadPos(pPlayer)
		local sName = GetPlayerName(pPlayer)

		cam.Start3D2D(vPos, renderAng, 0.12)
			Aeris.HUD.DrawOverheadText(sName, sFont, 100, color_white, TEXT_ALIGN_BOTTOM)

			if sType == "pokemon" then
				Aeris.HUD.DrawPokemonStats(pPlayer:Health(), pPlayer:GetMaxHealth(), pPlayer:GetAerisPokemonLevel())
			end
		cam.End3D2D()
	end
end)

