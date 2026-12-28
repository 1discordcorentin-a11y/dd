-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/feurisson.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "feurisson"
POKEMON.name = "Feurisson"
POKEMON.model = "models/aeris/pokemon/feurisson/feurisson.mdl"
POKEMON.description = "La chaleur de ses flammes intimide l’ennemi. Elles s’intensifient lorsqu’il se prépare à combattre."
POKEMON.tall = 0.9
POKEMON.weight = 19.0
POKEMON.hp = 129
POKEMON.type = "fire"
POKEMON.species = "Pokémon Volcan"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["fairy"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

