-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/scolocendre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "scolocendre"
POKEMON.name = "Scolocendre"
POKEMON.model = "models/aeris/swsh/scolocendre.mdl"
POKEMON.description = "Quand il génère de la chaleur, sa température est d’environ 800 °C. Il se sert de son corps comme d’un fouet pour sauter sur ses ennemis."
POKEMON.tall = 3.0
POKEMON.weight = 120.0
POKEMON.hp = 150
POKEMON.type = {"fire", "insect"}
POKEMON.species = "Pokémon Calorifère"
POKEMON.defenses = {
    ["water"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

