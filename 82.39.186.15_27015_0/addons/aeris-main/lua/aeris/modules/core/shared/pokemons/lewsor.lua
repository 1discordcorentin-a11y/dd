-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lewsor.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lewsor"
POKEMON.name = "Lewsor"
POKEMON.model = "models/aeris/swsh/lewsor.mdl"
POKEMON.description = "Avec son puissant pouvoir psychique, il peut compresser le cerveau de ses ennemis et déclencher des migraines."
POKEMON.tall = 0.5
POKEMON.weight = 9.0
POKEMON.hp = 128
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Cerveau"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

