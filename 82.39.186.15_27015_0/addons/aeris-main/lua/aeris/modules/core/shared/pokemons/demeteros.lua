-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/demeteros.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "demeteros"
POKEMON.name = "Démétéros"
POKEMON.model = "models/aeris/pokemon/demeteros/demeteros.mdl"
POKEMON.description = "Il fait fructifier les cultures partout où il passe, c’est pourquoi on l’appelle “le dieu des moissons”."
POKEMON.tall = 1.5
POKEMON.weight = 68.0
POKEMON.hp = 144
POKEMON.type = {"ground", "air"}
POKEMON.species = "Pokémon Fertilité"
POKEMON.defenses = {
    ["water"] = false,
    ["ice"] = false,
    ["ground"] = true,
    ["electrik"] = true,
    ["poison"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

