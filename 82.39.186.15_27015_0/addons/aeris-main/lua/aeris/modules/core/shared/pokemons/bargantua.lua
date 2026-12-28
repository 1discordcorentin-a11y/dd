-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bargantua.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bargantua"
POKEMON.name = "Bargantua"
POKEMON.model = "models/aeris/pokemon/bargantua/bargantua.mdl"
POKEMON.description = "Les bleus et les rouges se détestent cordialement et se battent dès qu’ils s’aperçoivent. Un Pokémon très violent."
POKEMON.tall = 1.0
POKEMON.weight = 18.0
POKEMON.hp = 135
POKEMON.type = "water"
POKEMON.species = "Pokémon Violent"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

