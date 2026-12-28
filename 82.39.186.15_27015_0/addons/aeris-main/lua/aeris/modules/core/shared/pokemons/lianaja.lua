-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lianaja.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lianaja"
POKEMON.name = "Lianaja"
POKEMON.model = "models/aeris/pokemon/lianaja/lianaja.mdl"
POKEMON.description = "Il court comme s’il glissait sur le sol. Il déroute l’ennemi par ses mouvements et l’assomme d’un coup de liane."
POKEMON.tall = 0.8
POKEMON.weight = 16.0
POKEMON.hp = 130
POKEMON.type = "plant"
POKEMON.species = "Pokémon Serpenterbe"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

