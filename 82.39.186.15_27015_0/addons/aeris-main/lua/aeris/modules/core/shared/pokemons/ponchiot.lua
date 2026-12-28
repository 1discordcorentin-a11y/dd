-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ponchiot.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ponchiot"
POKEMON.name = "Ponchiot"
POKEMON.model = "models/aeris/pokemon/ponchiot/ponchiot.mdl"
POKEMON.description = "Il fait vaillamment face à des ennemis très puissants, mais il est intelligent et évite les combats trop inégaux."
POKEMON.tall = 0.4
POKEMON.weight = 4.1
POKEMON.hp = 122
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Chiot"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

