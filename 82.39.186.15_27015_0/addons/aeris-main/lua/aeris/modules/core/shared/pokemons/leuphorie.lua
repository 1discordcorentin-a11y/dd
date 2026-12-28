-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/leuphorie.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "leuphorie"
POKEMON.name = "Leuphorie"
POKEMON.model = "models/aeris/pokemon/leuphorie/leuphorie.mdl"
POKEMON.description = "Les œufs que pond Leuphorie sont un concentré de bonheur dont une bouchée suffit à apporter la joie."
POKEMON.tall = 1.5
POKEMON.weight = 46.8
POKEMON.hp = 228
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Bonheur"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

