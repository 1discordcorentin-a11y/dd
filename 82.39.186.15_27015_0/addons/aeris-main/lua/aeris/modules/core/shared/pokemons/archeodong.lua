-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/archeodong.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "archeodong"
POKEMON.name = "Archéodong"
POKEMON.model = "models/aeris/swsh/archeodong.mdl"
POKEMON.description = "Il apportait la pluie en créant un portail vers une autre dimension. Il était synonyme de bonne récolte."
POKEMON.tall = 1.3
POKEMON.weight = 187.0
POKEMON.hp = 134
POKEMON.type = {"steel", "psychic"}
POKEMON.species = "Pokémon Clochebronze"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

