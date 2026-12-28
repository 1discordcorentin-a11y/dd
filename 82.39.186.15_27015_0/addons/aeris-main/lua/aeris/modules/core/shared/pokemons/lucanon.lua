-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lucanon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lucanon"
POKEMON.name = "Lucanon"
POKEMON.model = "models/aeris/swsh/lucanon.mdl"
POKEMON.description = "Il virevolte dans tous les sens, guettant la faille pour frapper. Il concentre l’électricité dans ses grandes mandibules pour foudroyer l’ennemi."
POKEMON.tall = 1.5
POKEMON.weight = 45.0
POKEMON.hp = 138
POKEMON.type = {"insect", "electrik"}
POKEMON.species = "Pokémon Scarabée"
POKEMON.defenses = {
    ["fire"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["steel"] = true,
    ["electrik"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

