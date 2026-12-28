-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/coquiperl.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "coquiperl"
POKEMON.name = "Coquiperl"
POKEMON.model = "models/aeris/pokemon/coquiperl/coquiperl.mdl"
POKEMON.description = "Il ne produit qu’une perle durant son existence. On raconte qu’elle amplifie les pouvoirs psychiques."
POKEMON.tall = 0.4
POKEMON.weight = 52.5
POKEMON.hp = 118
POKEMON.type = "water"
POKEMON.species = "Pokémon Bivalve"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

