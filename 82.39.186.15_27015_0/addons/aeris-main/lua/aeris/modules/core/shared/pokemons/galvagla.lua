-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/galvagla.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "galvagla"
POKEMON.name = "Galvagla"
POKEMON.model = "models/aeris/swsh/galvagla.mdl"
POKEMON.description = "Quand la partie supérieure de son corps, couverte de glace, frissonne, il produit de l’électricité. Il éprouve de grandes difficultés à marcher."
POKEMON.tall = 2.3
POKEMON.weight = 150.0
POKEMON.hp = 145
POKEMON.type = {"electrik", "ice"}
POKEMON.species = "Pokémon Fossile"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["ice"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

