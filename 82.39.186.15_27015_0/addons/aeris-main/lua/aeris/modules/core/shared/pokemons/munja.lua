-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/munja.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "munja"
POKEMON.name = "Munja"
POKEMON.model = "models/aeris/swsh/munja.mdl"
POKEMON.description = "Une carapace d’insecte laissée à l’abandon. On dit qu’il vole l’âme de celui qui regarde à l’intérieur."
POKEMON.tall = 0.8
POKEMON.weight = 1.2
POKEMON.hp = 100
POKEMON.type = {"insect", "ghost"}
POKEMON.species = "Pokémon Exuvie"
POKEMON.defenses = {
    ["dark"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["plant"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

