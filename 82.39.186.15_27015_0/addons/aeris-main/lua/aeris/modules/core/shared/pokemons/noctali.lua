-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/noctali.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "noctali"
POKEMON.name = "Noctali"
POKEMON.model = "models/aeris/swsh/noctali.mdl"
POKEMON.description = "Quand il s’expose à la lumière de la lune, ses anneaux brillent et il obtient un mystérieux pouvoir."
POKEMON.tall = 1.0
POKEMON.weight = 27.0
POKEMON.hp = 148
POKEMON.type = "dark"
POKEMON.species = "Pokémon Lune"
POKEMON.defenses = {
    ["fight"] = false,
    ["insect"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

