-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lanturn.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lanturn"
POKEMON.name = "Lanturn"
POKEMON.model = "models/aeris/swsh/lanturn.mdl"
POKEMON.description = "La lumière de Lanturn surgit des profondeurs. On le surnomme “étoile des profondeurs”."
POKEMON.tall = 1.2
POKEMON.weight = 22.5
POKEMON.hp = 162
POKEMON.type = {"water", "electrik"}
POKEMON.species = "Pokémon Lumière"
POKEMON.defenses = {
    ["ground"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["air"] = true,
    ["fire"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

