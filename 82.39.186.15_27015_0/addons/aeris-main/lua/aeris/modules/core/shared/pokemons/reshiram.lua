-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/reshiram.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "reshiram"
POKEMON.name = "Reshiram"
POKEMON.model = "models/aeris/swsh/reshiram.mdl"
POKEMON.description = "Un Pokémon mythique. Il projette de sa queue un tourbillon de flammes capable de tout emporter."
POKEMON.tall = 3.2
POKEMON.weight = 330.0
POKEMON.hp = 150
POKEMON.type = {"dragon", "fire"}
POKEMON.species = "Pokémon Blanc Réel"
POKEMON.defenses = {
    ["dragon"] = false,
    ["rock"] = false,
    ["ground"] = false,
    ["insect"] = true,
    ["plant"] = true,
    ["electrik"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

