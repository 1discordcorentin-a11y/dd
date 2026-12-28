-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chenipotte.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chenipotte"
POKEMON.name = "Chenipotte"
POKEMON.model = "models/aeris/pokemon/chenipotte/chenipotte.mdl"
POKEMON.description = "Cible favorite des Pokémon Oiseaux, il tente de se protéger avec ses épines venimeuses."
POKEMON.tall = 0.3
POKEMON.weight = 3.6
POKEMON.hp = 122
POKEMON.type = "insect"
POKEMON.species = "Pokémon Ver"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

