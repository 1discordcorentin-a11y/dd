-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/flotoutan.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "flotoutan"
POKEMON.name = "Flotoutan"
POKEMON.model = "models/aeris/pokemon/flotoutan/flotoutan.mdl"
POKEMON.description = "Il stocke de l’eau dans les mèches de sa tête. Quand il est à sec, il se ravitaille en aspirant de l’eau par la queue."
POKEMON.tall = 1.0
POKEMON.weight = 29.0
POKEMON.hp = 138
POKEMON.type = "water"
POKEMON.species = "Pokémon Drainage"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

