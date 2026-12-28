-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/xatu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "xatu"
POKEMON.name = "Xatu"
POKEMON.model = "models/aeris/swsh/xatu.mdl"
POKEMON.description = "Cet étrange Pokémon peut voir l’avenir et le passé. Il guette sans cesse la course du soleil."
POKEMON.tall = 1.5
POKEMON.weight = 15.0
POKEMON.hp = 132
POKEMON.type = {"psychic", "air"}
POKEMON.species = "Pokémon Mystique"
POKEMON.defenses = {
    ["ice"] = false,
    ["ghost"] = false,
    ["electrik"] = false,
    ["dark"] = false,
    ["ground"] = true,
    ["plant"] = true,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

