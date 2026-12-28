-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ptiravi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ptiravi"
POKEMON.name = "Ptiravi"
POKEMON.model = "models/aeris/pokemon/ptiravi/ptiravi.mdl"
POKEMON.description = "Ce Pokémon ne se sépare jamais de son petit caillou et a tendance à traîner dans les pieds des gens."
POKEMON.tall = 0.6
POKEMON.weight = 24.4
POKEMON.hp = 150
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Maisonjouet"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

