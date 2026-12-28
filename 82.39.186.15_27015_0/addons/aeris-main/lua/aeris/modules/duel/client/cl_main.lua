-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/duel/client/cl_main.lua
local STATES = Aeris.Duel.STATES
local CFG = Aeris.Duel.Config

local ENTRY_ICON = "aeris/weaponselector/fight.png"
local UNKNOWN_NAME = "Pokémon"

Aeris.Duel.Current = Aeris.Duel.Current or {}
Aeris.Duel.flExitEnd = 0

local function readFighter()
	local tSide = {fighter = Entity(net.ReadUInt(8)), trainer = Entity(net.ReadUInt(8))}
	tSide.name = IsValid(tSide.fighter) and tSide.fighter:Nick() or UNKNOWN_NAME
	tSide.level = IsValid(tSide.fighter) and tSide.fighter:GetAerisPokemonLevel() or 1
	if IsValid(tSide.trainer) and tSide.trainer:IsPlayer() then tSide.trainerName = tSide.trainer:Nick() end

	return tSide
end

local function getSideOf(tDuel, ply)
	for i, tSide in ipairs(tDuel.sides) do
		if tSide.fighter == ply or tSide.trainer == ply then return i end
	end
end

local function playStateSound(tDuel)
	if tDuel.state == STATES.Fight then return Aeris:PlaySound("common_decide_poke", 0.8) end
	if tDuel.state == STATES.Result then return Aeris:PlaySound("npc/success", 0.7) end

	Aeris:PlaySound("title_start", 0.5)
end

function Aeris.Duel:GetShown()
	local pLocal = LocalPlayer()
	local vPos = pLocal:GetPos()
	for iTerrain, tDuel in pairs(self.Current) do
		local iSide = getSideOf(tDuel, pLocal)
		if iSide then return tDuel, iTerrain, iSide end

		local tTerrain = self:GetTerrains()[iTerrain]
		if tTerrain and vPos:DistToSqr(tTerrain.pos) < CFG.WatchDistance ^ 2 then return tDuel, iTerrain end
	end
end

function Aeris.Duel:IsFighting(ply)
	for _, tDuel in pairs(self.Current) do
		if getSideOf(tDuel, ply) then return true end
	end

	return false
end

function Aeris.Duel:SendChallenge(pTarget)
	net.Start("Aeris.Duel:Challenge")
	net.WriteUInt(pTarget:EntIndex(), 8)
	net.SendToServer()
end

net.Receive("Aeris.Duel:State", function()
	local iTerrain = net.ReadUInt(4)
	local iState = net.ReadUInt(2)
	if iState == STATES.None then
		Aeris.Duel.Current[iTerrain] = nil

		return
	end

	local tSides = {readFighter(), readFighter()}
	local tPrevious = Aeris.Duel.Current[iTerrain]
	local tDuel = {state = iState, sides = tPrevious and tPrevious.sides or tSides, stateEnd = net.ReadFloat()}
	if iState == STATES.Result then
		tDuel.winner = net.ReadUInt(2)
		tDuel.ending = net.ReadUInt(3)
	end

	Aeris.Duel.Current[iTerrain] = tDuel
	if Aeris.Duel:GetShown() == tDuel then playStateSound(tDuel) end
end)

net.Receive("Aeris.Duel:Exit", function()
	Aeris.Duel.flExitEnd = net.ReadFloat()
	if Aeris.Duel.flExitEnd > 0 then Aeris:PlaySound("error", 0.6) end
end)

hook.Add("InitPostEntity", "aeris/duel/request-sync", function()
	net.Start("Aeris.Duel:Sync")
	net.SendToServer()
end)

local function canChallenge(pLocal, pTarget)
	if pTarget:IsPlayer() == false then return false end

	local iTerrain = Aeris.Duel:GetTerrainAt(pLocal:GetPos())

	return iTerrain ~= nil and Aeris.Duel.Current[iTerrain] == nil
		and Aeris.Duel:IsInTerrain(iTerrain, pTarget:GetPos())
end

local function addInteraction()
	local tInteractions = Aeris.Interaction.Config.Interactions
	for _, tInteraction in ipairs(tInteractions) do
		if tInteraction.action == "duel" then return end
	end

	tInteractions[#tInteractions + 1] = {
		name = "Défier en duel",
		icon = Material(ENTRY_ICON, "noclamp smooth"),
		action = "duel",
		sizeIcon = {20, 20},
		condition = canChallenge,
		function_callback = function(pTarget)
			Aeris.Duel:SendChallenge(pTarget)
			Aeris.Interaction:CloseMenu()
		end,
	}
end

hook.Add("Aeris:Loaded", "aeris/duel/add-interaction", addInteraction)

