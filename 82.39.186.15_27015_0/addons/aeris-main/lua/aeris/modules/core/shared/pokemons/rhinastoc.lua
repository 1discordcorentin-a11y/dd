-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rhinastoc.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rhinastoc"
POKEMON.name = "Rhinastoc"
POKEMON.model = "models/aeris/swsh/rhinastoc.mdl"
POKEMON.description = "Il peut lancer des pierres à une vitesse saisissante en bandant et relâchant ses muscles en un éclair."
POKEMON.tall = 2.4
POKEMON.weight = 282.8
POKEMON.hp = 158
POKEMON.type = {"ground", "rock"}
POKEMON.species = "Pokémon Perceur"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["neutral"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

