-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/montures/client/cl_hud.lua
local tConfig = Aeris.Montures.Config

local LABEL_SPACING = 0.1
local CHECK_DELAY = 0.2

local tButton
local flNextCheck = 0

local function FindPokemon(ply)
	local pNearest, flNearest
	for _, tEntry in pairs(Aeris.PokemonCatch:GetLocalTrainerTeam()) do
		local pPokemon = Aeris.PokemonCatch:GetTeamPokemonPlayer(tEntry)
		local tMount = pPokemon and pPokemon:IsDormant() == false and Aeris.Montures:GetPokemonMount(pPokemon)
		if not tMount or Aeris.Montures:IsInReach(ply, pPokemon, tMount) == false then continue end

		local flDistance = ply:GetPos():DistToSqr(pPokemon:GetPos())
		if not pNearest or flDistance < flNearest then
			pNearest, flNearest = pPokemon, flDistance
		end
	end

	return pNearest
end

local function GetPokemonName(pPokemon)
	return pPokemon:GetPokemonName()
end

local function GetButton(ply)
	local pRider = Aeris.Montures:GetRider(ply)
	if pRider then return {label = "FAIRE DESCENDRE", name = pRider:Nick()} end
	if ply:GetCharacterType() ~= "trainer" then return end

	local pMounted = Aeris.Montures:GetPokemon(ply)
	if pMounted then return {label = "DESCENDRE", name = GetPokemonName(pMounted)} end

	local pPokemon = FindPokemon(ply)
	if not pPokemon or Aeris.Montures:GetMountReason(ply, pPokemon) then return end

	local tMount = Aeris.Montures:GetPokemonMount(pPokemon)
	local bSaddle = Aeris.Montures:HasSaddle(ply, tMount)
	local sSaddle = tConfig.Saddles[tMount.kind].name

	return {
		label = bSaddle and "MONTER" or string.upper(sSaddle) .. " REQUISE",
		name = GetPokemonName(pPokemon)
	}
end

local function ToggleMount()
	local ply = LocalPlayer()
	local bLeaving = Aeris.Montures:GetRider(ply) or Aeris.Montures:GetPokemon(ply)
	local pPokemon = not bLeaving and ply:GetCharacterType() == "trainer" and FindPokemon(ply)
	if not bLeaving and not pPokemon then return end

	flNextCheck = 0
	net.Start("Aeris.Montures:Toggle")
	net.WriteEntity(pPokemon or NULL)
	net.SendToServer()
end

local function RegisterBinds()
	Aeris.Bind:RegisterAction("aeris_mount_toggle", ToggleMount)
end

RegisterBinds()
hook.Add("Aeris:Loaded", "Aeris.Montures:Binds", RegisterBinds)

hook.Add("HUDPaint", "Aeris.Montures:Button", function()
	local RNDX = Argon and Argon.RNDX
	if not RNDX or Aeris.HUD.ShouldDraw() == false or IsValid(Aeris.NPC.vDialog) then return end

	if RealTime() >= flNextCheck then
		flNextCheck = RealTime() + CHECK_DELAY
		tButton = GetButton(LocalPlayer())
	end
	if not tButton then return end

	local tColors = Aeris.HUD.Colors
	local sKey = Aeris.Bind:GetBindValue("aeris_mount_toggle_key", KEY_T)
	local sKeyFont = Aeris.HUD.Font(14, "Bold")
	local sLabelFont = Aeris.HUD.Font(11, "Bold")
	local sNameFont = Aeris.HUD.Font(17, "Bold")

	local iPad, iGap, iKeyH, iH = RY(12), RY(12), RY(36), RY(60)
	local iKeyW = math.max(iKeyH, Argon:GetTextWidth(sKey, sKeyFont) + RY(16))
	local iLabelW = Aeris.HUD.DrawSpacedText(tButton.label, sLabelFont, 0, 0, nil, LABEL_SPACING)
	local iTextW = math.max(Argon:GetTextWidth(tButton.name, sNameFont), iLabelW)
	local iW = iPad * 2 + iKeyW + iGap + iTextW + RY(8)

	local iX, iY = RY(38), RY(830)
	local iCenterY = iY + iH / 2
	RNDX.DrawShadows(iH / 2, iX, iY, iW, iH, tColors.Shadow, RY(10), RY(24))
	RNDX.Draw(iH / 2, iX, iY, iW, iH, tColors.Panel)

	local iKeyX = iX + iPad
	RNDX.Draw(RY(10), iKeyX, iCenterY - iKeyH / 2, iKeyW, iKeyH, tColors.Surface)
	draw.SimpleText(
		sKey,
		sKeyFont,
		iKeyX + iKeyW / 2,
		iCenterY,
		tColors.Brand,
		TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER
	)

	local iTextX = iKeyX + iKeyW + iGap
	Aeris.HUD.DrawSpacedText(tButton.label, sLabelFont, iTextX, iCenterY - RY(20), tColors.Muted, LABEL_SPACING)
	draw.SimpleText(
		tButton.name,
		sNameFont,
		iTextX,
		iCenterY + RY(8),
		tColors.Ink,
		TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER
	)
end)

