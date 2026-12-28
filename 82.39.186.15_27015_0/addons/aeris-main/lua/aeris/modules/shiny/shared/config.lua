-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shiny/shared/config.lua
Aeris.Shiny.Config = {
	Categories = {
		normal = {
			name = "Normal",
			color = Color(28, 123, 236)
		},
		shiny = {
			name = "Shiny",
			color = Color(242, 165, 22),
			obtain = "À prendre dans la boutique du site, puis ouvrez un ticket sur notre Discord.",
			empty = "Pas encore de version shiny pour ce Pokémon."
		},
		custom = {
			name = "Perso",
			color = Color(139, 79, 224),
			empty = "Aucun skin perso. Le staff le crée sur mesure pour un seul joueur."
		},
		event = {
			name = "Évènement",
			color = Color(47, 174, 106),
			obtain = "À gagner pendant l'évènement.",
			empty = "Aucun skin d'évènement pour ce Pokémon pour le moment."
		}
	},
	EventSkins = {}
}

