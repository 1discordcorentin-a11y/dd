-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/drackhaus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "drackhaus"
POKEMON.name = "Drackhaus"
POKEMON.model = "models/aeris/pokemon/drackhaus/drackhaus.mdl"
POKEMON.description = "Ses cellules ont commencé à changer dans sa robuste coquille. Il la perd en évoluant."
POKEMON.tall = 1.1
POKEMON.weight = 110.5
POKEMON.hp = 132
POKEMON.type = "dragon"
POKEMON.species = "Pokémon Endurant"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["fire"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

