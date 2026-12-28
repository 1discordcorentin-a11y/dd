-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nidorino.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nidorino"
POKEMON.name = "Nidorino"
POKEMON.model = "models/aeris/pokemon/nidorino/nidorino.mdl"
POKEMON.description = "D’un tempérament violent, il empale l’ennemi sur sa corne qui distille un poison puissant."
POKEMON.tall = 0.9
POKEMON.weight = 19.5
POKEMON.hp = 130
POKEMON.type = "poison"
POKEMON.species = "Pokémon Vénépic"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

