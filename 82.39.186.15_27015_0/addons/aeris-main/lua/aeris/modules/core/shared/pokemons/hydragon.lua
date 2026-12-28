-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hydragon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hydragon"
POKEMON.name = "Hydragon"
POKEMON.model = "models/aeris/swsh/hydragon.mdl"
POKEMON.description = "La force de ses pattes et de ses mâchoires le rendait presque invincible, mais à trop chasser ses proies, celles-ci ont disparu, et lui avec."
POKEMON.tall = 2.3
POKEMON.weight = 215.0
POKEMON.hp = 145
POKEMON.type = {"water", "dragon"}
POKEMON.species = "Pokémon Fossile"
POKEMON.defenses = {
    ["dragon"] = false,
    ["fairy"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

