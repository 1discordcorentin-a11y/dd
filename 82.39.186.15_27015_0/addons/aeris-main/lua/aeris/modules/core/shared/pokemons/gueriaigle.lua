-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gueriaigle.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gueriaigle"
POKEMON.name = "Gueriaigle"
POKEMON.model = "models/aeris/swsh/gueriaigle.mdl"
POKEMON.description = "Pour les siens, il combat au mépris du danger. Il est capable de soulever une voiture haut dans le ciel."
POKEMON.tall = 1.5
POKEMON.weight = 41.0
POKEMON.hp = 150
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Vaillant"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

