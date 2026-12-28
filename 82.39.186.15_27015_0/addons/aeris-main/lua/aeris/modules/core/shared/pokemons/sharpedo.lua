-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sharpedo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sharpedo"
POKEMON.name = "Sharpedo"
POKEMON.model = "models/aeris/pokemon/sharpedo/sharpedo.mdl"
POKEMON.description = "Ses crocs lacèrent des feuilles d’acier. Il nage à 120 km/h. On l’appelle “tyran des mers”."
POKEMON.tall = 1.8
POKEMON.weight = 88.8
POKEMON.hp = 135
POKEMON.type = {"water", "dark"}
POKEMON.species = "Pokémon Brutal"
POKEMON.defenses = {
    ["fight"] = false,
    ["insect"] = false,
    ["electrik"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["ice"] = true,
    ["ghost"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

