-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bamboiselle.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bamboiselle"
POKEMON.name = "Bamboiselle"
POKEMON.model = "models/aeris/pokemon/bamboiselle/bamboiselle.mdl"
POKEMON.description = "Une Ultra-Chimère qui a traversé l’Ultra-Brèche. On l’aurait aperçue parcourir le ciel à grande vitesse."
POKEMON.tall = 9.2
POKEMON.weight = 999.9
POKEMON.hp = 148
POKEMON.type = {"steel", "air"}
POKEMON.species = "Pokémon Décollage"
POKEMON.defenses = {
    ["electrik"] = false,
    ["fire"] = false,
    ["poison"] = true,
    ["ground"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

