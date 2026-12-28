-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/magneton.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "magneton"
POKEMON.name = "Magnéton"
POKEMON.model = "models/aeris/pokemon/magneton/magneton.mdl"
POKEMON.description = "Des groupes apparaissent si des taches solaires couvrent le soleil. Ils brouillent les télévisions."
POKEMON.tall = 1.0
POKEMON.weight = 60.0
POKEMON.hp = 125
POKEMON.type = {"electrik", "steel"}
POKEMON.species = "Pokémon Magnétique"
POKEMON.defenses = {
    ["fire"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["air"] = true,
    ["ice"] = true,
    ["neutral"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

