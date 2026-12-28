-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/aquali.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "aquali"
POKEMON.name = "Aquali"
POKEMON.model = "models/aeris/swsh/aquali.mdl"
POKEMON.description = "Sa composition moléculaire est proche de celle de l’eau, ce qui lui permet de se liquéfier."
POKEMON.tall = 1.0
POKEMON.weight = 29.0
POKEMON.hp = 165
POKEMON.type = "water"
POKEMON.species = "Pokémon Bulleur"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

