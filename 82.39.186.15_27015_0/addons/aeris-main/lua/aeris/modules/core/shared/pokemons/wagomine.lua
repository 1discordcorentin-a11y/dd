-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/wagomine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "wagomine"
POKEMON.name = "Wagomine"
POKEMON.model = "models/aeris/swsh/wagomine.mdl"
POKEMON.description = "Il produit du charbon dans son corps. Jadis, les habitants de Galar ramassaient ce charbon au sol et s’en servaient pour leurs besoins quotidiens."
POKEMON.tall = 1.1
POKEMON.weight = 78.0
POKEMON.hp = 140
POKEMON.type = {"rock", "fire"}
POKEMON.species = "Pokémon Charbon"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["fairy"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

