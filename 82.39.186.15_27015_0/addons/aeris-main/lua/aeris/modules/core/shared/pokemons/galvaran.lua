-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/galvaran.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "galvaran"
POKEMON.name = "Galvaran"
POKEMON.model = "models/aeris/swsh/galvaran.mdl"
POKEMON.description = "Ce Pokémon vit dans le désert. Il n’a pas besoin de se nourrir, car il est capable d’absorber l’énergie du soleil."
POKEMON.tall = 0.5
POKEMON.weight = 6.0
POKEMON.hp = 122
POKEMON.type = {"electrik", "neutral"}
POKEMON.species = "Pokémon Générateur"
POKEMON.defenses = {
    ["fight"] = false,
    ["ground"] = false,
    ["ghost"] = true,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

