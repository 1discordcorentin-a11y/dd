-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sovkipou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sovkipou"
POKEMON.name = "Sovkipou"
POKEMON.model = "models/aeris/swsh/sovkipou.mdl"
POKEMON.description = "De nature poltronne, il prend ses nombreuses pattes à son cou au moindre danger et balaie le sol sur son passage."
POKEMON.tall = 0.5
POKEMON.weight = 12.0
POKEMON.hp = 112
POKEMON.type = {"insect", "water"}
POKEMON.species = "Pokémon Cavaleur"
POKEMON.defenses = {
    ["electrik"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ice"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

