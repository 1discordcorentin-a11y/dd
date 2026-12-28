-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sinistrail.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sinistrail"
POKEMON.name = "Sinistrail"
POKEMON.model = "models/aeris/swsh/sinistrail.mdl"
POKEMON.description = "Avec un bon coup d’ancre bien senti, il peut même assommer un Wailord. Son véritable corps est la partie composée de limon."
POKEMON.tall = 3.9
POKEMON.weight = 210.0
POKEMON.hp = 135
POKEMON.type = {"ghost", "plant"}
POKEMON.species = "Pokémon Varech"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["air"] = false,
    ["fire"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["plant"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

