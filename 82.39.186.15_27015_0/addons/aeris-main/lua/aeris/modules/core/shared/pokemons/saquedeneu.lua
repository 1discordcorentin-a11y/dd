-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/saquedeneu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "saquedeneu"
POKEMON.name = "Saquedeneu"
POKEMON.model = "models/aeris/pokemon/saquedeneu/saquedeneu.mdl"
POKEMON.description = "Il se cache derrière des lianes bleues recouvertes d’un fin duvet. Il est chatouilleux."
POKEMON.tall = 1.0
POKEMON.weight = 35.0
POKEMON.hp = 132
POKEMON.type = "plant"
POKEMON.species = "Pokémon Vigne"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

