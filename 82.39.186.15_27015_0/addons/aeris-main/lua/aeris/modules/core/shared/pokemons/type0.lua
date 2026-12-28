-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/type0.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "type0"
POKEMON.name = "Type:0"
POKEMON.model = "models/aeris/swsh/type0.mdl"
POKEMON.description = "Il a été créé artificiellement d’après un Pokémon mythique. Il est muni d’un masque afin de contenir sa puissance."
POKEMON.tall = 1.9
POKEMON.weight = 120.5
POKEMON.hp = 148
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Multigénome"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

