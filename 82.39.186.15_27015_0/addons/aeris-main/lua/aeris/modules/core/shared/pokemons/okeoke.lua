-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/okeoke.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "okeoke"
POKEMON.name = "Okéoké"
POKEMON.model = "models/aeris/swsh/okeoke.mdl"
POKEMON.description = "Il se muscle en bousculant ses semblables lors de mêlées. Il raffole des fruits sucrés."
POKEMON.tall = 0.6
POKEMON.weight = 14.0
POKEMON.hp = 148
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Ravi"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

