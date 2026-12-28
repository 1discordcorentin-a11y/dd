-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/apitrini.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "apitrini"
POKEMON.name = "Apitrini"
POKEMON.model = "models/aeris/swsh/apitrini.mdl"
POKEMON.description = "Ce trio inséparable depuis la naissance récolte du miel pour satisfaire Apireine."
POKEMON.tall = 0.3
POKEMON.weight = 5.5
POKEMON.hp = 115
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon Miniabeille"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

