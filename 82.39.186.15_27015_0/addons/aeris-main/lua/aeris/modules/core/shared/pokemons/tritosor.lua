-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tritosor.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tritosor"
POKEMON.name = "Tritosor"
POKEMON.model = "models/aeris/swsh/tritosor.mdl"
POKEMON.description = "Attaqué par un prédateur, il fuit en libérant un liquide mauve."
POKEMON.tall = 0.9
POKEMON.weight = 29.9
POKEMON.hp = 156
POKEMON.type = {"water", "ground"}
POKEMON.species = "Pokémon Aqualimace"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = true,
    ["steel"] = true,
    ["poison"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

