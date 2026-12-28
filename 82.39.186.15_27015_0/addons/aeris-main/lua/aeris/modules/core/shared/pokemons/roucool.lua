-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/roucool.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "roucool"
POKEMON.name = "Roucool"
POKEMON.model = "models/aeris/pokemon/roucool/roucool.mdl"
POKEMON.description = "Ce Pokémon docile préfère éviter le combat. Toutefois, il se montre très féroce quand on l’agresse."
POKEMON.tall = 0.3
POKEMON.weight = 1.8
POKEMON.hp = 120
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Minoiseau"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

