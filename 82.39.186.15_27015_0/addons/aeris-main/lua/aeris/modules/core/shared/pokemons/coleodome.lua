-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/coleodome.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "coleodome"
POKEMON.name = "Coléodôme"
POKEMON.model = "models/aeris/swsh/coleodome.mdl"
POKEMON.description = "Il ne bouge presque pas, mais il est bien vivant. On dit qu’il aurait découvert ses pouvoirs psychiques à force de jeûner dans sa coquille."
POKEMON.tall = 0.4
POKEMON.weight = 19.5
POKEMON.hp = 125
POKEMON.type = {"insect", "psychic"}
POKEMON.species = "Pokémon Radôme"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["fight"] = true,
    ["psychic"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

