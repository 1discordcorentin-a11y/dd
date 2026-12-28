-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hydragla.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hydragla"
POKEMON.name = "Hydragla"
POKEMON.model = "models/aeris/swsh/hydragla.mdl"
POKEMON.description = "Il gèle les alentours pour capturer ses proies, mais comme sa bouche est sur le dessus de sa tête, il a beaucoup de mal à les manger."
POKEMON.tall = 2.0
POKEMON.weight = 175.0
POKEMON.hp = 145
POKEMON.type = {"water", "ice"}
POKEMON.species = "Pokémon Fossile"
POKEMON.defenses = {
    ["plant"] = false,
    ["fight"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ice"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

