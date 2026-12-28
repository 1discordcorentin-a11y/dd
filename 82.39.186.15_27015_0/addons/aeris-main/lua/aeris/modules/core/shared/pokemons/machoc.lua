-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/machoc.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "machoc"
POKEMON.name = "Machoc"
POKEMON.model = "models/aeris/swsh/machoc.mdl"
POKEMON.description = "Malgré sa petite taille, sa force lui permet de soulever plusieurs Racaillou à la fois."
POKEMON.tall = 0.8
POKEMON.weight = 19.5
POKEMON.hp = 135
POKEMON.type = "fight"
POKEMON.species = "Pokémon Colosse"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

