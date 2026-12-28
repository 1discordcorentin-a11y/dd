-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gravalanch.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gravalanch"
POKEMON.name = "Gravalanch"
POKEMON.model = "models/aeris/pokemon/gravalanch/gravalanch.mdl"
POKEMON.description = "Il dévale les montagnes pour se déplacer. Une fois qu’il a pris tout son élan, dur dur de l’arrêter!"
POKEMON.tall = 1.0
POKEMON.weight = 105.0
POKEMON.hp = 128
POKEMON.type = {"rock", "ground"}
POKEMON.species = "Pokémon Roche"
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

