-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/flambusard.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "flambusard"
POKEMON.name = "Flambusard"
POKEMON.model = "models/aeris/pokemon/flambusard/flambusard.mdl"
POKEMON.description = "Exalté par un combat sans merci, il s’envole en semant dans son sillage les escarbilles du feu qui couve dans son plumage."
POKEMON.tall = 1.2
POKEMON.weight = 24.5
POKEMON.hp = 139
POKEMON.type = {"fire", "air"}
POKEMON.species = "Pokémon Fournaise"
POKEMON.defenses = {
    ["water"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

