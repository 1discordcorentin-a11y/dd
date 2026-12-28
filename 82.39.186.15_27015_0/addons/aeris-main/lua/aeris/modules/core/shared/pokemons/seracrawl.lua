-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/seracrawl.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "seracrawl"
POKEMON.name = "Séracrawl"
POKEMON.model = "models/aeris/swsh/seracrawl.mdl"
POKEMON.description = "Son immense corps recouvert de glace est aussi solide que de l’acier. Quand il se déplace, il écrase tout qui se trouve sur son passage."
POKEMON.tall = 2.0
POKEMON.weight = 505.0
POKEMON.hp = 148
POKEMON.type = "ice"
POKEMON.species = "Pokémon Iceberg"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

