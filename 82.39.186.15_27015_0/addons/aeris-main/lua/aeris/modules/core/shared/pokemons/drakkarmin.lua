-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/drakkarmin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "drakkarmin"
POKEMON.name = "Drakkarmin"
POKEMON.model = "models/aeris/pokemon/drakkarmin/drakkarmin.mdl"
POKEMON.description = "Il utilise ses ailes pour emmagasiner la chaleur du soleil. Si la température de son corps baisse, il ne peut plus bouger."
POKEMON.tall = 1.6
POKEMON.weight = 139.0
POKEMON.hp = 138
POKEMON.type = "dragon"
POKEMON.species = "Pokémon Caverne"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["fire"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

