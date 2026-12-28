-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ponchien.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ponchien"
POKEMON.name = "Ponchien"
POKEMON.model = "models/aeris/pokemon/ponchien/ponchien.mdl"
POKEMON.description = "Les poils qui entourent son corps comme un manteau sont extrêmement durs et amortissent les coups."
POKEMON.tall = 0.9
POKEMON.weight = 14.7
POKEMON.hp = 132
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Chien Fidèle"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

