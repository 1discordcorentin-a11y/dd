-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/nidoqueen.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "nidoqueen"
POKEMON.name = "Nidoqueen"
POKEMON.model = "models/aeris/pokemon/nidoqueen/nidoqueen.mdl"
POKEMON.description = "Son corps est recouvert d’écailles solides. Il donnera sa vie pour secourir les petits de son terrier."
POKEMON.tall = 1.3
POKEMON.weight = 60.0
POKEMON.hp = 145
POKEMON.type = {"poison", "ground"}
POKEMON.species = "Pokémon Perceur"
POKEMON.defenses = {
    ["ice"] = false,
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

