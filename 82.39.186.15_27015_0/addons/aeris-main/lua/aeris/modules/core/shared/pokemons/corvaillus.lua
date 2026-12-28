-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/corvaillus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "corvaillus"
POKEMON.name = "Corvaillus"
POKEMON.model = "models/aeris/swsh/corvaillus.mdl"
POKEMON.description = "Il n’a aucun rival dans le ciel de Galar. L’aspect intimidant de son corps d’acier noir et lustré inspire la crainte chez ses ennemis."
POKEMON.tall = 2.2
POKEMON.weight = 75.0
POKEMON.hp = 149
POKEMON.type = {"air", "steel"}
POKEMON.species = "Pokémon Corbeau"
POKEMON.defenses = {
    ["fire"] = false,
    ["electrik"] = false,
    ["poison"] = true,
    ["ground"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

