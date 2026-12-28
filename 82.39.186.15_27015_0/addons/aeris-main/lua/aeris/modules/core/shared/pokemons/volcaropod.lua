-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/volcaropod.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "volcaropod"
POKEMON.name = "Volcaropod"
POKEMON.model = "models/aeris/pokemon/volcaropod/volcaropod.mdl"
POKEMON.description = "Sa température corporelle avoisine les 10 000 °C. Des flammes fusent des fissures de sa coquille."
POKEMON.tall = 0.8
POKEMON.weight = 55.0
POKEMON.hp = 130
POKEMON.type = {"fire", "rock"}
POKEMON.species = "Pokémon Lave"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["fairy"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

