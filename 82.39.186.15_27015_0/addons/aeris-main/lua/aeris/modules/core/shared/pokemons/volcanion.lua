-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/volcanion.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "volcanion"
POKEMON.name = "Volcanion"
POKEMON.model = "models/aeris/pokemon/volcanion/volcanion.mdl"
POKEMON.description = "Il est capable de générer un nuage de vapeur pour se cacher. Il vit dans des montagnes inhabitées."
POKEMON.tall = 1.7
POKEMON.weight = 195.0
POKEMON.hp = 140
POKEMON.type = {"fire", "water"}
POKEMON.species = "Pokémon Vapeur"
POKEMON.defenses = {
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = false,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

