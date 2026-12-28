-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/salarsen.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "salarsen"
POKEMON.name = "Salarsen"
POKEMON.model = "models/aeris/swsh/salarsen.mdl"
POKEMON.description = "Lorsqu’il gratte l’excroissance sur son ventre pour produire de l’électricité, on peut entendre un son similaire à celui d’une guitare."
POKEMON.tall = 1.6
POKEMON.weight = 40.0
POKEMON.hp = 138
POKEMON.type = {"electrik", "poison"}
POKEMON.species = "Pokémon Punk"
POKEMON.defenses = {
    ["ground"] = false,
    ["psychic"] = false,
    ["air"] = true,
    ["electrik"] = true,
    ["insect"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

