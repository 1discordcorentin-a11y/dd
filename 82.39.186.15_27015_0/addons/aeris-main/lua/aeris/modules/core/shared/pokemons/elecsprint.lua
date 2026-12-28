-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/elecsprint.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "elecsprint"
POKEMON.name = "Élecsprint"
POKEMON.model = "models/aeris/swsh/elecsprint.mdl"
POKEMON.description = "Il libère l’électricité par sa crinière. Il crée un nuage d’orage pour appeler la foudre."
POKEMON.tall = 1.5
POKEMON.weight = 40.2
POKEMON.hp = 135
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Décharge"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

