-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/spiritomb.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "spiritomb"
POKEMON.name = "Spiritomb"
POKEMON.model = "models/aeris/pokemon/spiritomb/spiritomb.mdl"
POKEMON.description = "Son mauvais comportement lui a valu d’être enchaîné à une Clé de Voûte par un mystérieux sortilège."
POKEMON.tall = 1.0
POKEMON.weight = 108.0
POKEMON.hp = 125
POKEMON.type = {"ghost", "dark"}
POKEMON.species = "Pokémon Interdit"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

