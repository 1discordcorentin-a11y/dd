-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zoroark.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zoroark"
POKEMON.name = "Zoroark"
POKEMON.model = "models/aeris/pokemon/zoroark/zoroark.mdl"
POKEMON.description = "Ces Pokémon protègent les leurs en prenant l’apparence de leurs ennemis. Ils forment des groupes très soudés."
POKEMON.tall = 1.6
POKEMON.weight = 81.1
POKEMON.hp = 130
POKEMON.type = "dark"
POKEMON.species = "Pokémon Polymorfox"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["ghost"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

