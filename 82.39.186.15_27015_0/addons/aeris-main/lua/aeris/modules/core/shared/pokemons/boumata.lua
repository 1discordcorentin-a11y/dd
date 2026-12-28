-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/boumata.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "boumata"
POKEMON.name = "Boumata"
POKEMON.model = "models/aeris/swsh/boumata.mdl"
POKEMON.description = "Sa carapace est très instable. Si on la heurte par mégarde, elle explose. Le creux sur son ventre est son point faible."
POKEMON.tall = 2.0
POKEMON.weight = 212.0
POKEMON.hp = 130
POKEMON.type = {"fire", "dragon"}
POKEMON.species = "Pokémon Tortue Boum"
POKEMON.defenses = {
    ["dragon"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["insect"] = true,
    ["fire"] = true,
    ["electrik"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

