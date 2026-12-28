-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/demolosse.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "demolosse"
POKEMON.name = "Démolosse"
POKEMON.model = "models/aeris/pokemon/demolosse/demolosse.mdl"
POKEMON.description = "En colère, il crache des flammes contenant une toxine qui peut causer des dégâts irréversibles."
POKEMON.tall = 1.4
POKEMON.weight = 35.0
POKEMON.hp = 138
POKEMON.type = {"dark", "fire"}
POKEMON.species = "Pokémon Sombre"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["psychic"] = true,
    ["ghost"] = true,
    ["dark"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

