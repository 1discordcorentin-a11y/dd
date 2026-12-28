-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tournegrin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tournegrin"
POKEMON.name = "Tournegrin"
POKEMON.model = "models/aeris/pokemon/tournegrin/tournegrin.mdl"
POKEMON.description = "Il tombe du ciel sans crier gare en matinée. On en croise énormément l’année suivant un été froid."
POKEMON.tall = 0.3
POKEMON.weight = 1.8
POKEMON.hp = 115
POKEMON.type = "plant"
POKEMON.species = "Pokémon Graine"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

