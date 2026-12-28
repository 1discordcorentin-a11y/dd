-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cacnea.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cacnea"
POKEMON.name = "Cacnea"
POKEMON.model = "models/aeris/pokemon/cacnea/cacnea.mdl"
POKEMON.description = "En stockant l’eau dans son corps, cet habitant du désert peut  survivre 30 jours sans boire."
POKEMON.tall = 0.4
POKEMON.weight = 51.3
POKEMON.hp = 125
POKEMON.type = "plant"
POKEMON.species = "Pokémon Cactus"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["poison"] = false,
    ["insect"] = false,
    ["plant"] = true,
    ["electrik"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

