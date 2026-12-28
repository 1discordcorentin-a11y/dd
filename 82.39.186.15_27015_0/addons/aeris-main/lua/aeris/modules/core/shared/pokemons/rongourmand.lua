-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rongourmand.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rongourmand"
POKEMON.name = "Rongourmand"
POKEMON.model = "models/aeris/swsh/rongourmand.mdl"
POKEMON.description = "On le trouve partout à Galar. S’il n’a pas de Baies en réserve dans ses deux joues, il devient anxieux."
POKEMON.tall = 0.3
POKEMON.weight = 2.5
POKEMON.hp = 135
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Joufflu"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

