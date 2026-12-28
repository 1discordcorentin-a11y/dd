-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nucleos.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nucleos"
POKEMON.name = "Nucléos"
POKEMON.model = "models/aeris/swsh/nucleos.mdl"
POKEMON.description = "Ils repoussent leurs assaillants avec leurs pouvoirs psychiques et communiquent entre eux par télépathie."
POKEMON.tall = 0.3
POKEMON.weight = 1.0
POKEMON.hp = 122
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Cellule"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

