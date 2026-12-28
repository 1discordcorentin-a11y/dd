-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rongrigou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rongrigou"
POKEMON.name = "Rongrigou"
POKEMON.model = "models/aeris/swsh/rongrigou.mdl"
POKEMON.description = "Il amasse tellement de Baies dans sa queue qu’elles tombent les unes après les autres, mais il est si étourdi qu’il ne s’en rend pas compte."
POKEMON.tall = 0.6
POKEMON.weight = 6.0
POKEMON.hp = 160
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Goulu"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

