-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/donphan.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "donphan"
POKEMON.name = "Donphan"
POKEMON.model = "models/aeris/pokemon/donphan/donphan.mdl"
POKEMON.description = "Il attaque en se roulant en boule pour percuter l’ennemi. Il peut abattre une maison d’un seul coup."
POKEMON.tall = 1.1
POKEMON.weight = 120.0
POKEMON.hp = 145
POKEMON.type = "ground"
POKEMON.species = "Pokémon Armure"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["plant"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

