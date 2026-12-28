-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lezargus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lezargus"
POKEMON.name = "Lézargus"
POKEMON.model = "models/aeris/swsh/lezargus.mdl"
POKEMON.description = "Il a plus d’un tour dans son sac : il peut tirer des gerbes d’eau du bout de ses doigts et planer dans les airs grâce à ses membranes dorsales."
POKEMON.tall = 1.9
POKEMON.weight = 45.2
POKEMON.hp = 135
POKEMON.type = "water"
POKEMON.species = "Pokémon Agent Secret"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

