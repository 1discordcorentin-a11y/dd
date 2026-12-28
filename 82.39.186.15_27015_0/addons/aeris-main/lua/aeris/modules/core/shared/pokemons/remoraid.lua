-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/remoraid.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "remoraid"
POKEMON.name = "Rémoraid"
POKEMON.model = "models/aeris/swsh/remoraid.mdl"
POKEMON.description = "Son puissant jet d’eau ne manque jamais sa cible, même quand il est au fond de l’eau."
POKEMON.tall = 0.6
POKEMON.weight = 12.0
POKEMON.hp = 118
POKEMON.type = "water"
POKEMON.species = "Pokémon Jet"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

