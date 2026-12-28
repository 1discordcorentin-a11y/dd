-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mistigrix.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mistigrix"
POKEMON.name = "Mistigrix"
POKEMON.model = "models/aeris/swsh/mistigrix.mdl"
POKEMON.description = "S’il se sent menacé, il lève les oreilles et déchaîne un pouvoir psychique capable de réduire en miettes un camion de 10 t."
POKEMON.tall = 0.6
POKEMON.weight = 8.5
POKEMON.hp = 137
POKEMON.type = "psychic"
POKEMON.species = "Pokémon SelfContrôle"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["insect"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

