-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grahyena.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grahyena"
POKEMON.name = "Grahyèna"
POKEMON.model = "models/aeris/pokemon/grahyena/grahyena.mdl"
POKEMON.description = "Les Grahyèna forment des meutes de dix qui excellent au travail de groupe pour capturer leurs proies."
POKEMON.tall = 1.0
POKEMON.weight = 37.0
POKEMON.hp = 135
POKEMON.type = "dark"
POKEMON.species = "Pokémon Morsure"
POKEMON.defenses = {
    ["fight"] = false,
    ["insect"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

