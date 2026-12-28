-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pokemon_catch/client/capture_hud.lua
local PILL_HEIGHT = 40
local PILL_PADDING = 18
local BALL_LABEL_OFFSET = Vector(0, 0, 26)
local TARGET_LABEL_OFFSET = Vector(0, 0, 14)

local COLOR_PILL = Color(11, 34, 82, 205)
local COLOR_BORDER = Color(255, 255, 255, 50)
local COLOR_BLOCKED = Color(255, 128, 128)
local COLOR_LOW = Color(255, 188, 92)
local COLOR_HIGH = Color(128, 232, 150)
local HIGH_CHANCE = 0.75

local function paintPill(vecWorld, sText, cText)
	local tScreen = vecWorld:ToScreen()
	if not tScreen.visible then return end

	local RNDX = Argon.RNDX
	if not RNDX then return end

	local sFont = Aeris:Font(20, "Bold")
	surface.SetFont(sFont)

	local iW, iH = surface.GetTextSize(sText) + RY(PILL_PADDING) * 2, RY(PILL_HEIGHT)
	local iX, iY = tScreen.x - iW / 2, tScreen.y - iH
	RNDX.Draw(iH / 2, iX, iY, iW, iH, COLOR_PILL)
	RNDX.DrawOutlined(iH / 2, iX, iY, iW, iH, COLOR_BORDER, RY(2))
	draw.SimpleText(sText, sFont, tScreen.x, iY + iH / 2, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function paintAimedTarget(pLocal)
	local eWeapon = pLocal:GetActiveWeapon()
	if not IsValid(eWeapon) or eWeapon:GetClass() ~= "aeris_pokeball" then return end

	local pTarget = eWeapon.pAimedPokemon
	if not IsValid(pTarget) then return end

	local vecTop = pTarget:GetPos() + Vector(0, 0, pTarget:OBBMaxs().z) + TARGET_LABEL_OFFSET
	local sReason = eWeapon:GetBlockReason()
	if sReason ~= "" then return paintPill(vecTop, sReason, COLOR_BLOCKED) end

	local flChance = Aeris.PokemonCatch:GetCaptureChance(eWeapon:GetCaptureRate(), pTarget)
	local cChance = flChance >= HIGH_CHANCE and COLOR_HIGH or COLOR_LOW
	paintPill(vecTop, "Chance de capture : " .. math.floor(flChance * 100) .. " %", cChance)
end

local function paintThrownBalls(pLocal)
	for _, eBall in ipairs(Aeris.GetByClass("ent_aeris_pokeball")) do
		if eBall:GetThrower() ~= pLocal or eBall:GetBallState() ~= eBall.STATE_CAPTURING then continue end
		if eBall:GetCaptureResult() ~= 0 then continue end

		local sText = eBall:GetCaptureAccepted() and "Capture en cours..." or "En attente de sa réponse..."
		paintPill(eBall:GetVisualCenter() + BALL_LABEL_OFFSET, sText, color_white)
	end
end

hook.Add("HUDPaint", "Aeris.PokemonCatch:CaptureHUD", function()
	if not Aeris.HUD.ShouldDraw() then return end

	local pLocal = LocalPlayer()
	if not IsValid(pLocal) or not pLocal:Alive() then return end

	paintAimedTarget(pLocal)
	paintThrownBalls(pLocal)
end)

