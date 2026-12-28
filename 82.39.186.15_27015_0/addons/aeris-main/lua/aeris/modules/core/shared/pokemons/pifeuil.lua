-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pifeuil.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pifeuil"
POKEMON.name = "Pifeuil"
POKEMON.model = "models/aeris/swsh/pifeuil.mdl"
POKEMON.description = "Le son de sa flûte d’herbe déstabilise l’auditeur. Il vit au plus profond des forêts."
POKEMON.tall = 1.0
POKEMON.weight = 28.0
POKEMON.hp = 135
POKEMON.type = {"plant", "dark"}
POKEMON.species = "Pokémon Malin"
POKEMON.defenses = {
    ["poison"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["fight"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

