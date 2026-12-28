-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/emolga.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "emolga"
POKEMON.name = "Emolga"
POKEMON.model = "models/aeris/pokemon/emolga/emolga.mdl"
POKEMON.description = "Il accumule dans ses membranes l’électricité qu’il produit dans ses bajoues, et la relâche tout en planant."
POKEMON.tall = 0.4
POKEMON.weight = 5.0
POKEMON.hp = 128
POKEMON.type = {"electrik", "air"}
POKEMON.species = "Pokémon Pteromys"
POKEMON.defenses = {
    ["ice"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["air"] = true,
    ["steel"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

