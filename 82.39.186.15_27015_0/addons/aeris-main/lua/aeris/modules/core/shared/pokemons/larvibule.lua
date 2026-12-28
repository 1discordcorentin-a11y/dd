-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/larvibule.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "larvibule"
POKEMON.name = "Larvibule"
POKEMON.model = "models/aeris/swsh/larvibule.mdl"
POKEMON.description = "Il creuse l’écorce des arbres avec ses robustes mandibules pour en siroter la sève. Il vit en temps normal dans le sol."
POKEMON.tall = 0.4
POKEMON.weight = 4.4
POKEMON.hp = 124
POKEMON.type = "insect"
POKEMON.species = "Pokémon Larve"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

