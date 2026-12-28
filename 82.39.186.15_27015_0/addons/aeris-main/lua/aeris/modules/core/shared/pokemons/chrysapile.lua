-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chrysapile.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chrysapile"
POKEMON.name = "Chrysapile"
POKEMON.model = "models/aeris/swsh/chrysapile.mdl"
POKEMON.description = "Avec son corps capable de stocker l’électricité comme une batterie, il a déjà sauvé la mise à plus d’un campeur peu prévoyant."
POKEMON.tall = 0.5
POKEMON.weight = 10.5
POKEMON.hp = 128
POKEMON.type = {"insect", "electrik"}
POKEMON.species = "Pokémon Batterie"
POKEMON.defenses = {
    ["fire"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["steel"] = true,
    ["electrik"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

