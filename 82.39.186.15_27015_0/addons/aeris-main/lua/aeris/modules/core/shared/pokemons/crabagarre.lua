-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crabagarre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crabagarre"
POKEMON.name = "Crabagarre"
POKEMON.model = "models/aeris/pokemon/crabagarre/crabagarre.mdl"
POKEMON.description = "Il protège ses points faibles avec ses pinces en guettant le moment propice pour riposter. Il crache de l’écume lorsqu’il tombe K.O."
POKEMON.tall = 0.6
POKEMON.weight = 7.0
POKEMON.hp = 124
POKEMON.type = "fight"
POKEMON.species = "Pokémon Boxeur"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

