-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/noeunoeuf.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "noeunoeuf"
POKEMON.name = "Noeunoeuf"
POKEMON.model = "models/aeris/pokemon/noeunoeuf/noeunoeuf.mdl"
POKEMON.description = "Ces six œufs communiquent par télépathie. Ils peuvent se réunir rapidement si on les sépare."
POKEMON.tall = 0.4
POKEMON.weight = 2.5
POKEMON.hp = 130
POKEMON.type = {"plant", "psychic"}
POKEMON.species = "Pokémon Œuf"
POKEMON.defenses = {
    ["poison"] = false,
    ["dark"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

