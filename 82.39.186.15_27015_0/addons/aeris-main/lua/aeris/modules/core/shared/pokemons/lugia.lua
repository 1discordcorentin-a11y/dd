-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lugia.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lugia"
POKEMON.name = "Lugia"
POKEMON.model = "models/aeris/pokemon/lugia/lugia.mdl"
POKEMON.description = "Il dort dans une faille des grands fonds. Ses battements d’ailes génèrent une tempête de 40 jours."
POKEMON.tall = 5.2
POKEMON.weight = 216.0
POKEMON.hp = 153
POKEMON.type = {"psychic", "air"}
POKEMON.species = "Pokémon Plongeon"
POKEMON.defenses = {
    ["ice"] = false,
    ["ghost"] = false,
    ["electrik"] = false,
    ["dark"] = false,
    ["ground"] = true,
    ["plant"] = true,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

