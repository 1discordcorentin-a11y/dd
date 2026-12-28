-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/evoli.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "evoli"
POKEMON.name = "Évoli"
POKEMON.model = "models/aeris/swsh/evoli.mdl"
POKEMON.description = "Son ADN particulier lui permet de s’adapter très rapidement à son environnement."
POKEMON.tall = 0.3
POKEMON.weight = 6.5
POKEMON.hp = 128
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Évolutif"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

