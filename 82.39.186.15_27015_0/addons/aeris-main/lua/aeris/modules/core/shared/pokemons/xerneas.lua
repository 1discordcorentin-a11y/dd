-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/xerneas.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "xerneas"
POKEMON.name = "Xerneas"
POKEMON.model = "models/aeris/pokemon/xerneas/xerneas.mdl"
POKEMON.description = "On dit que ce Pokémon immortel peut offrir ses forces vitales. Il a été ranimé après avoir passé 1 000 ans endormi sous la forme d’un arbre."
POKEMON.tall = 3.0
POKEMON.weight = 215.0
POKEMON.hp = 163
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Existence"
POKEMON.defenses = {
    ["poison"] = false,
    ["steel"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

