-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/krabby.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "krabby"
POKEMON.name = "Krabby"
POKEMON.model = "models/aeris/swsh/krabby.mdl"
POKEMON.description = "Il creuse son terrier sur des plages sablonneuses. Ses pinces repoussent si on les brise."
POKEMON.tall = 0.4
POKEMON.weight = 6.5
POKEMON.hp = 115
POKEMON.type = "water"
POKEMON.species = "Pokémon Doux Crabe"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

