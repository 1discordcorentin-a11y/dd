-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mateloutre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mateloutre"
POKEMON.name = "Mateloutre"
POKEMON.model = "models/aeris/pokemon/mateloutre/mateloutre.mdl"
POKEMON.description = "L’apprentissage de sa technique de combat, qui utilise élégamment ses deux coupillages, est extrêmement rigoureux."
POKEMON.tall = 0.8
POKEMON.weight = 24.5
POKEMON.hp = 138
POKEMON.type = "water"
POKEMON.species = "Pokémon Entraînement"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

