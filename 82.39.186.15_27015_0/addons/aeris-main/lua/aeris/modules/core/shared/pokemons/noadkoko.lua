-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/noadkoko.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "noadkoko"
POKEMON.name = "Noadkoko"
POKEMON.model = "models/aeris/pokemon/noadkoko/noadkoko.mdl"
POKEMON.description = "On l’appelle “jungle sur pattes”. Si une tête devient trop grosse, elle tombe et produit un Noeunoeuf."
POKEMON.tall = 2.0
POKEMON.weight = 120.0
POKEMON.hp = 148
POKEMON.type = {"plant", "psychic"}
POKEMON.species = "Pokémon Fruitpalme"
POKEMON.defenses = {
    ["poison"] = false,
    ["dark"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

