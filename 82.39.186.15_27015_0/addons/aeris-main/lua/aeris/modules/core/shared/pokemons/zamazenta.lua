-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zamazenta.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zamazenta"
POKEMON.name = "Zamazenta"
POKEMON.model = "models/aeris/swsh/zamazenta.mdl"
POKEMON.description = "Ce Pokémon sauva autrefois Galar en joignant ses forces à celles du roi des Hommes. Il absorbe du métal quand il passe au combat."
POKEMON.tall = 2.9
POKEMON.weight = 210.0
POKEMON.hp = 146
POKEMON.type = "fight"
POKEMON.species = "Pokémon Valeureux"
POKEMON.defenses = {
    ["air"] = false,
    ["fairy"] = false,
    ["psychic"] = false,
    ["rock"] = true,
    ["dark"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

