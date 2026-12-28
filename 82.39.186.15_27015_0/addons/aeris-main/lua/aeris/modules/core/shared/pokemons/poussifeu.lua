-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/poussifeu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "poussifeu"
POKEMON.name = "Poussifeu"
POKEMON.model = "models/aeris/pokemon/poussifeu/poussifeu.mdl"
POKEMON.description = "Ses câlins réchauffent car il renferme une fournaise. Il envoie des boules de feu à 1 000 °C."
POKEMON.tall = 0.4
POKEMON.weight = 2.5
POKEMON.hp = 122
POKEMON.type = "fire"
POKEMON.species = "Pokémon Poussin"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

