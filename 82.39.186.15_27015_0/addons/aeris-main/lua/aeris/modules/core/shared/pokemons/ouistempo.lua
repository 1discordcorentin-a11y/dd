-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ouistempo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ouistempo"
POKEMON.name = "Ouistempo"
POKEMON.model = "models/aeris/swsh/ouistempo.mdl"
POKEMON.description = "Le rythme qu’il crée en tapant avec son bâton très spécial génère des ondes sonores qui ont le pouvoir de vivifier les plantes."
POKEMON.tall = 0.3
POKEMON.weight = 5.0
POKEMON.hp = 125
POKEMON.type = "plant"
POKEMON.species = "Pokémon Chimpanzé"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

