-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kecleon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kecleon"
POKEMON.name = "Kecleon"
POKEMON.model = "models/aeris/pokemon/kecleon/kecleon.mdl"
POKEMON.description = "Il change de couleur à volonté, mais le motif en zigzag qui orne son ventre reste le même."
POKEMON.tall = 1.0
POKEMON.weight = 22.0
POKEMON.hp = 130
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Multicolor"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

