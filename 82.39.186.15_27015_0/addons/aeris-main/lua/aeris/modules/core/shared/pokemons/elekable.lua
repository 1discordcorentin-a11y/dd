-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/elekable.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "elekable"
POKEMON.name = "Élekable"
POKEMON.model = "models/aeris/pokemon/elekable/elekable.mdl"
POKEMON.description = "Encaissant les attaques, il vient toucher l’ennemi de ses queues et lui inflige une forte décharge."
POKEMON.tall = 1.8
POKEMON.weight = 138.6
POKEMON.hp = 138
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Foudrélec"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

