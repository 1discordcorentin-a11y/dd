-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/carapagos.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "carapagos"
POKEMON.name = "Carapagos"
POKEMON.model = "models/aeris/pokemon/carapagos/carapagos.mdl"
POKEMON.description = "Il a été recréé à partir d’un fossile préhistorique. Il peut plonger jusqu’à 1 000 mètres de profondeur."
POKEMON.tall = 0.7
POKEMON.weight = 16.5
POKEMON.hp = 127
POKEMON.type = {"water", "rock"}
POKEMON.species = "Pokémon Tortantique"
POKEMON.defenses = {
    ["plant"] = false,
    ["ground"] = false,
    ["fight"] = false,
    ["electrik"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["ice"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

