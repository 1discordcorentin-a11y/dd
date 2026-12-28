-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kaimorse.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kaimorse"
POKEMON.name = "Kaimorse"
POKEMON.model = "models/aeris/pokemon/kaimorse/kaimorse.mdl"
POKEMON.description = "Il brise la glace avec ses grosses défenses. Sa graisse le protège du froid, mais aussi des attaques."
POKEMON.tall = 1.4
POKEMON.weight = 150.6
POKEMON.hp = 155
POKEMON.type = {"ice", "water"}
POKEMON.species = "Pokémon Brise Glace"
POKEMON.defenses = {
    ["fight"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

