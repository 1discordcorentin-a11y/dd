-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mammochon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mammochon"
POKEMON.name = "Mammochon"
POKEMON.model = "models/aeris/swsh/mammochon.mdl"
POKEMON.description = "On a libéré un spécimen de sa prison glacée au bout de 10 000 ans. Il n’en revenait pas."
POKEMON.tall = 2.5
POKEMON.weight = 291.0
POKEMON.hp = 155
POKEMON.type = {"ice", "ground"}
POKEMON.species = "Pokémon Deudéfenses"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["fire"] = false,
    ["steel"] = false,
    ["electrik"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

