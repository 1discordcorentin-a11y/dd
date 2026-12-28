-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/groret.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "groret"
POKEMON.name = "Groret"
POKEMON.model = "models/aeris/pokemon/groret/groret.mdl"
POKEMON.description = "Les perles noires amplifient ses pouvoirs psy. Sa danse étrange lui permet de contrôler ses ennemis."
POKEMON.tall = 0.9
POKEMON.weight = 71.5
POKEMON.hp = 140
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Magouilleur"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

