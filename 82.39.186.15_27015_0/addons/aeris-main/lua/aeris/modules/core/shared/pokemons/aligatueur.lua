-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/aligatueur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "aligatueur"
POKEMON.name = "Aligatueur"
POKEMON.model = "models/aeris/pokemon/aligatueur/aligatueur.mdl"
POKEMON.description = "Ce Pokémon à l’air pataud est capable d’attaquer à la vitesse de l’éclair pour mordre sa proie."
POKEMON.tall = 2.3
POKEMON.weight = 88.8
POKEMON.hp = 142
POKEMON.type = "water"
POKEMON.species = "Pokémon Mâchoire"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

