-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/moufflair.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "moufflair"
POKEMON.name = "Moufflair"
POKEMON.model = "models/aeris/swsh/moufflair.mdl"
POKEMON.description = "Il attaque en projetant un liquide fétide du bout de sa queue. Mieux vaut l’attaquer par les airs."
POKEMON.tall = 1.0
POKEMON.weight = 38.0
POKEMON.hp = 152
POKEMON.type = {"poison", "dark"}
POKEMON.species = "Pokémon Moufette"
POKEMON.defenses = {
    ["ground"] = false,
    ["psychic"] = true,
    ["plant"] = true,
    ["poison"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

