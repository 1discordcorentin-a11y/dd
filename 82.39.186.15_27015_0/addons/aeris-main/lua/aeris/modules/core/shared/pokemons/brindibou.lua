-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/brindibou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "brindibou"
POKEMON.name = "Brindibou"
POKEMON.model = "models/aeris/swsh/brindibou.mdl"
POKEMON.description = "Ce Pokémon ne baisse jamais sa garde. Pendant la journée, il accumule de l’énergie par photosynthèse, pour mieux agir la nuit venue."
POKEMON.tall = 0.3
POKEMON.weight = 1.5
POKEMON.hp = 134
POKEMON.type = {"plant", "air"}
POKEMON.species = "Pokémon Plumefeuille"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["ground"] = true,
    ["plant"] = true,
    ["water"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

