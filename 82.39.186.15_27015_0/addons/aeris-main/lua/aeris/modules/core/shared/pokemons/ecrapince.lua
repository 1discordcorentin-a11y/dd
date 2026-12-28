-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ecrapince.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ecrapince"
POKEMON.name = "Écrapince"
POKEMON.model = "models/aeris/swsh/ecrapince.mdl"
POKEMON.description = "Sa nature robuste lui permet de vivre sur n’importe quel terrain. Ses pinces ne lâchent jamais prise."
POKEMON.tall = 0.6
POKEMON.weight = 11.5
POKEMON.hp = 122
POKEMON.type = "water"
POKEMON.species = "Pokémon Brute"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

