-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/iguolta.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "iguolta"
POKEMON.name = "Iguolta"
POKEMON.model = "models/aeris/swsh/iguolta.mdl"
POKEMON.description = "L’électricité que produit un seul Iguolta en agitant sa collerette suffit à alimenter un immeuble entier."
POKEMON.tall = 1.0
POKEMON.weight = 21.0
POKEMON.hp = 131
POKEMON.type = {"electrik", "neutral"}
POKEMON.species = "Pokémon Générateur"
POKEMON.defenses = {
    ["fight"] = false,
    ["ground"] = false,
    ["ghost"] = true,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

