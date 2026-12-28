-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/doudouvet.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "doudouvet"
POKEMON.name = "Doudouvet"
POKEMON.model = "models/aeris/swsh/doudouvet.mdl"
POKEMON.description = "Si on l’attaque, il projette un nuage de coton. L’ennemi le confond avec lui, ce qui permet à Doudouvet de s’enfuir."
POKEMON.tall = 0.3
POKEMON.weight = 0.6
POKEMON.hp = 120
POKEMON.type = {"plant", "fairy"}
POKEMON.species = "Pokémon Boule Coton"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

