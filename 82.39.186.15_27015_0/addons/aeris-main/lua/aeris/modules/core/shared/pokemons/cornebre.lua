-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cornebre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cornebre"
POKEMON.name = "Cornèbre"
POKEMON.model = "models/aeris/pokemon/cornebre/cornebre.mdl"
POKEMON.description = "Quand il est en danger, il tente de semer ses poursuivants dans les chemins montagneux."
POKEMON.tall = 0.5
POKEMON.weight = 2.1
POKEMON.hp = 130
POKEMON.type = {"dark", "air"}
POKEMON.species = "Pokémon Obscurité"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["fairy"] = false,
    ["rock"] = false,
    ["psychic"] = true,
    ["ground"] = true,
    ["plant"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

