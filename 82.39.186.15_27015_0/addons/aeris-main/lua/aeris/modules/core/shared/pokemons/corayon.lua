-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/corayon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "corayon"
POKEMON.name = "Corayon"
POKEMON.model = "models/aeris/swsh/corayon.mdl"
POKEMON.description = "Ses branches repoussent si elles sont brisées. Les plus belles sont offertes aux futures mamans comme porte-bonheurs."
POKEMON.tall = 0.6
POKEMON.weight = 5.0
POKEMON.hp = 132
POKEMON.type = {"water", "rock"}
POKEMON.species = "Pokémon Corail"
POKEMON.defenses = {
    ["plant"] = false,
    ["ground"] = false,
    ["fight"] = false,
    ["electrik"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["ice"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

