-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/majaspic.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "majaspic"
POKEMON.name = "Majaspic"
POKEMON.model = "models/aeris/pokemon/majaspic/majaspic.mdl"
POKEMON.description = "Il peut paralyser l’ennemi d’un regard. Il amplifie l’énergie du soleil dans son corps."
POKEMON.tall = 3.3
POKEMON.weight = 63.0
POKEMON.hp = 138
POKEMON.type = "plant"
POKEMON.species = "Pokémon Majestueux"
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

