-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cochignon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cochignon"
POKEMON.name = "Cochignon"
POKEMON.model = "models/aeris/swsh/cochignon.mdl"
POKEMON.description = "Il est protégé du froid mordant par son épais manteau de fourrure. Ses cornes sont formées de glace."
POKEMON.tall = 1.1
POKEMON.weight = 55.8
POKEMON.hp = 150
POKEMON.type = {"ice", "ground"}
POKEMON.species = "Pokémon Porc"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["fire"] = false,
    ["steel"] = false,
    ["electrik"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

