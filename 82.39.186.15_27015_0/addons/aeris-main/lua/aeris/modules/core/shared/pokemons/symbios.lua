-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/symbios.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "symbios"
POKEMON.name = "Symbios"
POKEMON.model = "models/aeris/swsh/symbios.mdl"
POKEMON.description = "Quand ils se tiennent par la main, leurs cerveaux forment un réseau qui démultiplie leurs pouvoirs psychiques."
POKEMON.tall = 1.0
POKEMON.weight = 20.1
POKEMON.hp = 155
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Multiplié"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

