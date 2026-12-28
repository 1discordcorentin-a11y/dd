-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/hitmarker.lua
Aeris.HUD = Aeris.HUD or {}
Aeris.HUD.Hitmarkers = Aeris.HUD.Hitmarkers or {}

local TYPE_ICON_CACHE = {}
local CRIT_COLOR = Color(255, 200, 40)
local CRIT_OUTLINE = color_black

local function getTypeIcon(sType)
	if not isstring(sType) or sType == "" then return nil end

	local mCached = TYPE_ICON_CACHE[sType]
	if mCached ~= nil then
		return mCached or nil
	end

	local mIcon = Argon:Material("aeris/hud/types/icons/" .. sType .. ".png")
	if not mIcon or mIcon:IsError() then
		TYPE_ICON_CACHE[sType] = false

		return nil
	end

	TYPE_ICON_CACHE[sType] = mIcon

	return mIcon
end

local function resolveHitmarkerType(sAttackType)
	if isstring(sAttackType) and sAttackType ~= "" then
		return Aeris.CharacterCreator:GetPokemonType(sAttackType)
	end

	local pPlayer = LocalPlayer()
	if not IsValid(pPlayer) or pPlayer:GetCharacterType() ~= "pokemon" then
		return nil
	end

	local tPokemon = pPlayer:GetCharacterPokemon()
	if not tPokemon then return nil end

	return Aeris.CharacterCreator:GetPokemonType(tPokemon.type)
end

net.Receive("Aeris.HUD.Hitmarker", function()
	local vPos = net.ReadVector()
	local iDamageCount = net.ReadFloat()
	local sAttackType = net.ReadString()
	local bCrit = net.ReadBool()

	local fAngle = math.rad(math.random(0, 360))
	local fRadius = math.random(RY(100), RY(180))

	table.insert(Aeris.HUD.Hitmarkers, {
		start = CurTime(),
		duration = 0.6,
		damage = iDamageCount,
		pos = vPos,
		offsetX = math.cos(fAngle) * fRadius,
		offsetY = math.sin(fAngle) * fRadius,
		type = sAttackType ~= "" and sAttackType or nil,
		crit = bCrit
	})
end)

hook.Add("HUDPaint", "Aeris.Hitmarker", function()
	if not Aeris.HUD.ShouldDraw() then return end

	local tHitmarkers = Aeris.HUD.Hitmarkers
	if #tHitmarkers == 0 then return end

	local RNDX = Argon.RNDX
	local iMaxSize = 100
	local iMinSize = 10

	for i = #tHitmarkers, 1, -1 do
		local tHitmarker = tHitmarkers[i]

		local fLife = (CurTime() - tHitmarker.start) / tHitmarker.duration
		if fLife >= 1 then
			table.remove(tHitmarkers, i)
			continue
		end

		local fAlpha = 1 - fLife
		local tScreen = tHitmarker.pos:ToScreen()

		local fApproach = (1 - fLife) * (1 - fLife)
		local iX = tScreen.x + tHitmarker.offsetX * fApproach
		local iY = tScreen.y + tHitmarker.offsetY * fApproach

		local iSize = math.Round(Lerp(fLife, iMaxSize, iMinSize), -1)
		local oFont = Aeris:Font(iSize, "ExtraBold")
		local iIconSize = RY(iSize)

		local iDamage = math.Round(tHitmarker.damage)
		local sLabel = tHitmarker.crit and ("CRIT -" .. iDamage) or ("-" .. iDamage)
		local mTypeIcon = getTypeIcon(resolveHitmarkerType(tHitmarker.type))
		local cText = tHitmarker.crit and CRIT_COLOR or color_white

		surface.SetAlphaMultiplier(fAlpha)

		if mTypeIcon then
			local iGap = RY(4)
			local iTextW = Argon:GetTextWidth(sLabel, oFont)
			local iTotalW = iTextW + iIconSize + iGap
			local iStartX = iX - iTotalW / 2

			RNDX.DrawMaterial(0, iStartX, iY - iIconSize / 2, iIconSize, iIconSize, color_white, mTypeIcon)

			if tHitmarker.crit then
				draw.SimpleTextOutlined(
					sLabel, oFont, iStartX + iIconSize + iGap, iY,
					cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER,
					2, CRIT_OUTLINE
				)
			else
				draw.SimpleText(sLabel, oFont, iStartX + iIconSize + iGap, iY, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		elseif tHitmarker.crit then
			draw.SimpleTextOutlined(
				sLabel, oFont, iX, iY,
				cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
				2, CRIT_OUTLINE
			)
		else
			draw.SimpleText(sLabel, oFont, iX, iY, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		surface.SetAlphaMultiplier(1)
	end
end)

