-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/drattak.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "drattak"
POKEMON.name = "Drattak"
POKEMON.model = "models/aeris/pokemon/drattak/drattak.mdl"
POKEMON.description = "À force de rêver de pouvoir voler, sa structure cellulaire a évolué et il s’est vu pousser des ailes."
POKEMON.tall = 1.5
POKEMON.weight = 102.6
POKEMON.hp = 148
POKEMON.type = {"dragon", "air"}
POKEMON.species = "Pokémon Dragon"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

