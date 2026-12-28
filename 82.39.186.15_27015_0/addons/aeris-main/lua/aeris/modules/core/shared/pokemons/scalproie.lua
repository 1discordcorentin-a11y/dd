-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/scalproie.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "scalproie"
POKEMON.name = "Scalproie"
POKEMON.model = "models/aeris/swsh/scalproie.mdl"
POKEMON.description = "Ils dirigent les groupes de Scalpion. Ils se battent pour la suprématie sur le groupe, et les perdants en sont exclus."
POKEMON.tall = 1.6
POKEMON.weight = 70.0
POKEMON.hp = 132
POKEMON.type = {"dark", "steel"}
POKEMON.species = "Pokémon Tranchant"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["psychic"] = true,
    ["neutral"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

