-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/scrutella.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "scrutella"
POKEMON.name = "Scrutella"
POKEMON.model = "models/aeris/swsh/scrutella.mdl"
POKEMON.description = "Concentre des pouvoirs psychiques dans ses antennes semblables à des rubans, et regarde fixement... mais quoi?"
POKEMON.tall = 0.4
POKEMON.weight = 5.8
POKEMON.hp = 122
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Dévisageur"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

