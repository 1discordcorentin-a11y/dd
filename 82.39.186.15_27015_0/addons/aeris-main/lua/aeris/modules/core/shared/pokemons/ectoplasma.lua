-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ectoplasma.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ectoplasma"
POKEMON.name = "Ectoplasma"
POKEMON.model = "models/aeris/swsh/ectoplasma.mdl"
POKEMON.description = "Si vous croisez un regard inquiétant qui perce la nuit, c’est sûrement un Ectoplasma."
POKEMON.tall = 1.5
POKEMON.weight = 40.5
POKEMON.hp = 130
POKEMON.type = {"ghost", "poison"}
POKEMON.species = "Pokémon Ombre"
POKEMON.defenses = {
    ["ground"] = false,
    ["psychic"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["plant"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

