-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zorua.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zorua"
POKEMON.name = "Zorua"
POKEMON.model = "models/aeris/pokemon/zorua/zorua.mdl"
POKEMON.description = "Il a le pouvoir de prendre l’apparence des autres. On dit qu’il se transforme souvent en petit enfant silencieux."
POKEMON.tall = 0.7
POKEMON.weight = 12.5
POKEMON.hp = 120
POKEMON.type = "dark"
POKEMON.species = "Pokémon Sombrenard"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["ghost"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

