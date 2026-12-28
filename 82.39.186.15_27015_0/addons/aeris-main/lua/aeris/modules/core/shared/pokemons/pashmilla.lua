-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pashmilla.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pashmilla"
POKEMON.name = "Pashmilla"
POKEMON.model = "models/aeris/swsh/pashmilla.mdl"
POKEMON.description = "Leurs poils blancs sont recouverts d’une graisse spéciale qui leur permet d’esquiver facilement les attaques."
POKEMON.tall = 0.5
POKEMON.weight = 7.5
POKEMON.hp = 138
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Écharpe"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

