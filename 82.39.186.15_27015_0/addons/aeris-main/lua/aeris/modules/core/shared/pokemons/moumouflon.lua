-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/moumouflon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "moumouflon"
POKEMON.name = "Moumouflon"
POKEMON.model = "models/aeris/swsh/moumouflon.mdl"
POKEMON.description = "La texture de sa laine est si élastique que la surface des tapis fabriqués avec ce matériau est aussi rebondissante que celle d’un trampoline."
POKEMON.tall = 1.3
POKEMON.weight = 43.0
POKEMON.hp = 136
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Mouton"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

