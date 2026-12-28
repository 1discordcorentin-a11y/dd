-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/luxio.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "luxio"
POKEMON.name = "Luxio"
POKEMON.model = "models/aeris/pokemon/luxio/luxio.mdl"
POKEMON.description = "Le courant qui circule à la pointe de ses griffes est capable de faire perdre connaissance à ses proies."
POKEMON.tall = 0.9
POKEMON.weight = 30.5
POKEMON.hp = 130
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Étincelle"
POKEMON.defenses = {
    ["ground"] = false,
    ["air"] = true,
    ["electrik"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

