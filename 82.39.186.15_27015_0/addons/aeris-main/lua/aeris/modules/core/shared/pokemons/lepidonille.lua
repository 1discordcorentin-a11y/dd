-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lepidonille.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lepidonille"
POKEMON.name = "Lépidonille"
POKEMON.model = "models/aeris/pokemon/lepidonille/lepidonille.mdl"
POKEMON.description = "Lorsqu’il est poursuivi par un Pokémon Oiseau, il projette une poudre noire qui paralyse tous ceux qu’elle touche."
POKEMON.tall = 0.3
POKEMON.weight = 2.5
POKEMON.hp = 119
POKEMON.type = "insect"
POKEMON.species = "Pokémon Exhalécaille"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

