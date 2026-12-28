-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dunaja.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dunaja"
POKEMON.name = "Dunaja"
POKEMON.model = "models/aeris/swsh/dunaja.mdl"
POKEMON.description = "Il amasse le sable qu’il avale en creusant dans la poche de son cou. Elle peut en contenir jusqu’à huit kilos."
POKEMON.tall = 2.2
POKEMON.weight = 7.6
POKEMON.hp = 126
POKEMON.type = "ground"
POKEMON.species = "Pokémon Serpensable"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

