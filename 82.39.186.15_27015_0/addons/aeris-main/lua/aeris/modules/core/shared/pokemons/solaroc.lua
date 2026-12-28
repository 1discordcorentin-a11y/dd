-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/solaroc.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "solaroc"
POKEMON.name = "Solaroc"
POKEMON.model = "models/aeris/swsh/solaroc.mdl"
POKEMON.description = "Le bruit court que cette nouvelle espèce vient du soleil. Il produit de la lumière en tournoyant."
POKEMON.tall = 1.2
POKEMON.weight = 154.0
POKEMON.hp = 145
POKEMON.type = {"rock", "psychic"}
POKEMON.species = "Pokémon Météorite"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["water"] = false,
    ["insect"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["psychic"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

