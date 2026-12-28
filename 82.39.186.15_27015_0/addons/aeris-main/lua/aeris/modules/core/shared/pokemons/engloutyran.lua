-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/engloutyran.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "engloutyran"
POKEMON.name = "Engloutyran"
POKEMON.model = "models/aeris/pokemon/engloutyran/engloutyran.mdl"
POKEMON.description = "Une espèce d’Ultra-Chimère. On l’aurait aperçue dévorant des montagnes et des gratte-ciel."
POKEMON.tall = 5.5
POKEMON.weight = 888.0
POKEMON.hp = 212
POKEMON.type = {"dark", "dragon"}
POKEMON.species = "Pokémon Bizarrovore"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["water"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

