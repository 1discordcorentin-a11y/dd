-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/couverdure.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "couverdure"
POKEMON.name = "Couverdure"
POKEMON.model = "models/aeris/pokemon/couverdure/couverdure.mdl"
POKEMON.description = "Dans les forêts où il vit, la végétation pousse bien car il transforme les feuilles mortes en engrais."
POKEMON.tall = 0.5
POKEMON.weight = 7.3
POKEMON.hp = 128
POKEMON.type = {"insect", "plant"}
POKEMON.species = "Pokémon Capefeuille"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["fight"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

