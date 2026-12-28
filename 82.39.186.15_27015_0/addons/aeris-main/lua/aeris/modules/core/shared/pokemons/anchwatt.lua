-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/anchwatt.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "anchwatt"
POKEMON.name = "Anchwatt"
POKEMON.model = "models/aeris/pokemon/anchwatt/anchwatt.mdl"
POKEMON.description = "Tout seuls, ils ne dégagent pas beaucoup d’électricité, mais un banc d’Anchwatt produit la même puissance qu’un éclair."
POKEMON.tall = 0.2
POKEMON.weight = 0.3
POKEMON.hp = 118
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Électrophore"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

