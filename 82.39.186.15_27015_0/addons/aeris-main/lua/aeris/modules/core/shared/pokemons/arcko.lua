-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/arcko.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "arcko"
POKEMON.name = "Arcko"
POKEMON.model = "models/aeris/pokemon/arcko/arcko.mdl"
POKEMON.description = "Ses plantes de pieds sont couvertes d’épines lui permettant de marcher au mur et au plafond."
POKEMON.tall = 0.5
POKEMON.weight = 5.0
POKEMON.hp = 120
POKEMON.type = "plant"
POKEMON.species = "Pokémon Bois Gecko"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["poison"] = false,
    ["insect"] = false,
    ["plant"] = true,
    ["electrik"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

