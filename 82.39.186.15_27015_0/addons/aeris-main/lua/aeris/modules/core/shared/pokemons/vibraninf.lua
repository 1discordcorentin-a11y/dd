-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/vibraninf.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "vibraninf"
POKEMON.name = "Vibraninf"
POKEMON.model = "models/aeris/swsh/vibraninf.mdl"
POKEMON.description = "Ses violents battements d’ailes génèrent des vagues d’ultrasons qui donnent mal au crâne."
POKEMON.tall = 1.1
POKEMON.weight = 15.3
POKEMON.hp = 125
POKEMON.type = {"ground", "dragon"}
POKEMON.species = "Pokémon Vibration"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["fire"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

