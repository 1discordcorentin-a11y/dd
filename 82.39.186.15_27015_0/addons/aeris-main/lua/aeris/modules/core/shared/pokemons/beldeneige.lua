-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/beldeneige.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "beldeneige"
POKEMON.name = "Beldeneige"
POKEMON.model = "models/aeris/swsh/beldeneige.mdl"
POKEMON.description = "La température de ses ailes est de - 180 °C. Quand il vole, ses écailles gelées tombent sur le paysage comme des flocons de neige."
POKEMON.tall = 1.3
POKEMON.weight = 42.0
POKEMON.hp = 135
POKEMON.type = {"ice", "insect"}
POKEMON.species = "Pokémon Mite Givre"
POKEMON.defenses = {
    ["steel"] = false,
    ["air"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

