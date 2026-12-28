-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/trepassable.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "trepassable"
POKEMON.name = "Trépassable"
POKEMON.model = "models/aeris/pokemon/trepassable/trepassable.mdl"
POKEMON.description = "Il a possédé un humain pour que ce dernier le remodèle en château de sable, décuplant au passage ses pouvoirs de malédiction."
POKEMON.tall = 1.3
POKEMON.weight = 250.0
POKEMON.hp = 142
POKEMON.type = {"ghost", "ground"}
POKEMON.species = "Pokémon Châtod’Sable"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["water"] = false,
    ["plant"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["electrik"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

