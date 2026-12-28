-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nidoking.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nidoking"
POKEMON.name = "Nidoking"
POKEMON.model = "models/aeris/pokemon/nidoking/nidoking.mdl"
POKEMON.description = "Un coup de sa puissante queue peut briser un poteau téléphonique comme une allumette."
POKEMON.tall = 1.4
POKEMON.weight = 62.0
POKEMON.hp = 140
POKEMON.type = {"poison", "ground"}
POKEMON.species = "Pokémon Perceur"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

