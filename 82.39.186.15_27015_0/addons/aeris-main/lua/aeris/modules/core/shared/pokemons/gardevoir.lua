-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gardevoir.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gardevoir"
POKEMON.name = "Gardevoir"
POKEMON.model = "models/aeris/swsh/gardevoir.mdl"
POKEMON.description = "Prêt à tout pour protéger son Dresseur, il peut créer un mini trou noir par sa seule force mentale."
POKEMON.tall = 1.6
POKEMON.weight = 48.4
POKEMON.hp = 134
POKEMON.type = {"psychic", "fairy"}
POKEMON.species = "Pokémon Étreinte"
POKEMON.defenses = {
    ["ghost"] = false,
    ["poison"] = false,
    ["steel"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

