-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crabicoque.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crabicoque"
POKEMON.name = "Crabicoque"
POKEMON.model = "models/aeris/swsh/crabicoque.mdl"
POKEMON.description = "Il peut facilement creuser son trou dans les pierres les plus dures grâce au liquide sécrété par sa bouche."
POKEMON.tall = 0.3
POKEMON.weight = 14.5
POKEMON.hp = 125
POKEMON.type = {"insect", "rock"}
POKEMON.species = "Pokémon Lithicole"
POKEMON.defenses = {
    ["steel"] = false,
    ["water"] = false,
    ["rock"] = false,
    ["neutral"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

