-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/polthegeist.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "polthegeist"
POKEMON.name = "Polthégeist"
POKEMON.model = "models/aeris/swsh/polthegeist.mdl"
POKEMON.description = "Il élit domicile dans des théières antiques. La plupart sont des contrefaçons, mais il lui arrive dans de très rares cas de trouver des originaux."
POKEMON.tall = 0.2
POKEMON.weight = 0.4
POKEMON.hp = 130
POKEMON.type = "ghost"
POKEMON.species = "Pokémon Thé Noir"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

