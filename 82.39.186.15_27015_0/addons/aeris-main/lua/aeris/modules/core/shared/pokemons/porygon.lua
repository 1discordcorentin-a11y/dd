-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/porygon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "porygon"
POKEMON.name = "Porygon"
POKEMON.model = "models/aeris/pokemon/porygon/porygon.mdl"
POKEMON.description = "Ce Pokémon créé par des scientifiques peut arpenter librement le cyberespace."
POKEMON.tall = 0.8
POKEMON.weight = 36.5
POKEMON.hp = 132
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Virtuel"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

