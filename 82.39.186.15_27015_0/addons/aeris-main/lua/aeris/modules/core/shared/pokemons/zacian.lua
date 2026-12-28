-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zacian.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zacian"
POKEMON.name = "Zacian"
POKEMON.model = "models/aeris/swsh/zacian.mdl"
POKEMON.description = "Également surnommé « héros légendaire », ce Pokémon absorbe du métal et se change en arme pour se battre."
POKEMON.tall = 2.8
POKEMON.weight = 110.0
POKEMON.hp = 146
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Valeureux"
POKEMON.defenses = {
    ["poison"] = false,
    ["steel"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

