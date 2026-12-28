-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/onix.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "onix"
POKEMON.name = "Onix"
POKEMON.model = "models/aeris/swsh/onix.mdl"
POKEMON.description = "Il se nourrit des pierres qu’il rencontre en creusant le sol. Il peut creuser à 80 km/h!"
POKEMON.tall = 8.8
POKEMON.weight = 210.0
POKEMON.hp = 118
POKEMON.type = {"rock", "ground"}
POKEMON.species = "Pokémon Serpenroc"
POKEMON.defenses = {
    ["ice"] = false,
    ["steel"] = false,
    ["ground"] = false,
    ["fight"] = false,
    ["electrik"] = true,
    ["air"] = true,
    ["neutral"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

