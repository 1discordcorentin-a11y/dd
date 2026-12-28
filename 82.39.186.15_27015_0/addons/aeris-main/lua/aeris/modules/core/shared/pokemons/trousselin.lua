-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/trousselin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "trousselin"
POKEMON.name = "Trousselin"
POKEMON.model = "models/aeris/pokemon/trousselin/trousselin.mdl"
POKEMON.description = "Ce Pokémon collectionne les clés qu’il agite devant ses ennemis pour les intimider."
POKEMON.tall = 0.2
POKEMON.weight = 3.0
POKEMON.hp = 128
POKEMON.type = {"steel", "fairy"}
POKEMON.species = "Pokémon Trousseau"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["dragon"] = true,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

