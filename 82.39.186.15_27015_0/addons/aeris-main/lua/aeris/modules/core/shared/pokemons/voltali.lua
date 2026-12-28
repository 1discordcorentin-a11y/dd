-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/voltali.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "voltali"
POKEMON.name = "Voltali"
POKEMON.model = "models/aeris/swsh/voltali.mdl"
POKEMON.description = "Face au danger, il fait appel à l’électricité pour dresser ses poils et lancer des décharges."
POKEMON.tall = 0.8
POKEMON.weight = 24.5
POKEMON.hp = 132
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Orage"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

