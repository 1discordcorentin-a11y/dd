-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/croaporal.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "croaporal"
POKEMON.name = "Croâporal"
POKEMON.model = "models/aeris/pokemon/croaporal/croaporal.mdl"
POKEMON.description = "Il est capable de lancer des pierres recouvertes de mousse avec une précision suffisante pour toucher une canette vide à 30 m."
POKEMON.tall = 0.6
POKEMON.weight = 10.9
POKEMON.hp = 127
POKEMON.type = "water"
POKEMON.species = "Pokémon Crapobulle"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

