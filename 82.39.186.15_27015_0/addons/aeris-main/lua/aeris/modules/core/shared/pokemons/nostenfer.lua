-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nostenfer.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nostenfer"
POKEMON.name = "Nostenfer"
POKEMON.model = "models/aeris/pokemon/nostenfer/nostenfer.mdl"
POKEMON.description = "La transformation de ses pattes en ailes a certes amélioré sa capacité à voler, mais pas à marcher."
POKEMON.tall = 1.8
POKEMON.weight = 75.0
POKEMON.hp = 142
POKEMON.type = {"poison", "air"}
POKEMON.species = "Pokémon Chovsouris"
POKEMON.defenses = {
    ["ice"] = false,
    ["psychic"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

