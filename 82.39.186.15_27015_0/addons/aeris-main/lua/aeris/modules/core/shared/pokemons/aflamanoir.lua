-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/aflamanoir.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "aflamanoir"
POKEMON.name = "Aflamanoir"
POKEMON.model = "models/aeris/swsh/aflamanoir.mdl"
POKEMON.description = "Il aspire de l’air par la queue et entretient un brasier dans son corps. C’est le prédateur des Fermite."
POKEMON.tall = 1.4
POKEMON.weight = 58.0
POKEMON.hp = 142
POKEMON.type = "fire"
POKEMON.species = "Pokémon Tamanoir"
POKEMON.defenses = {
    ["rock"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["ice"] = true,
    ["steel"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

