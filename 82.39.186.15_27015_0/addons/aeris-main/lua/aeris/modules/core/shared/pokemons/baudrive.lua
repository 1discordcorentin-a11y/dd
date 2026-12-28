-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/baudrive.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "baudrive"
POKEMON.name = "Baudrive"
POKEMON.model = "models/aeris/swsh/baudrive.mdl"
POKEMON.description = "Sa façon de flotter sans but au gré du vent lui a valu le surnom de “bouée des esprits égarés”."
POKEMON.tall = 0.4
POKEMON.weight = 1.2
POKEMON.hp = 145
POKEMON.type = {"ghost", "air"}
POKEMON.species = "Pokémon Bouboule"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

