-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/drascore.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "drascore"
POKEMON.name = "Drascore"
POKEMON.model = "models/aeris/swsh/drascore.mdl"
POKEMON.description = "Fier et robuste, il met un point d’honneur à battre ses adversaires sans utiliser de poison."
POKEMON.tall = 1.3
POKEMON.weight = 61.5
POKEMON.hp = 135
POKEMON.type = {"poison", "dark"}
POKEMON.species = "Pokémon Scorpogre"
POKEMON.defenses = {
    ["ground"] = false,
    ["psychic"] = true,
    ["plant"] = true,
    ["poison"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

