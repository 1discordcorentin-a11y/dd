-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sylveroy.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sylveroy"
POKEMON.name = "Sylveroy"
POKEMON.model = "models/aeris/pokemon/sylveroy/sylveroy.mdl"
POKEMON.description = "Doté de pouvoirs de guérison et d’abondance, ce Pokémon miséricordieux régnait sur Galar il y a fort longtemps."
POKEMON.tall = 1.1
POKEMON.weight = 7.7
POKEMON.hp = 150
POKEMON.type = {"psychic", "plant"}
POKEMON.species = "Pokémon Roi"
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

