-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cupcanaille.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cupcanaille"
POKEMON.name = "Cupcanaille"
POKEMON.model = "models/aeris/swsh/cupcanaille.mdl"
POKEMON.description = "La finesse de son odorat lui permet de distinguer les nuances de parfums les plus subtiles, ce qui en fait un compagnon idéal pour les pâtissiers."
POKEMON.tall = 0.8
POKEMON.weight = 5.0
POKEMON.hp = 141
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Mousseline"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

