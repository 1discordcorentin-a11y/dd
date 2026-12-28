-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/silvallie.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "silvallie"
POKEMON.name = "Silvallié"
POKEMON.model = "models/aeris/swsh/silvallie.mdl"
POKEMON.description = "La confiance qu’il place en son Dresseur a réveillé ses pouvoirs. Il est à présent capable de changer de type à loisir durant le combat."
POKEMON.tall = 2.3
POKEMON.weight = 100.5
POKEMON.hp = 148
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Multigénome"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

