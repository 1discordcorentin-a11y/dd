-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mygavolt.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mygavolt"
POKEMON.name = "Mygavolt"
POKEMON.model = "models/aeris/swsh/mygavolt.mdl"
POKEMON.description = "Quand on l’attaque, il projette une multitude de fils électrifiés pour créer une barrière électrique."
POKEMON.tall = 0.8
POKEMON.weight = 14.3
POKEMON.hp = 135
POKEMON.type = {"insect", "electrik"}
POKEMON.species = "Pokémon Araclectrik"
POKEMON.defenses = {
    ["fire"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["steel"] = true,
    ["electrik"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

