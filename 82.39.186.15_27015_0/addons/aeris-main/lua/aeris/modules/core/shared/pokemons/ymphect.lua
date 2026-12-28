-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ymphect.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ymphect"
POKEMON.name = "Ymphect"
POKEMON.model = "models/aeris/swsh/ymphect.mdl"
POKEMON.description = "Son corps est dur comme la pierre souterraine. Il file comme une fusée en expulsant des gaz."
POKEMON.tall = 1.2
POKEMON.weight = 152.0
POKEMON.hp = 135
POKEMON.type = {"rock", "ground"}
POKEMON.species = "Pokémon Carapadure"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["ground"] = false,
    ["electrik"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

