-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/scorplane.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "scorplane"
POKEMON.name = "Scorplane"
POKEMON.model = "models/aeris/pokemon/scorplane/scorplane.mdl"
POKEMON.description = "Il fend l’air et fond sur sa proie pour s’agripper à son visage et la frapper avec son dard."
POKEMON.tall = 1.1
POKEMON.weight = 64.8
POKEMON.hp = 132
POKEMON.type = {"ground", "air"}
POKEMON.species = "Pokémon Scorpivol"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["ground"] = true,
    ["electrik"] = true,
    ["fight"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

