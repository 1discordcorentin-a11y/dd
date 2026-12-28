-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pijako.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pijako"
POKEMON.name = "Pijako"
POKEMON.model = "models/aeris/pokemon/pijako/pijako.mdl"
POKEMON.description = "Sa langue comparable à celle de l’homme lui permet d’imiter habilement le langage humain."
POKEMON.tall = 0.5
POKEMON.weight = 1.9
POKEMON.hp = 138
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Note Musique"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

