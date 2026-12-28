-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/anorith.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "anorith"
POKEMON.name = "Anorith"
POKEMON.model = "models/aeris/pokemon/anorith/anorith.mdl"
POKEMON.description = "Un ancêtre Pokémon réanimé à partir d’un fossile. Il vivait en mer et chassait avec ses pinces."
POKEMON.tall = 0.7
POKEMON.weight = 12.5
POKEMON.hp = 122
POKEMON.type = {"rock", "insect"}
POKEMON.species = "Pokémon Crustage"
POKEMON.defenses = {
    ["rock"] = false,
    ["water"] = false,
    ["steel"] = false,
    ["poison"] = true,
    ["neutral"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

