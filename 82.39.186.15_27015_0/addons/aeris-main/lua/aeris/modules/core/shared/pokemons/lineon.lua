-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lineon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lineon"
POKEMON.name = "Linéon"
POKEMON.model = "models/aeris/swsh/lineon.mdl"
POKEMON.description = "Il fonce sur sa proie à plus de 100 km/h. Mais il ne peut pas dévier sa course et loupe souvent sa cible."
POKEMON.tall = 0.5
POKEMON.weight = 32.5
POKEMON.hp = 139
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Fonceur"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

