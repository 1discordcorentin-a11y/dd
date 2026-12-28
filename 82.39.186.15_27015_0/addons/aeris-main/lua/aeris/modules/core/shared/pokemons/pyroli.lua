-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pyroli.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pyroli"
POKEMON.name = "Pyroli"
POKEMON.model = "models/aeris/swsh/pyroli.mdl"
POKEMON.description = "L’air qu’il inspire est chauffé par la glande enflammée de son corps, atteignant les 1 700 °C."
POKEMON.tall = 0.9
POKEMON.weight = 25.0
POKEMON.hp = 132
POKEMON.type = "fire"
POKEMON.species = "Pokémon Flamme"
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

