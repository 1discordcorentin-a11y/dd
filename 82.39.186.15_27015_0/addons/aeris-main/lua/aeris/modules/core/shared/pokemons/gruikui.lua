-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gruikui.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gruikui"
POKEMON.name = "Gruikui"
POKEMON.model = "models/aeris/pokemon/gruikui/gruikui.mdl"
POKEMON.description = "Il évite agilement les attaques ennemies et crache des boules de feu par le groin. Il aime griller des Baies pour les manger."
POKEMON.tall = 0.5
POKEMON.weight = 9.9
POKEMON.hp = 132
POKEMON.type = "fire"
POKEMON.species = "Pokémon Cochon Feu"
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

