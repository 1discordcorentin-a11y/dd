-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nenupiot.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nenupiot"
POKEMON.name = "Nénupiot"
POKEMON.model = "models/aeris/swsh/nenupiot.mdl"
POKEMON.description = "Il ressemble à une plante aquatique et fait la navette pour les Pokémon qui ne savent pas nager."
POKEMON.tall = 0.5
POKEMON.weight = 2.6
POKEMON.hp = 120
POKEMON.type = {"water", "plant"}
POKEMON.species = "Pokémon Aquaplante"
POKEMON.defenses = {
    ["poison"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

