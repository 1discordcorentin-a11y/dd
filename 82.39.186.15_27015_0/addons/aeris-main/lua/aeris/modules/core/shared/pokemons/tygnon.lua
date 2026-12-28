-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tygnon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tygnon"
POKEMON.name = "Tygnon"
POKEMON.model = "models/aeris/swsh/tygnon.mdl"
POKEMON.description = "Même le béton cède sous ses poings dévastateurs. Au combat, il s’essouffle au bout de 3 minutes."
POKEMON.tall = 1.4
POKEMON.weight = 50.2
POKEMON.hp = 125
POKEMON.type = "fight"
POKEMON.species = "Pokémon Puncheur"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

