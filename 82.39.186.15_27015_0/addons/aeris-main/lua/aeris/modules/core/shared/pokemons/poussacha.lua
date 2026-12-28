-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/poussacha.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "poussacha"
POKEMON.name = "Poussacha"
POKEMON.model = "models/aeris/pokemon/poussacha/poussacha.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.4
POKEMON.weight = 4.1
POKEMON.hp = 120
POKEMON.type = "plant"
POKEMON.species = "Chat Plante"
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

