-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/palkia.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "palkia"
POKEMON.name = "Palkia"
POKEMON.model = "models/aeris/pokemon/palkia/palkia.mdl"
POKEMON.description = "On dit que la stabilité de l’espace est maintenue par le souffle de ce Pokémon légendaire de Sinnoh."
POKEMON.tall = 4.2
POKEMON.weight = 336.0
POKEMON.hp = 145
POKEMON.type = {"water", "dragon"}
POKEMON.species = "Pokémon Espace"
POKEMON.defenses = {
    ["dragon"] = false,
    ["fairy"] = false,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

