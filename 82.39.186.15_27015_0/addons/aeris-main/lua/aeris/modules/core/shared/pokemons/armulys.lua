-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/armulys.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "armulys"
POKEMON.name = "Armulys"
POKEMON.model = "models/aeris/pokemon/armulys/armulys.mdl"
POKEMON.description = "Il attend d’évoluer dans son cocon de soie accroché aux branches et se nourrit d’eau de pluie."
POKEMON.tall = 0.6
POKEMON.weight = 10.0
POKEMON.hp = 125
POKEMON.type = "insect"
POKEMON.species = "Pokémon Cocon"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

