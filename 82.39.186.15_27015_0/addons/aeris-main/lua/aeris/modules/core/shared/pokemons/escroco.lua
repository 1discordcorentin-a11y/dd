-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/escroco.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "escroco"
POKEMON.name = "Escroco"
POKEMON.model = "models/aeris/pokemon/escroco/escroco.mdl"
POKEMON.description = "Ils vivent en petits groupes. La membrane qui couvre leurs yeux les protège du soleil."
POKEMON.tall = 1.0
POKEMON.weight = 33.4
POKEMON.hp = 130
POKEMON.type = {"ground", "dark"}
POKEMON.species = "Pokémon Croco Sable"
POKEMON.defenses = {
    ["fairy"] = false,
    ["ice"] = false,
    ["water"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["electrik"] = true,
    ["poison"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

