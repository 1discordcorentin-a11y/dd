-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fulgulairo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fulgulairo"
POKEMON.name = "Fulgulairo"
POKEMON.model = "models/aeris/pokemon/fulgulairo/fulgulairo.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.4
POKEMON.weight = 38.6
POKEMON.hp = 135
POKEMON.type = {"electrik", "air"}
POKEMON.species = "Frégate"
POKEMON.defenses = {
    ["ice"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

