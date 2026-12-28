-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/suicune.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "suicune"
POKEMON.name = "Suicune"
POKEMON.model = "models/aeris/pokemon/suicune/suicune.mdl"
POKEMON.description = "Il parcourt le vaste monde pour purifier les eaux polluées. Il accompagne le vent du nord."
POKEMON.tall = 2.0
POKEMON.weight = 187.0
POKEMON.hp = 150
POKEMON.type = "water"
POKEMON.species = "Pokémon Aurore"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

