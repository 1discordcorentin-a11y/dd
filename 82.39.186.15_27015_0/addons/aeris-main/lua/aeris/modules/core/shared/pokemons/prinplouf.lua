-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/prinplouf.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "prinplouf"
POKEMON.name = "Prinplouf"
POKEMON.model = "models/aeris/pokemon/prinplouf/prinplouf.mdl"
POKEMON.description = "La fierté du Prinplouf est si grande qu’il lui est impossible de vivre en groupe."
POKEMON.tall = 0.8
POKEMON.weight = 23.0
POKEMON.hp = 132
POKEMON.type = "water"
POKEMON.species = "Pokémon Pingouin"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["fire"] = true,
    ["ice"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

