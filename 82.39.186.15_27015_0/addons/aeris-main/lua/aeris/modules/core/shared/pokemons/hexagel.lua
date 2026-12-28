-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hexagel.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hexagel"
POKEMON.name = "Hexagel"
POKEMON.model = "models/aeris/pokemon/hexagel/hexagel.mdl"
POKEMON.description = "Si sa température monte, il se dissipe en vapeur d’eau et disparaît. Quand elle diminue, il redevient de glace."
POKEMON.tall = 1.1
POKEMON.weight = 148.0
POKEMON.hp = 140
POKEMON.type = "ice"
POKEMON.species = "Pokémon Cristal"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

