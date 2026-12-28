-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/camps/client/rewards.lua
local DURATION = 4
local FADE_TIME = 0.35
local BAR_SPEED = 6
local BOTTOM_OFFSET = 300
local COLOR_LOOT = Color(47, 191, 113)

local tReward
local flBar = 0

net.Receive("Aeris.Camps:Reward", function()
	local sName, iXP = net.ReadString(), net.ReadUInt(20)
	local tLoot = {}
	for i = 1, net.ReadUInt(2) do
		local tItem = Aeris.Items[net.ReadString()]
		tLoot[i] = tItem and tItem.name or "Objet"
	end

	local flNow = RealTime()
	local bStack = tReward ~= nil and flNow < tReward.expire
	if bStack then
		iXP = iXP + tReward.xp
		table.Add(tLoot, tReward.loot)
	else
		flBar = LocalPlayer():GetAerisPokemonXPProgress()
	end

	tReward = {
		title = sName .. " vaincu",
		xp = iXP,
		loot = tLoot,
		start = bStack and tReward.start or flNow,
		expire = flNow + DURATION,
	}
	Aeris:PlaySound("common_decide", 0.4)
end)

local function drawReward(RNDX, pLocal)
	local tColors = Aeris.HUD.Colors
	local flProgress, iXP, iRequired = pLocal:GetAerisPokemonXPProgress()
	flBar = Lerp(math.min(1, FrameTime() * BAR_SPEED), flBar, flProgress)

	local sXPFont, sTitleFont = Aeris.HUD.Font(26, "Bold"), Aeris.HUD.Font(13, "Bold")
	local sTextFont = Aeris.HUD.Font(11, "Medium")
	local sXP = "+" .. string.Comma(tReward.xp) .. " XP"
	local sLoot = #tReward.loot > 0 and "Butin au sol : " .. table.concat(tReward.loot, ", ")
	local iPad = RY(20)
	local iXPW = Argon:GetTextWidth(sXP, sXPFont)
	local iHeaderW = iXPW + RY(24) + Argon:GetTextWidth(tReward.title, sTitleFont)
	local iLootW = sLoot and Argon:GetTextWidth(sLoot, sTitleFont) or 0
	local iW = math.max(RY(360), iHeaderW + iPad * 2, iLootW + iPad * 2)
	local iH = sLoot and RY(120) or RY(92)
	local iX, iY = (ScrW() - iW) / 2, ScrH() - RY(BOTTOM_OFFSET) - iH

	RNDX.DrawShadows(RY(20), iX, iY, iW, iH, tColors.Shadow, RY(8), RY(20))
	RNDX.Draw(RY(20), iX, iY, iW, iH, tColors.Panel)

	draw.SimpleText(sXP, sXPFont, iX + iPad, iY + RY(28), tColors.Brand, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(tReward.title, sTitleFont, iX + iW - iPad, iY + RY(28), tColors.Text, TEXT_ALIGN_RIGHT,
		TEXT_ALIGN_CENTER)

	local iBarW, iBarH = iW - iPad * 2, RY(10)
	RNDX.Draw(iBarH / 2, iX + iPad, iY + RY(50), iBarW, iBarH, tColors.Surface)
	RNDX.Draw(iBarH / 2, iX + iPad, iY + RY(50), math.max(iBarH, iBarW * flBar), iBarH, tColors.Brand)

	local sProgress = iRequired > 0 and string.Comma(iXP) .. " / " .. string.Comma(iRequired) .. " XP" or "Niveau max"
	draw.SimpleText("Niv. " .. pLocal:GetAerisPokemonLevel(), sTextFont, iX + iPad, iY + RY(74), tColors.Muted,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(sProgress, sTextFont, iX + iW - iPad, iY + RY(74), tColors.Muted, TEXT_ALIGN_RIGHT,
		TEXT_ALIGN_CENTER)

	if not sLoot then return end

	draw.SimpleText(sLoot, sTitleFont, iX + iW / 2, iY + RY(99), COLOR_LOOT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "aeris/camps/draw-reward", function()
	if not tReward then return end

	local flNow = RealTime()
	if flNow >= tReward.expire then
		tReward = nil
		return
	end

	local RNDX = Argon.RNDX
	if not RNDX or not Aeris.HUD.ShouldDraw() then return end

	surface.SetAlphaMultiplier(math.Clamp(math.min(flNow - tReward.start, tReward.expire - flNow) / FADE_TIME, 0, 1))
	drawReward(RNDX, LocalPlayer())
	surface.SetAlphaMultiplier(1)
end)

