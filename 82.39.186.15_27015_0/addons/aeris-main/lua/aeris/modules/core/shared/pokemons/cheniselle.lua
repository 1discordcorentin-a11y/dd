-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cheniselle.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cheniselle"
POKEMON.name = "Cheniselle"
POKEMON.model = "models/aeris/pokemon/cheniselle/cheniselle.mdl"
POKEMON.description = "À l’évolution, son corps absorbe les matériaux à proximité et peut ainsi présenter divers aspects."
POKEMON.tall = 0.5
POKEMON.weight = 6.5
POKEMON.hp = 130
POKEMON.type = {"insect", "plant"}
POKEMON.species = "Pokémon Ver Caché"
POKEMON.defenses = {
    ["air"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["poison"] = false,
    ["electrik"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

