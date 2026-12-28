-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/magmar.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "magmar"
POKEMON.name = "Magmar"
POKEMON.model = "models/aeris/pokemon/magmar/magmar.mdl"
POKEMON.description = "Quand il respire profondément, des vagues de chaleur émanent de son corps et le rendent difficile à voir."
POKEMON.tall = 1.3
POKEMON.weight = 44.5
POKEMON.hp = 132
POKEMON.type = "fire"
POKEMON.species = "Pokémon Crache-Feu"
POKEMON.defenses = {
    ["rock"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["ice"] = true,
    ["steel"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

