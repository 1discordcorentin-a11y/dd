-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/skitty.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "skitty"
POKEMON.name = "Skitty"
POKEMON.model = "models/aeris/pokemon/skitty/skitty.mdl"
POKEMON.description = "Il poursuit tout ce qui bouge. On le voit parfois courir en cercle, chassant sa propre queue."
POKEMON.tall = 0.6
POKEMON.weight = 11.0
POKEMON.hp = 125
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Chaton"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

