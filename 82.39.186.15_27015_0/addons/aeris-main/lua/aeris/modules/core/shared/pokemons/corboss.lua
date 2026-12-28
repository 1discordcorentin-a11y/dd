-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/corboss.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "corboss"
POKEMON.name = "Corboss"
POKEMON.model = "models/aeris/pokemon/corboss/corboss.mdl"
POKEMON.description = "Son cri profond peut invoquer une meute de Cornèbre. On l’appelle “le crieur de mauvais augure”."
POKEMON.tall = 0.9
POKEMON.weight = 27.3
POKEMON.hp = 150
POKEMON.type = {"dark", "air"}
POKEMON.species = "Pokémon Big Boss"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["fairy"] = false,
    ["rock"] = false,
    ["psychic"] = true,
    ["ground"] = true,
    ["plant"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

