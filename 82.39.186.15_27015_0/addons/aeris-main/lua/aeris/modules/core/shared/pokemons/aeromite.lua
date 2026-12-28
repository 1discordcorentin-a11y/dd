-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/aeromite.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "aeromite"
POKEMON.name = "Aéromite"
POKEMON.model = "models/aeris/pokemon/aeromite/aeromite.mdl"
POKEMON.description = "Il répand ses écailles poudreuses en battant des ailes. Elles sont toxiques au toucher."
POKEMON.tall = 1.5
POKEMON.weight = 12.5
POKEMON.hp = 135
POKEMON.type = {"insect", "poison"}
POKEMON.species = "Pokémon Papipoison"
POKEMON.defenses = {
    ["air"] = false,
    ["rock"] = false,
    ["fire"] = false,
    ["psychic"] = false,
    ["poison"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

