-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/felinferno.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "felinferno"
POKEMON.name = "Félinferno"
POKEMON.model = "models/aeris/swsh/felinferno.mdl"
POKEMON.description = "Un Pokémon brutal qui n’en fait qu’à sa tête. Selon son humeur du moment, il lui arrive d’ignorer sciemment les ordres de son Dresseur."
POKEMON.tall = 1.8
POKEMON.weight = 83.0
POKEMON.hp = 148
POKEMON.type = {"fire", "dark"}
POKEMON.species = "Pokémon Vil Catcheur"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["plant"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

