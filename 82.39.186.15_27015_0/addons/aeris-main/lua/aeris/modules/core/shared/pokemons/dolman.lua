-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dolman.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dolman"
POKEMON.name = "Dolman"
POKEMON.model = "models/aeris/swsh/dolman.mdl"
POKEMON.description = "Il se tient immobile au milieu des plaines et passe son temps à observer la course du soleil dans le ciel. Son jeu de jambes est phénoménal."
POKEMON.tall = 2.5
POKEMON.weight = 520.0
POKEMON.hp = 150
POKEMON.type = "rock"
POKEMON.species = "Pokémon Mégalithe"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["steel"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

