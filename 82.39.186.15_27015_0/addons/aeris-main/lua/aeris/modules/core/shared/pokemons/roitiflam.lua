-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/roitiflam.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "roitiflam"
POKEMON.name = "Roitiflam"
POKEMON.model = "models/aeris/pokemon/roitiflam/roitiflam.mdl"
POKEMON.description = "Il embrase ses poings avec les flammes sur son menton et cogne l’ennemi avec. C’est un Pokémon très solidaire."
POKEMON.tall = 1.6
POKEMON.weight = 150.0
POKEMON.hp = 155
POKEMON.type = {"fire", "fight"}
POKEMON.species = "Pokémon Grochon Feu"
POKEMON.defenses = {
    ["air"] = false,
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["dark"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

