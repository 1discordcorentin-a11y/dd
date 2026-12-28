-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/regirock.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "regirock"
POKEMON.name = "Regirock"
POKEMON.model = "models/aeris/pokemon/regirock/regirock.mdl"
POKEMON.description = "Tout son corps est fait de roche. S’il s’ébrèche au combat, il utilise des pierres pour le réparer."
POKEMON.tall = 1.7
POKEMON.weight = 230.0
POKEMON.hp = 140
POKEMON.type = "rock"
POKEMON.species = "Pokémon Pic Rocheux"
POKEMON.defenses = {
    ["steel"] = false,
    ["ground"] = false,
    ["fight"] = false,
    ["water"] = false,
    ["air"] = true,
    ["poison"] = true,
    ["fire"] = true,
    ["neutral"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

