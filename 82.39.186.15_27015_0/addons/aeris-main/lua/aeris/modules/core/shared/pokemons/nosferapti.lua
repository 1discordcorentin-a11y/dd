-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nosferapti.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nosferapti"
POKEMON.name = "Nosferapti"
POKEMON.model = "models/aeris/pokemon/nosferapti/nosferapti.mdl"
POKEMON.description = "Dépourvu d’yeux, il se repère dans l’espace grâce aux ultrasons qu’il émet avec sa bouche."
POKEMON.tall = 0.8
POKEMON.weight = 7.5
POKEMON.hp = 120
POKEMON.type = {"poison", "air"}
POKEMON.species = "Pokémon Chovsouris"
POKEMON.defenses = {
    ["ice"] = false,
    ["psychic"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

