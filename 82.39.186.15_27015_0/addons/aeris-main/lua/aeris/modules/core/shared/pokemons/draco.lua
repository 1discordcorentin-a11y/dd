-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/draco.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "draco"
POKEMON.name = "Draco"
POKEMON.model = "models/aeris/pokemon/draco/draco.mdl"
POKEMON.description = "La météo change brusquement quand il est entouré d’une aura. On dit qu’il peuple les mers et les lacs."
POKEMON.tall = 4.0
POKEMON.weight = 16.5
POKEMON.hp = 130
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

