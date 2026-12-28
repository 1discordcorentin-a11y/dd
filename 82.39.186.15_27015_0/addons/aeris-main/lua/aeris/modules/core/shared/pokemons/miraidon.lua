-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/miraidon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "miraidon"
POKEMON.name = "Miraidon"
POKEMON.model = "models/aeris/pokemon/miraidon/miraidon.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 3.5
POKEMON.weight = 240.0
POKEMON.hp = 150
POKEMON.type = {"electrik", "dragon"}
POKEMON.species = "Paradoxe"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["ground"] = false,
    ["air"] = true,
    ["plant"] = true,
    ["electrik"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

