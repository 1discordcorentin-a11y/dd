-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sepiatroce.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sepiatroce"
POKEMON.name = "Sepiatroce"
POKEMON.model = "models/aeris/swsh/sepiatroce.mdl"
POKEMON.description = "Doté des pouvoirs hypnotiques les plus puissants du règne des Pokémon, il manipule son adversaire à sa guise."
POKEMON.tall = 1.5
POKEMON.weight = 47.0
POKEMON.hp = 143
POKEMON.type = {"dark", "psychic"}
POKEMON.species = "Pokémon Révolution"
POKEMON.defenses = {
    ["insect"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

