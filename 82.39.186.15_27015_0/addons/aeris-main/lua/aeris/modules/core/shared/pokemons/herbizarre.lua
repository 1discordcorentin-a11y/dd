-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/herbizarre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "herbizarre"
POKEMON.name = "Herbizarre"
POKEMON.model = "models/aeris/swsh/herbizarre.mdl"
POKEMON.description = "Lorsque le bourgeon sur son dos éclot, il répand un doux parfum pour célébrer sa floraison."
POKEMON.tall = 1.0
POKEMON.weight = 13.0
POKEMON.hp = 130
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Graine"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["fairy"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

