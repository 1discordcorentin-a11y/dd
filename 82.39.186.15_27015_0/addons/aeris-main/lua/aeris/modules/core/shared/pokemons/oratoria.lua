-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/oratoria.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "oratoria"
POKEMON.name = "Oratoria"
POKEMON.model = "models/aeris/swsh/oratoria.mdl"
POKEMON.description = "Il contrôle ses ballons d’eau par son chant, dont la mélodie, apprise auprès de ses semblables, se transmet de génération en génération."
POKEMON.tall = 1.8
POKEMON.weight = 44.0
POKEMON.hp = 140
POKEMON.type = {"water", "fairy"}
POKEMON.species = "Pokémon Soliste"
POKEMON.defenses = {
    ["plant"] = false,
    ["poison"] = false,
    ["electrik"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["ice"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

