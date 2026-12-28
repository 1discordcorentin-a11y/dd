-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/blizzaroi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "blizzaroi"
POKEMON.name = "Blizzaroi"
POKEMON.model = "models/aeris/swsh/blizzaroi.mdl"
POKEMON.description = "Il apparaît quand les fleurs des terres enneigées fleurissent et se retire quand elles se fanent."
POKEMON.tall = 2.2
POKEMON.weight = 135.5
POKEMON.hp = 145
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

