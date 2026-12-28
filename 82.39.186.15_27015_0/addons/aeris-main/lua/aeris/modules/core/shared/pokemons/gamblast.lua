-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gamblast.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gamblast"
POKEMON.name = "Gamblast"
POKEMON.model = "models/aeris/pokemon/gamblast/gamblast.mdl"
POKEMON.description = "Son énorme pince projette de véritables obus d’eau capables de transpercer la coque d’un pétrolier."
POKEMON.tall = 1.3
POKEMON.weight = 35.3
POKEMON.hp = 136
POKEMON.type = "water"
POKEMON.species = "Pokémon Blaster"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

