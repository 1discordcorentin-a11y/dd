-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/moufouette.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "moufouette"
POKEMON.name = "Moufouette"
POKEMON.model = "models/aeris/swsh/moufouette.mdl"
POKEMON.description = "Son derrière propulse un fluide nauséabond qui peut faire fuir les Pokémon dans un rayon de 2 km."
POKEMON.tall = 0.4
POKEMON.weight = 19.2
POKEMON.hp = 132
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

