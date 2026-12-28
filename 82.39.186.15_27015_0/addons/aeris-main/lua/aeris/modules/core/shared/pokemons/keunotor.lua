-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/keunotor.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "keunotor"
POKEMON.name = "Keunotor"
POKEMON.model = "models/aeris/pokemon/keunotor/keunotor.mdl"
POKEMON.description = "Une étude a montré que les dents du Keunotor poussaient aussi vite que celles du Rattata."
POKEMON.tall = 0.5
POKEMON.weight = 20.0
POKEMON.hp = 130
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Souridodue"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

