-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lancargot.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lancargot"
POKEMON.name = "Lançargot"
POKEMON.model = "models/aeris/swsh/lancargot.mdl"
POKEMON.description = "Ce Pokémon se protège avec la carapace dérobée à un Escargaume et attaque avec ses deux redoutables lances."
POKEMON.tall = 1.0
POKEMON.weight = 33.0
POKEMON.hp = 135
POKEMON.type = {"insect", "steel"}
POKEMON.species = "Pokémon Chevalier"
POKEMON.defenses = {
    ["fire"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

