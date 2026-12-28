-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sabelette.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sabelette"
POKEMON.name = "Sabelette"
POKEMON.model = "models/aeris/pokemon/sabelette/sabelette.mdl"
POKEMON.description = "Il vit sur des terres arides épargnées par la pluie. Il se roule en boule pour se protéger."
POKEMON.tall = 0.6
POKEMON.weight = 12.0
POKEMON.hp = 125
POKEMON.type = "ground"
POKEMON.species = "Pokémon Souris"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

