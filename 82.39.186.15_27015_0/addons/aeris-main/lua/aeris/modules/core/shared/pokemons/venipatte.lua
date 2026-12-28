-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/venipatte.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "venipatte"
POKEMON.name = "Venipatte"
POKEMON.model = "models/aeris/pokemon/venipatte/venipatte.mdl"
POKEMON.description = "Sa morsure est très venimeuse. Elle paralyse même les grands Pokémon Oiseaux, ses prédateurs."
POKEMON.tall = 0.4
POKEMON.weight = 5.3
POKEMON.hp = 115
POKEMON.type = {"insect", "poison"}
POKEMON.species = "Pokémon Chilopode"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["rock"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

