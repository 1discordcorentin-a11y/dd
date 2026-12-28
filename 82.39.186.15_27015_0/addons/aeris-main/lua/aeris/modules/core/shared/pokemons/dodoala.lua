-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dodoala.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dodoala"
POKEMON.name = "Dodoala"
POKEMON.model = "models/aeris/pokemon/dodoala/dodoala.mdl"
POKEMON.description = "Il rejoint et quitte ce monde en dormant. Son existence se déroule comme un rêve paisible. Il dort du sommeil du juste toute sa vie durant."
POKEMON.tall = 0.4
POKEMON.weight = 19.9
POKEMON.hp = 132
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Rêveur"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

