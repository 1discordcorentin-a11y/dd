-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/malosse.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "malosse"
POKEMON.name = "Malosse"
POKEMON.model = "models/aeris/pokemon/malosse/malosse.mdl"
POKEMON.description = "Il est assez évolué pour chasser en meute et communiquer par des séries de cris modulés."
POKEMON.tall = 0.6
POKEMON.weight = 10.8
POKEMON.hp = 122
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

