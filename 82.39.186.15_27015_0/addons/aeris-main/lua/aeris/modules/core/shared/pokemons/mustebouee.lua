-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mustebouee.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mustebouee"
POKEMON.name = "Mustébouée"
POKEMON.model = "models/aeris/pokemon/mustebouee/mustebouee.mdl"
POKEMON.description = "Il utilise ses deux queues comme une hélice pour se propulser sous l’eau et trancher les algues."
POKEMON.tall = 0.7
POKEMON.weight = 29.5
POKEMON.hp = 128
POKEMON.type = "water"
POKEMON.species = "Pokémon Aquabelette"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

