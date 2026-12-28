-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/wattapik.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "wattapik"
POKEMON.name = "Wattapik"
POKEMON.model = "models/aeris/swsh/wattapik.mdl"
POKEMON.description = "Il libère de l’électricité depuis la pointe de ses épines, et se nourrit des algues accrochées aux rochers en les arrachant avec ses dents aiguisées."
POKEMON.tall = 0.3
POKEMON.weight = 1.0
POKEMON.hp = 124
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Oursin"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

