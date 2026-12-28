-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sorbebe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sorbebe"
POKEMON.name = "Sorbébé"
POKEMON.model = "models/aeris/swsh/sorbebe.mdl"
POKEMON.description = "Il exhale une haleine à -50 °C. Il fabrique des cristaux de neige et fait neiger autour de lui."
POKEMON.tall = 0.4
POKEMON.weight = 5.7
POKEMON.hp = 118
POKEMON.type = "ice"
POKEMON.species = "Pokémon Poudreuse"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

