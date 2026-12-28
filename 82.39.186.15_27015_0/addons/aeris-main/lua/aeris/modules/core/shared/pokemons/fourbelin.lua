-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fourbelin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fourbelin"
POKEMON.name = "Fourbelin"
POKEMON.model = "models/aeris/swsh/fourbelin.mdl"
POKEMON.description = "Sa technique de combat consiste à faire semblant de se prosterner devant son adversaire pour le transpercer avec ses cheveux aiguisés."
POKEMON.tall = 0.8
POKEMON.weight = 12.5
POKEMON.hp = 132
POKEMON.type = {"dark", "fairy"}
POKEMON.species = "Pokémon Scélérat"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["fairy"] = false,
    ["dragon"] = true,
    ["psychic"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

