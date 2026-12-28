-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/arceus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "arceus"
POKEMON.name = "Arceus"
POKEMON.model = "models/aeris/pokemon/arceus/arceus.mdl"
POKEMON.description = "On dit que son œuf a éclos dans le néant et qu’il est à l’origine de la création du monde."
POKEMON.tall = 3.2
POKEMON.weight = 320.0
POKEMON.hp = 160
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Alpha"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

