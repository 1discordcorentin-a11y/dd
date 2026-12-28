-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/florges.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "florges"
POKEMON.name = "Florges"
POKEMON.model = "models/aeris/pokemon/florges/florges.mdl"
POKEMON.description = "Les jardins fleuris sont son territoire. Il se baigne dans l’énergie dégagée par les plantes en fleurs pour l’absorber."
POKEMON.tall = 1.1
POKEMON.weight = 10.0
POKEMON.hp = 139
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Jardin"
POKEMON.defenses = {
    ["poison"] = false,
    ["steel"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

