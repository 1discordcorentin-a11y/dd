-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/feuillajou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "feuillajou"
POKEMON.name = "Feuillajou"
POKEMON.model = "models/aeris/pokemon/feuillajou/feuillajou.mdl"
POKEMON.description = "Il vit dans les forêts profondes. Manger la feuille qui pousse sur sa tête fait disparaître la fatigue."
POKEMON.tall = 0.6
POKEMON.weight = 10.5
POKEMON.hp = 125
POKEMON.type = "plant"
POKEMON.species = "Pokémon Singe Herbe"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

