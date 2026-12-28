-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zekrom.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zekrom"
POKEMON.name = "Zekrom"
POKEMON.model = "models/aeris/swsh/zekrom.mdl"
POKEMON.description = "Sa queue produit de l’électricité. Il dissimule son corps dans un nuage électrique et plane dans le ciel d’Unys."
POKEMON.tall = 2.9
POKEMON.weight = 345.0
POKEMON.hp = 150
POKEMON.type = {"dragon", "electrik"}
POKEMON.species = "Pokémon Noir Idéal"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["ground"] = false,
    ["air"] = true,
    ["steel"] = true,
    ["electrik"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

