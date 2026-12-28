-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/postprocess/client/config.lua
Aeris.PostProcess.Config = {
	MaxSaved = 6,
	MaxNameLength = 18,

	Effects = {
		{
			id = "colors",
			name = "Couleurs",
			params = {
				{id = "brightness", name = "Luminosité", min = -100, max = 100, default = 0},
				{id = "contrast", name = "Contraste", min = -100, max = 100, default = 0},
				{id = "saturation", name = "Saturation", min = -100, max = 100, default = 0},
				{id = "temperature", name = "Température", min = -100, max = 100, default = 0},
				{id = "tint", name = "Teinte (vert / magenta)", min = -100, max = 100, default = 0}
			}
		},
		{
			id = "bloom",
			name = "Halo lumineux",
			params = {
				{id = "intensity", name = "Intensité", min = 0, max = 100, default = 35},
				{id = "threshold", name = "Seuil de lumière", min = 0, max = 100, default = 75},
				{id = "size", name = "Étendue", min = 0, max = 100, default = 40}
			}
		},
		{
			id = "sunbeams",
			name = "Rayons du soleil",
			params = {
				{id = "intensity", name = "Intensité", min = 0, max = 100, default = 40},
				{id = "size", name = "Taille du soleil", min = 0, max = 100, default = 40}
			}
		},
		{
			id = "sharpen",
			name = "Netteté",
			params = {
				{id = "strength", name = "Force", min = 0, max = 100, default = 30},
				{id = "radius", name = "Épaisseur des contours", min = 0, max = 100, default = 20}
			}
		},
		{
			id = "vignette",
			name = "Vignette",
			params = {
				{id = "intensity", name = "Intensité", min = 0, max = 100, default = 60},
				{id = "size", name = "Étendue", min = 0, max = 100, default = 40}
			}
		},
		{
			id = "focus",
			name = "Mise au point",
			params = {
				{id = "intensity", name = "Flou", min = 0, max = 100, default = 70},
				{id = "range", name = "Distance de détection", min = 0, max = 100, default = 35},
				{id = "radius", name = "Zone nette", min = 0, max = 100, default = 15}
			}
		},
		{
			id = "motion",
			name = "Flou de mouvement",
			params = {
				{id = "intensity", name = "Intensité", min = 0, max = 100, default = 50},
				{id = "length", name = "Traînée", min = 0, max = 100, default = 50}
			}
		},
		{
			id = "tiltshift",
			name = "Effet miniature",
			params = {
				{id = "intensity", name = "Flou", min = 0, max = 100, default = 50},
				{id = "size", name = "Hauteur des bandes", min = 0, max = 100, default = 60}
			}
		},
		{
			id = "outline",
			name = "Contours dessinés",
			params = {
				{id = "strength", name = "Sensibilité", min = 0, max = 100, default = 60}
			}
		},
		{
			id = "grain",
			name = "Grain de film",
			params = {
				{id = "intensity", name = "Intensité", min = 0, max = 100, default = 35},
				{id = "size", name = "Taille du grain", min = 0, max = 100, default = 25}
			}
		}
	},

	Presets = {
		{
			id = "naturel",
			name = "Naturel",
			effects = {
				colors = {contrast = 8, saturation = 10},
				sharpen = {strength = 20}
			}
		},
		{
			id = "eclatant",
			name = "Éclatant",
			effects = {
				colors = {contrast = 12, saturation = 40},
				bloom = {intensity = 20, threshold = 80},
				sharpen = {strength = 30}
			}
		},
		{
			id = "anime",
			name = "Animé",
			effects = {
				colors = {brightness = 8, saturation = 50, temperature = 10},
				bloom = {intensity = 30, threshold = 75, size = 60},
				sunbeams = {intensity = 30}
			}
		},
		{
			id = "cinema",
			name = "Cinéma",
			effects = {
				colors = {brightness = -6, contrast = 24, saturation = -18, temperature = -14},
				bloom = {intensity = 20, threshold = 75, size = 50},
				vignette = {intensity = 65, size = 50},
				grain = {intensity = 20, size = 20}
			}
		},
		{
			id = "dore",
			name = "Heure dorée",
			effects = {
				colors = {brightness = -8, contrast = 6, saturation = 12, temperature = 60, tint = 6},
				bloom = {intensity = 25, threshold = 70, size = 60},
				sunbeams = {intensity = 40, size = 50},
				vignette = {intensity = 35, size = 35}
			}
		},
		{
			id = "glacial",
			name = "Glacial",
			effects = {
				colors = {contrast = 6, saturation = -25, temperature = -55},
				bloom = {intensity = 15, threshold = 75},
				sharpen = {strength = 25}
			}
		},
		{
			id = "retro",
			name = "Rétro",
			effects = {
				colors = {brightness = 12, contrast = -14, saturation = -40, temperature = 70, tint = -4},
				vignette = {intensity = 60, size = 55},
				grain = {intensity = 45, size = 35}
			}
		},
		{
			id = "noirblanc",
			name = "Noir et blanc",
			effects = {
				colors = {contrast = 12, saturation = -100},
				sharpen = {strength = 20},
				vignette = {intensity = 60, size = 45},
				grain = {intensity = 35, size = 25}
			}
		},
		{
			id = "miniature",
			name = "Miniature",
			effects = {
				colors = {brightness = 4, contrast = 10, saturation = 45},
				tiltshift = {intensity = 60, size = 70}
			}
		},
		{
			id = "bd",
			name = "Bande dessinée",
			effects = {
				colors = {brightness = 6, contrast = 14, saturation = 35},
				outline = {strength = 60}
			}
		}
	}
}

