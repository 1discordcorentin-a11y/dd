-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zigzaton.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zigzaton"
POKEMON.name = "Zigzaton"
POKEMON.model = "models/aeris/swsh/zigzaton.mdl"
POKEMON.description = "Il marche en zigzaguant et n’a pas son pareil pour trouver des objets dans l’herbe ou sous terre."
POKEMON.tall = 0.4
POKEMON.weight = 17.5
POKEMON.hp = 119
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Petit Raton"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

