-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/coxyclaque.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "coxyclaque"
POKEMON.name = "Coxyclaque"
POKEMON.model = "models/aeris/pokemon/coxyclaque/coxyclaque.mdl"
POKEMON.description = "Il tire sa force de la lumière des étoiles. Plus il y en a et plus ses motifs dorsaux sont grands."
POKEMON.tall = 1.4
POKEMON.weight = 35.6
POKEMON.hp = 128
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon 5 Étoiles"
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

