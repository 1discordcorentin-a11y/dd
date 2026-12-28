-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/meteno.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "meteno"
POKEMON.name = "Météno"
POKEMON.model = "models/aeris/pokemon/meteno/meteno.mdl"
POKEMON.description = "Il vivait dans la couche d’ozone, avant que sa carapace, devenue trop lourde, ne finisse par le faire chuter sur la terre ferme."
POKEMON.tall = 0.3
POKEMON.weight = 40.0
POKEMON.hp = 130
POKEMON.type = {"rock", "air"}
POKEMON.species = "Pokémon Météore"
POKEMON.defenses = {
    ["electrik"] = false,
    ["steel"] = false,
    ["water"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["air"] = true,
    ["insect"] = true,
    ["neutral"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

