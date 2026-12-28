-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fulguris.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fulguris"
POKEMON.name = "Fulguris"
POKEMON.model = "models/aeris/pokemon/fulguris/fulguris.mdl"
POKEMON.description = "Les terres qu’il a survolées sont recouvertes d’innombrables traces des éclairs qu’il y a fait tomber."
POKEMON.tall = 1.5
POKEMON.weight = 61.0
POKEMON.hp = 140
POKEMON.type = {"electrik", "air"}
POKEMON.species = "Pokémon Foudroyeur"
POKEMON.defenses = {
    ["ice"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["air"] = true,
    ["insect"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

