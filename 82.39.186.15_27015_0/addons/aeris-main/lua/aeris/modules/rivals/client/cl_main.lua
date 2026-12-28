-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rivals/client/cl_main.lua
local Rivals = Aeris.Rivals
local CFG = Rivals.Config
local STATES = Aeris.Duel.STATES
local ENDINGS = Aeris.Duel.ENDINGS

local FIGHTER_SIDE = 1
local COUNTDOWN_SOUND = "title_start"
local WIN_TEXT = "Tous ses Pokémon sont hors de combat"
local TIMEOUT_TEXT = "Temps écoulé : le dresseur garde l'avantage"

local tCurrent

function Rivals:Accept(eNPC)
	net.Start("Aeris.Rivals:Accept")
	net.WriteEntity(eNPC)
	net.SendToServer()
end

local function getEndingText(iWinner, iEnding)
	if iEnding == ENDINGS.Knockout and iWinner == FIGHTER_SIDE then return WIN_TEXT end
	if iEnding == ENDINGS.Timeout then return TIMEOUT_TEXT end
end

local function playStateSound(iState)
	if tCurrent and tCurrent.state == iState then return end
	if iState == STATES.Fight then return Aeris:PlaySound("common_decide_poke", 0.8) end
	if iState == STATES.Result then return Aeris:PlaySound("npc/success", 0.7) end

	Aeris:PlaySound(COUNTDOWN_SOUND, 0.5)
end

net.Receive("Aeris.Rivals:State", function()
	local iState = net.ReadUInt(2)
	local flStateEnd = net.ReadFloat()
	Aeris.Duel.flExitEnd = net.ReadFloat()

	local pFighter, pTrainer = net.ReadEntity(), net.ReadEntity()
	local iPokemon = net.ReadUInt(13)
	local tPokemon = Aeris.Config.Pokemons[net.ReadString()]
	local iLevel, iIndex, iCount = net.ReadUInt(7), net.ReadUInt(2), net.ReadUInt(2)
	local iWinner, iEnding = net.ReadUInt(2), net.ReadUInt(3)

	playStateSound(iState)
	tCurrent = {
		state = iState,
		stateEnd = flStateEnd,
		timeLimit = CFG.TimePerPokemon,
		winner = iWinner,
		ending = iEnding,
		text = getEndingText(iWinner, iEnding),
		pokemon = iPokemon,
		sides = {
			{
				fighter = pFighter,
				name = IsValid(pFighter) and pFighter:Nick() or "",
				level = iLevel,
				trainerName = IsValid(pTrainer) and pTrainer:Nick() or nil,
			},
			{
				name = tPokemon.name,
				level = iLevel,
				trainerName = string.format("Pokémon %d sur %d", iIndex, iCount),
			},
		},
	}
end)

hook.Add("HUDPaint", "aeris/rivals/draw-fight", function()
	if not tCurrent then return end
	if tCurrent.state == STATES.Result and CurTime() >= tCurrent.stateEnd then
		tCurrent = nil

		return
	end
	if not Argon.RNDX or not Aeris.HUD.ShouldDraw() then return end

	tCurrent.sides[2].fighter = Entity(tCurrent.pokemon)
	Aeris.Duel.DrawFight(Argon.RNDX, tCurrent, FIGHTER_SIDE)
end)

