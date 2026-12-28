-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rubombelle.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rubombelle"
POKEMON.name = "Rubombelle"
POKEMON.model = "models/aeris/swsh/rubombelle.mdl"
POKEMON.description = "Il confectionne de petites boules de pollen de diverses natures, certaines lui servant de repas, d’autres à attaquer l’ennemi."
POKEMON.tall = 0.2
POKEMON.weight = 0.5
POKEMON.hp = 130
POKEMON.type = {"insect", "fairy"}
POKEMON.species = "Pokémon Bombyle"
POKEMON.defenses = {
    ["poison"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["steel"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

