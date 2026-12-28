-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/healer/shared/config.lua
Aeris.Healer = Aeris.Healer or {}

Aeris.Healer.Config = {
	MachineSearchRadius = 500,
	MaxNPCDistance = 200,
	MaxBalls = 6,

	MachineModel = "models/aeris/import/pokemon_center_healing_machine.mdl",
	BallModel = "models/aeris/props/pokeball/pokeball.mdl",
	TrayModel = "models/hunter/plates/plate025x05.mdl",
	SocketModel = "models/hunter/tubes/circle2x2.mdl",

	StandOffset = Vector(36, 3, 0),
	DrawerTravel = 14,
	Slots = {
		Vector(13.05, -2.15, 36.4),
		Vector(13.05, 2.25, 36.4),
		Vector(13.05, 6.55, 36.4),
		Vector(13.05, 10.85, 36.4),
		Vector(13.05, 15.25, 36.4),
		Vector(13.05, 19.55, 36.4),
	},

	Sounds = {
		give = "aeris/ui_v2/common_item_count.ogg",
		place = "aeris/ui/pokeball/clac.mp3",
		drawer = "aeris/ui/pc/enter.mp3",
		jingle = "aeris/healer/soin.mp3",
		done = "aeris/ui/npc/success.wav",
	},

	Lines = {
		give = "Je m'occupe de vos Pokémon, un instant !",
		back = "Merci d'avoir patienté ! Vos Pokémon sont en pleine forme.",
	},
}

local WALK_SPEED = 95
local WALK_MIN = 0.9
local WALK_MAX = 2.2

function Aeris.Healer:GetWalkTime(flDistance)
	return math.Clamp(flDistance / WALK_SPEED, WALK_MIN, WALK_MAX)
end

function Aeris.Healer:GetTimeline(iCount, flWalk)
	local tTimes = {giveStep = 0.22, placeStep = 0.62, collectStep = 0.34, flight = 0.5, drawerTime = 0.55}

	tTimes.give = 1.2
	tTimes.turn = tTimes.give + (iCount - 1) * tTimes.giveStep + tTimes.flight + 0.3
	tTimes.arrive = tTimes.turn + flWalk
	tTimes.place = tTimes.arrive + 0.5
	tTimes.drawerIn = tTimes.place + iCount * tTimes.placeStep + 0.35
	tTimes.heal = tTimes.drawerIn + tTimes.drawerTime
	tTimes.healed = tTimes.heal + 2.9
	tTimes.drawerOut = tTimes.healed + 0.45
	tTimes.collect = tTimes.drawerOut + tTimes.drawerTime + 0.15
	tTimes.leave = tTimes.collect + iCount * tTimes.collectStep + 0.45
	tTimes.home = tTimes.leave + flWalk
	tTimes.receive = tTimes.home + 0.2
	tTimes.bow = tTimes.receive + (iCount - 1) * tTimes.giveStep + tTimes.flight + 0.1
	tTimes.stop = tTimes.bow + 1.5

	return tTimes
end

function Aeris.Healer:GetPatients(tTeam)
	local tInBall, tHurt = {}, {}

	for iTeamSlot = 1, math.min(Aeris.PokemonCatch:GetTeamMaxSlots(), self.Config.MaxBalls) do
		local pPokemon = Aeris.PokemonCatch:GetTeamPokemonPlayer(tTeam[iTeamSlot])
		if not IsValid(pPokemon) or not Aeris.PokemonCatch:IsPokemonInBall(pPokemon) then continue end

		tInBall[#tInBall + 1] = pPokemon
		if Aeris.PokemonCatch:IsPokemonFainted(pPokemon) or pPokemon:Health() < pPokemon:GetMaxHealth() then
			tHurt[#tHurt + 1] = pPokemon
		end
	end

	return #tHurt > 0 and tHurt or tInBall
end

