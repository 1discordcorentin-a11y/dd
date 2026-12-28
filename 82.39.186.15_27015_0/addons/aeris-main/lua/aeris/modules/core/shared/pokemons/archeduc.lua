-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/archeduc.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "archeduc"
POKEMON.name = "Archéduc"
POKEMON.model = "models/aeris/swsh/archeduc.mdl"
POKEMON.description = "Les plumes de ses ailes lui servent de flèches. Sa précision au tir est si grande qu’il peut atteindre un gravillon à 100 m."
POKEMON.tall = 1.6
POKEMON.weight = 36.6
POKEMON.hp = 139
POKEMON.type = {"plant", "ghost"}
POKEMON.species = "Pokémon Plumeflèche"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["plant"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

