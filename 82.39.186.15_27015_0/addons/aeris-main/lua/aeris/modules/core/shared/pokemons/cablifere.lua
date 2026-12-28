-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cablifere.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cablifere"
POKEMON.name = "Câblifère"
POKEMON.model = "models/aeris/pokemon/cablifere/cablifere.mdl"
POKEMON.description = "L’une des mystérieuses Ultra-Chimères. On l’aurait vue émettre une formidable quantité d’électricité autour d’elle."
POKEMON.tall = 3.8
POKEMON.weight = 100.0
POKEMON.hp = 142
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Luminaire"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

