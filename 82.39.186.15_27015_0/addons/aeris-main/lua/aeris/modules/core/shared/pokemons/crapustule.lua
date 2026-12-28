-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crapustule.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crapustule"
POKEMON.name = "Crapustule"
POKEMON.model = "models/aeris/swsh/crapustule.mdl"
POKEMON.description = "Il fait gicler un liquide paralysant des pustules sur sa tête, et attaque ses ennemis à coups de vibrations."
POKEMON.tall = 1.5
POKEMON.weight = 62.0
POKEMON.hp = 152
POKEMON.type = {"water", "ground"}
POKEMON.species = "Pokémon Vibration"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = true,
    ["steel"] = true,
    ["poison"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

