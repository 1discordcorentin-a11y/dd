-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zeblitz.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zeblitz"
POKEMON.name = "Zéblitz"
POKEMON.model = "models/aeris/pokemon/zeblitz/zeblitz.mdl"
POKEMON.description = "Il réagit à la vitesse de l’éclair. Lorsqu’il est en plein galop, on peut entendre le grondement du tonnerre."
POKEMON.tall = 1.6
POKEMON.weight = 79.5
POKEMON.hp = 138
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Foudrélec"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

