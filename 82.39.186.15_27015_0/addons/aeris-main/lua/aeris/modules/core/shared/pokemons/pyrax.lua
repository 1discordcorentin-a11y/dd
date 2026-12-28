-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pyrax.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pyrax"
POKEMON.name = "Pyrax"
POKEMON.model = "models/aeris/pokemon/pyrax/pyrax.mdl"
POKEMON.description = "On dit que quand le ciel s’est obscurci à cause des cendres d’un volcan, le feu d’un Pyrax aurait remplacé le soleil."
POKEMON.tall = 1.6
POKEMON.weight = 46.0
POKEMON.hp = 142
POKEMON.type = {"insect", "fire"}
POKEMON.species = "Pokémon Soleil"
POKEMON.defenses = {
    ["water"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["fight"] = true,
    ["ice"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

