-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kabuto.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kabuto"
POKEMON.name = "Kabuto"
POKEMON.model = "models/aeris/pokemon/kabuto/kabuto.mdl"
POKEMON.description = "On pense qu’il peuplait les plages il y a 300 millions d’années. Il est protégé par une coquille robuste."
POKEMON.tall = 0.5
POKEMON.weight = 11.5
POKEMON.hp = 115
POKEMON.type = {"rock", "water"}
POKEMON.species = "Pokémon Carapace"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["air"] = true,
    ["ice"] = true,
    ["neutral"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

