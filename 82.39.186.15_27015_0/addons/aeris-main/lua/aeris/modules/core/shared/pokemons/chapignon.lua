-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chapignon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chapignon"
POKEMON.name = "Chapignon"
POKEMON.model = "models/aeris/pokemon/chapignon/chapignon.mdl"
POKEMON.description = "Ses petits bras s’étendent quand il donne un coup de poing. Son talent égale celui d’un boxeur pro."
POKEMON.tall = 1.2
POKEMON.weight = 39.2
POKEMON.hp = 130
POKEMON.type = {"plant", "fight"}
POKEMON.species = "Pokémon Champignon"
POKEMON.defenses = {
    ["poison"] = false,
    ["psychic"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["dark"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

