-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/palarticho.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "palarticho"
POKEMON.name = "Palarticho"
POKEMON.model = "models/aeris/swsh/palarticho.mdl"
POKEMON.description = "Seuls les Canarticho ayant survécu à de nombreux combats atteignent ce stade d’évolution. Si son poireau se flétrit, il se retire du champ de bataille."
POKEMON.tall = 0.8
POKEMON.weight = 117.0
POKEMON.hp = 131
POKEMON.type = "fight"
POKEMON.species = "Pokémon Canard Fou"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

