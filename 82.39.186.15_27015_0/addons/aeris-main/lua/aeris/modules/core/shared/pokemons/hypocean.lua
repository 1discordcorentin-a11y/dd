-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hypocean.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hypocean"
POKEMON.name = "Hypocéan"
POKEMON.model = "models/aeris/pokemon/hypocean/hypocean.mdl"
POKEMON.description = "Son épine dorsale le protège. Ses os et ses nageoires sont très prisés en médecine traditionnelle."
POKEMON.tall = 1.2
POKEMON.weight = 25.0
POKEMON.hp = 128
POKEMON.type = "water"
POKEMON.species = "Pokémon Dragon"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

