-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/monorpale.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "monorpale"
POKEMON.name = "Monorpale"
POKEMON.model = "models/aeris/swsh/monorpale.mdl"
POKEMON.description = "Ce Pokémon naît quand l’âme d’un défunt prend possession d’une épée ancienne. Il s’accroche aux humains pour absorber leur énergie vitale."
POKEMON.tall = 0.8
POKEMON.weight = 2.0
POKEMON.hp = 122
POKEMON.type = {"steel", "ghost"}
POKEMON.species = "Pokémon Glaive"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

