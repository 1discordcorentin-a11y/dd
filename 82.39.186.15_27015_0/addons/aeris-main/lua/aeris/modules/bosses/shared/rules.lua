-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bosses/shared/rules.lua
Aeris.Bosses.CounterCache = Aeris.Bosses.CounterCache or {}

local function toList(xType)
	if istable(xType) then return xType end

	return {xType}
end

function Aeris.Bosses:GetCounterTypes(sBoss)
	if self.CounterCache[sBoss] then return self.CounterCache[sBoss] end

	local tBoss = self.Config.Bosses[sBoss]
	local tPokemon = tBoss and Aeris.Config.Pokemons[tBoss.pokemon]
	if not tPokemon then return {} end

	local tCounters = {}
	for sType in SortedPairs(Aeris.Config.PokemonTypes) do
		if Aeris.Fight:GetTypeEffectiveness(sType, tPokemon.type) > 1 then
			tCounters[#tCounters + 1] = sType
		end
	end

	self.CounterCache[sBoss] = tCounters

	return tCounters
end

function Aeris.Bosses:GetCounterNames(sBoss)
	local tNames = {}
	for _, sType in ipairs(self:GetCounterTypes(sBoss)) do
		local tType = Aeris.Config.PokemonTypes[sType]
		tNames[#tNames + 1] = tType and tType.name or sType
	end

	return tNames
end

function Aeris.Bosses:IsCounter(pPlayer, sBoss)
	local tPokemon = pPlayer.GetCharacterPokemon and pPlayer:GetCharacterPokemon()
	if not tPokemon then return false end

	local tCounters = self:GetCounterTypes(sBoss)
	for _, sType in ipairs(toList(tPokemon.type)) do
		if table.HasValue(tCounters, sType) then return true end
	end

	return false
end

