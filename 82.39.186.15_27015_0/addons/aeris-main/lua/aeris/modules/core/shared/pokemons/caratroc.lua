-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/caratroc.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "caratroc"
POKEMON.name = "Caratroc"
POKEMON.model = "models/aeris/swsh/caratroc.mdl"
POKEMON.description = "Il stocke des Baies sous sa carapace. Elles fermentent et produisent des jus délicieux."
POKEMON.tall = 0.6
POKEMON.weight = 20.5
POKEMON.hp = 110
POKEMON.type = {"insect", "rock"}
POKEMON.species = "Pokémon Pourri"
POKEMON.defenses = {
    ["steel"] = false,
    ["water"] = false,
    ["rock"] = false,
    ["neutral"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

