-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/minidraco.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "minidraco"
POKEMON.name = "Minidraco"
POKEMON.model = "models/aeris/pokemon/minidraco/minidraco.mdl"
POKEMON.description = "On l’appelle “Pokémon mirage” en raison de sa rareté. On a découvert sa mue."
POKEMON.tall = 1.8
POKEMON.weight = 3.3
POKEMON.hp = 120
POKEMON.type = "dragon"
POKEMON.species = "Pokémon Dragon"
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

