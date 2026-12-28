-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/toxizap.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "toxizap"
POKEMON.name = "Toxizap"
POKEMON.model = "models/aeris/swsh/toxizap.mdl"
POKEMON.description = "Sa peau sécrète les toxines accumulées dans sa poche de poison interne. Quand on le touche, on se fait électrocuter."
POKEMON.tall = 0.4
POKEMON.weight = 11.0
POKEMON.hp = 120
POKEMON.type = {"electrik", "poison"}
POKEMON.species = "Pokémon Poupon"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

