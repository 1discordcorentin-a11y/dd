-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/phanpy.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "phanpy"
POKEMON.name = "Phanpy"
POKEMON.model = "models/aeris/pokemon/phanpy/phanpy.mdl"
POKEMON.description = "Il est fort malgré son aspect ramassé. Il n’a aucun mal à porter un humain adulte sur son dos."
POKEMON.tall = 0.5
POKEMON.weight = 33.5
POKEMON.hp = 145
POKEMON.type = "ground"
POKEMON.species = "Pokémon Long-Nez"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["plant"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

