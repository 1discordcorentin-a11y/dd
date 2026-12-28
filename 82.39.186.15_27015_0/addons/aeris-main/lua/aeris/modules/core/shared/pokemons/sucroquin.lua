-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sucroquin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sucroquin"
POKEMON.name = "Sucroquin"
POKEMON.model = "models/aeris/swsh/sucroquin.mdl"
POKEMON.description = "Il immobilise son adversaire à l’aide de filaments blancs, sucrés et collants qui ressemblent à de la barbe à papa."
POKEMON.tall = 0.4
POKEMON.weight = 3.5
POKEMON.hp = 131
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Confiserie"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

