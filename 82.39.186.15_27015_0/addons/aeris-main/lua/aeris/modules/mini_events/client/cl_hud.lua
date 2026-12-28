-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/mini_events/client/cl_hud.lua
local MiniEvents = Aeris.MiniEvents

local MARKER_LIFT = Vector(0, 0, 110)
local MARKER_HIDE_DISTANCE = 260
local ICON_SHARE = 0.62
local COLOR_PVP = Color(229, 72, 77)
local COLOR_PEACE = Color(47, 160, 100)

local function getEntity(tEvent)
	local sClass = tEvent.active and tEvent.kind.class
	local eEntity = sClass and Aeris.GetByClass(sClass)[1]

	return IsValid(eEntity) and eEntity or nil
end

local function getName(ply)
	return ply:GetPokemonName() or ply:Nick()
end

local function getOwnDistance(vPos)
	return Aeris.HUD.GetMeters(LocalPlayer():GetPos():Distance(vPos)) .. " m"
end

local CARDS = {}

function CARDS.alpha(tEvent, tCard, eAlpha)
	if not eAlpha then return end

	local iHealth, iFull = eAlpha:GetCurrentHP(), math.max(eAlpha:GetFullHP(), 1)
	tCard.title = eAlpha:Nick()
	tCard.left = string.format(
		"Niv. %d · %s / %s PV", eAlpha:GetPokemonLevel(), string.Comma(iHealth), string.Comma(iFull)
	)
	tCard.part = iHealth / iFull

	local bClose = MiniEvents:IsInZone(tEvent.kind, tEvent.pos, LocalPlayer():GetPos())
	tCard.warning = bClose and Aeris.Bosses.GetWarning(eAlpha) or nil
end

function CARDS.meteores(_, tCard)
	tCard.left = "Objets au sol, roches à miner"
end

function CARDS.colis(_, tCard, eCrate)
	if not eCrate then return end
	if not eCrate:HasLanded() then
		tCard.left = "Le colis descend"

		return
	end

	local pHolder = eCrate:GetHolder()
	if not IsValid(pHolder) then
		tCard.left = "Reste à côté 60 s pour l'ouvrir"

		return
	end

	tCard.part = eCrate:GetElapsedTime() / eCrate:GetKind().OpenTime
	local sState = pHolder == LocalPlayer() and "Tu l'ouvres" or getName(pHolder) .. " l'ouvre"
	if eCrate:GetOpenAt() == 0 then sState = "Bloqué par un ennemi" end
	tCard.left = sState .. " · " .. math.floor(tCard.part * 100) .. " %"
end

function CARDS.voleur(tEvent, tCard, eFish)
	if not eFish then return end
	if not eFish:IsCarried() then
		tCard.left = "Touche-le avec un Pokémon"

		return
	end

	local pCarrier = eFish:GetCarrier()
	local flLeft = math.max(eFish:GetHoldEnd() - CurTime(), 0)
	tCard.left = "Porté par " .. (IsValid(pCarrier) and getName(pCarrier) or "un Pokémon")
	if pCarrier == LocalPlayer() then tCard.left = "Garde-le jusqu'au bout" end
	tCard.endsAt = eFish:GetHoldEnd()
	tCard.part = 1 - flLeft / tEvent.kind.HoldTime
end

local BADGES = {
	alpha = function(tEvent, RNDX, iX, iY, iSize)
		Aeris.PokemonIcon:Draw(RNDX, tEvent.pokemon, iX, iY, iSize, iSize)
	end,
	meteores = function(_, RNDX, iX, iY, iSize)
		RNDX.DrawMaterial(0, iX, iY, iSize, iSize, color_white, Argon:Material(Aeris.Items.comet_shard.icon))
	end,
	colis = function(tEvent, _, iX, iY, iSize)
		draw.SimpleText("R", Aeris.HUD.Font(30, "ExtraBold"), iX + iSize / 2, iY + iSize / 2, tEvent.kind.color,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end,
	voleur = function(_, RNDX, iX, iY, iSize)
		Aeris.PokemonIcon:Draw(RNDX, "magicarpe", iX, iY, iSize, iSize)
	end,
}

local function getCard(tEvent)
	local tKind = tEvent.kind
	local eEntity = getEntity(tEvent)
	local vPos = eEntity and eEntity:GetNetworkOrigin() or tEvent.pos
	local tCard = {
		title = tKind.title,
		level = MiniEvents:GetPvPLabel(tKind),
		levelColor = tKind.pvp and COLOR_PVP or COLOR_PEACE,
		endsAt = tEvent.active and tEvent.endsAt or tEvent.startsAt,
		ring = tKind.color,
		left = "Commence bientôt",
		right = tEvent.place .. " · " .. getOwnDistance(vPos),
		part = tEvent.active and 0 or 1 - (tEvent.startsAt - CurTime()) / tKind.announce,
		badge = function(RNDX, iCX, iCY, iSize)
			local iIcon = iSize * ICON_SHARE
			BADGES[tEvent.id](tEvent, RNDX, iCX - iIcon / 2, iCY - iIcon / 2, iIcon)
		end,
	}
	if tEvent.active then CARDS[tEvent.id](tEvent, tCard, eEntity) end

	return tCard
end

local function isHidden()
	return MiniEvents.Current == nil or Aeris.Duel:GetShown() ~= nil or IsValid(Aeris.NPC.vDialog)
end

function MiniEvents:DrawCard(RNDX)
	if isHidden() then return end

	local tCard = getCard(self.Current)
	tCard.bar = function(iX, iY, iW, iH)
		Aeris.Bosses.DrawProgressBar(RNDX, math.Clamp(tCard.part, 0, 1), iX, iY, iW, iH)
	end
	Aeris.Bosses.DrawCard(RNDX, tCard)
	if tCard.warning then Aeris.Bosses.DrawWarning(RNDX, tCard.warning) end
end

local function getMarker(tEvent)
	local eEntity = getEntity(tEvent)
	if tEvent.id == "voleur" and eEntity then
		if eEntity:GetCarrier() == LocalPlayer() then return end

		return eEntity:GetNetworkOrigin(), "Magicarpe doré"
	end

	return eEntity and eEntity:GetNetworkOrigin() or tEvent.pos, tEvent.kind.title
end

hook.Add("HUDPaint", "aeris/mini_events/draw-marker", function()
	if isHidden() or not Argon.RNDX or not Aeris.HUD.ShouldDraw() then return end
	if Aeris.Bosses.Progress then return end

	local tEvent = MiniEvents.Current
	local vPos, sLabel = getMarker(tEvent)
	if not vPos then return end

	local flDistance = LocalPlayer():GetPos():Distance(vPos)
	if flDistance < (tEvent.kind.MarkerDistance or MARKER_HIDE_DISTANCE) then return end

	local sPvP = " · " .. MiniEvents:GetPvPLabel(tEvent.kind)
	Aeris.HUD.DrawMarker(vPos + MARKER_LIFT, sLabel .. sPvP, flDistance, tEvent.kind.color)
end)

