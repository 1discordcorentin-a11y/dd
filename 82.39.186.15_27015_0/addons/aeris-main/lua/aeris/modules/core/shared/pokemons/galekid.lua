-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/galekid.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "galekid"
POKEMON.name = "Galekid"
POKEMON.model = "models/aeris/pokemon/galekid/galekid.mdl"
POKEMON.description = "Il vit habituellement au cœur des montagnes. Affamé, il dévore parfois des rails et des voitures."
POKEMON.tall = 0.4
POKEMON.weight = 60.0
POKEMON.hp = 125
POKEMON.type = {"steel", "rock"}
POKEMON.species = "Pokémon Armurfer"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

