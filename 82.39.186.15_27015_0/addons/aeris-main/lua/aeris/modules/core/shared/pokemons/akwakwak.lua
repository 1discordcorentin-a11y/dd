-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/akwakwak.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "akwakwak"
POKEMON.name = "Akwakwak"
POKEMON.model = "models/aeris/pokemon/akwakwak/akwakwak.mdl"
POKEMON.description = "Ses membres palmés et son corps parfaitement adapté font de lui un nageur exceptionnel."
POKEMON.tall = 1.7
POKEMON.weight = 76.6
POKEMON.hp = 140
POKEMON.type = "water"
POKEMON.species = "Pokémon Canard"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

