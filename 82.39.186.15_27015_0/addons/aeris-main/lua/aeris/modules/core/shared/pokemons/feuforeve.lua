-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/feuforeve.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "feuforeve"
POKEMON.name = "Feuforêve"
POKEMON.model = "models/aeris/pokemon/feuforeve/feuforeve.mdl"
POKEMON.description = "Il fait peur aux aventuriers en pleine nuit et se nourrit de leur frayeur."
POKEMON.tall = 0.7
POKEMON.weight = 1.0
POKEMON.hp = 130
POKEMON.type = "ghost"
POKEMON.species = "Pokémon Strident"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

