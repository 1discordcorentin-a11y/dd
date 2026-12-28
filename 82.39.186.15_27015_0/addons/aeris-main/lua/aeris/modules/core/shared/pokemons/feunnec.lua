-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/feunnec.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "feunnec"
POKEMON.name = "Feunnec"
POKEMON.model = "models/aeris/pokemon/feunnec/feunnec.mdl"
POKEMON.description = "En cas de coup de fatigue, il grignote des rameaux pour recharger ses batteries. Ses oreilles dégagent une chaleur qui dépasse les 200 °C."
POKEMON.tall = 0.4
POKEMON.weight = 9.4
POKEMON.hp = 120
POKEMON.type = "fire"
POKEMON.species = "Pokémon Renard"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

