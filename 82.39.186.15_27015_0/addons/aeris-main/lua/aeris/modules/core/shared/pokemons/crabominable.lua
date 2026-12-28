-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crabominable.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crabominable"
POKEMON.name = "Crabominable"
POKEMON.model = "models/aeris/pokemon/crabominable/crabominable.mdl"
POKEMON.description = "Il rêvait d’atteindre le sommet d’un pic enneigé, mais s’est égaré en chemin. Il a dû évoluer pour survivre au froid et a acquis un pelage fourni."
POKEMON.tall = 1.7
POKEMON.weight = 180.0
POKEMON.hp = 148
POKEMON.type = {"fight", "ice"}
POKEMON.species = "Pokémon Crabe Velu"
POKEMON.defenses = {
    ["air"] = false,
    ["psychic"] = false,
    ["fight"] = false,
    ["fire"] = false,
    ["ice"] = true,
    ["dark"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

