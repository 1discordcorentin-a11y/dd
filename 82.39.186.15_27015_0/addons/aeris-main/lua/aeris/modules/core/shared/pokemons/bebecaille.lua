-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bebecaille.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bebecaille"
POKEMON.name = "Bébécaille"
POKEMON.model = "models/aeris/swsh/bebecaille.mdl"
POKEMON.description = "Il communique ses sentiments en frottant ses écailles. Les montagnes peuplées de Bébécaille bruissent d’un écho métallique."
POKEMON.tall = 0.6
POKEMON.weight = 29.7
POKEMON.hp = 122
POKEMON.type = "dragon"
POKEMON.species = "Pokémon Écailles"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["fire"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

