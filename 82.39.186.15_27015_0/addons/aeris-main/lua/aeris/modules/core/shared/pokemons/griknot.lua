-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/griknot.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "griknot"
POKEMON.name = "Griknot"
POKEMON.model = "models/aeris/pokemon/griknot/griknot.mdl"
POKEMON.description = "Malgré sa maladresse, son énorme gueule lui permet de lancer des attaques puissantes."
POKEMON.tall = 0.7
POKEMON.weight = 20.5
POKEMON.hp = 129
POKEMON.type = {"dragon", "ground"}
POKEMON.species = "Pokémon Terrequin"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["fire"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

