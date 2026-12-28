-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tournicoton.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tournicoton"
POKEMON.name = "Tournicoton"
POKEMON.model = "models/aeris/swsh/tournicoton.mdl"
POKEMON.description = "Quand il plante son unique pied pour absorber la lumière du soleil, ses pétales prennent une couleur éclatante."
POKEMON.tall = 0.4
POKEMON.weight = 2.2
POKEMON.hp = 120
POKEMON.type = "plant"
POKEMON.species = "Pokémon Chef-Fleur"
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

