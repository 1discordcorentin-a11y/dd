-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/regigigas.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "regigigas"
POKEMON.name = "Regigigas"
POKEMON.model = "models/aeris/pokemon/regigigas/regigigas.mdl"
POKEMON.description = "On dit qu’il a créé des Pokémon à son image à partir de glace, de roche et de magma."
POKEMON.tall = 3.7
POKEMON.weight = 420.0
POKEMON.hp = 155
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Prodigieux"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

