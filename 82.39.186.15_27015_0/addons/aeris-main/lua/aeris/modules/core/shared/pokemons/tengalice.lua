-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tengalice.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tengalice"
POKEMON.name = "Tengalice"
POKEMON.model = "models/aeris/swsh/tengalice.mdl"
POKEMON.description = "D’un coup de sa feuille éventail, il génère des bourrasques de 30 m/s capables de souffler une maison."
POKEMON.tall = 1.3
POKEMON.weight = 59.6
POKEMON.hp = 145
POKEMON.type = {"plant", "dark"}
POKEMON.species = "Pokémon Malveillant"
POKEMON.defenses = {
    ["poison"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["fight"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

