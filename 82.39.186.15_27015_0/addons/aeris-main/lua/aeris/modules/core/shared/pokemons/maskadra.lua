-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/maskadra.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "maskadra"
POKEMON.name = "Maskadra"
POKEMON.model = "models/aeris/pokemon/maskadra/maskadra.mdl"
POKEMON.description = "Des motifs en forme d’yeux ornent ses antennes. Ses 4 ailes l’aident à voler dans toutes les directions."
POKEMON.tall = 0.8
POKEMON.weight = 3.6
POKEMON.hp = 135
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon Boule Œil"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

