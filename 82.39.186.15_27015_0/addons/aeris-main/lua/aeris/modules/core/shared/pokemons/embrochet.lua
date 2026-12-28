-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/embrochet.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "embrochet"
POKEMON.name = "Embrochet"
POKEMON.model = "models/aeris/swsh/embrochet.mdl"
POKEMON.description = "Sa mâchoire fine et aiguisée fait sa fierté. À peine voit-il le moindre mouvement qu’il fonce dans sa direction."
POKEMON.tall = 0.5
POKEMON.weight = 1.0
POKEMON.hp = 120
POKEMON.type = "water"
POKEMON.species = "Pokémon Fonceur"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

