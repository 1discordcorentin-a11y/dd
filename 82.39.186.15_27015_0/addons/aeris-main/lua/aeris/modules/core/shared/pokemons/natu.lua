-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/natu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "natu"
POKEMON.name = "Natu"
POKEMON.model = "models/aeris/swsh/natu.mdl"
POKEMON.description = "Il mange des cactus en prenant soin d’éviter les bourgeons et les épines. Il ne tient pas en place."
POKEMON.tall = 0.2
POKEMON.weight = 2.0
POKEMON.hp = 120
POKEMON.type = {"psychic", "air"}
POKEMON.species = "Pokémon Minoiseau"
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

