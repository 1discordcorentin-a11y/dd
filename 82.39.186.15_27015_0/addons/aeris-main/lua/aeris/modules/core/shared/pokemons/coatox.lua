-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/coatox.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "coatox"
POKEMON.name = "Coatox"
POKEMON.model = "models/aeris/swsh/coatox.mdl"
POKEMON.description = "Quand il coasse, le poison stocké sous sa gorge est secoué, le rendant ainsi plus efficace."
POKEMON.tall = 1.3
POKEMON.weight = 44.4
POKEMON.hp = 142
POKEMON.type = {"poison", "fight"}
POKEMON.species = "Pokémon Toxique"
POKEMON.defenses = {
    ["air"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

