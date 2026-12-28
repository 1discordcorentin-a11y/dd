-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/skelenox.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "skelenox"
POKEMON.name = "Skelénox"
POKEMON.model = "models/aeris/swsh/skelenox.mdl"
POKEMON.description = "Les cris des enfants l’amusent. Il effraie les moins sages d’entre eux en traversant les murs."
POKEMON.tall = 0.8
POKEMON.weight = 15.0
POKEMON.hp = 110
POKEMON.type = "ghost"
POKEMON.species = "Pokémon Requiem"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

