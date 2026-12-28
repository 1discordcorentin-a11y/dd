-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/blizzi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "blizzi"
POKEMON.name = "Blizzi"
POKEMON.model = "models/aeris/swsh/blizzi.mdl"
POKEMON.description = "Il plante ses pieds dans la neige des montagnes où il vit pour absorber l’air froid et l’humidité."
POKEMON.tall = 1.0
POKEMON.weight = 50.5
POKEMON.hp = 130
POKEMON.type = {"plant", "ice"}
POKEMON.species = "Pokémon Arbregelé"
POKEMON.defenses = {
    ["poison"] = false,
    ["fight"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

