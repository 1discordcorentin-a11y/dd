-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rattata.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rattata"
POKEMON.name = "Rattata"
POKEMON.model = "models/aeris/pokemon/rattata/rattata.mdl"
POKEMON.description = "D’une prudence extrême, sa nature robuste lui permet de s’adapter à tous les terrains."
POKEMON.tall = 0.3
POKEMON.weight = 3.5
POKEMON.hp = 115
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Souris"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

