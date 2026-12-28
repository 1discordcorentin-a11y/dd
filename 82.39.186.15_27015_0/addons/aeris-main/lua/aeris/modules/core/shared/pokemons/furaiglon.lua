-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/furaiglon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "furaiglon"
POKEMON.name = "Furaiglon"
POKEMON.model = "models/aeris/swsh/furaiglon.mdl"
POKEMON.description = "Il casse les Baies avec ses serres. Il combat courageusement, quelle que soit la force de l’adversaire."
POKEMON.tall = 0.5
POKEMON.weight = 10.5
POKEMON.hp = 135
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Aiglon"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

