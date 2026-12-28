-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/givrali.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "givrali"
POKEMON.name = "Givrali"
POKEMON.model = "models/aeris/swsh/givrali.mdl"
POKEMON.description = "Il ajuste la température de son corps pour créer un vent de glace en gelant l’air qui l’entoure."
POKEMON.tall = 0.8
POKEMON.weight = 25.9
POKEMON.hp = 132
POKEMON.type = "ice"
POKEMON.species = "Pokémon Poudreuse"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

