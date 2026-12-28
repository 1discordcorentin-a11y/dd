-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/settings/client/config.lua
local Settings = Aeris.Settings

Settings.Pages = {
	{
		id = "jeu",
		name = "Jeu",
		title = "Jeu et affichage",
		subtitle = "Ce qui s'affiche et comment vous jouez",
		icon = "aeris/phone/icons/types.png",
		fill = function(page) Settings:FillToggles(page) end
	},
	{
		id = "camera",
		name = "Caméra",
		title = "Caméra",
		subtitle = "L'aperçu est en direct à gauche",
		icon = "aeris/phone/icons/camera.png",
		fill = function(page) Aeris.ThirdPerson:FillSettings(page) end
	},
	{
		id = "effets",
		name = "Effets visuels",
		title = "Effets visuels",
		subtitle = "L'aperçu est en direct à gauche",
		icon = "aeris/phone/icons/star.png",
		fill = function(page) Aeris.PostProcess:FillSettings(page) end
	},
	{
		id = "son",
		name = "Son",
		title = "Son",
		subtitle = "Le volume de chaque ambiance",
		icon = "aeris/phone/icons/sound.png",
		fill = function(page) Settings:FillVolumes(page) end
	},
	{
		id = "touches",
		name = "Touches",
		title = "Touches",
		subtitle = "Cliquez sur une case, puis appuyez",
		icon = "aeris/escape/binds_icon.png",
		iconSize = 38,
		fill = function(page) Aeris.Bind:FillSettings(page) end
	}
}

Settings.Toggles = {
	{
		title = "À L'ÉCRAN",
		rows = {
			{
				convar = "aeris_hud_visible",
				name = "Interface du jeu",
				description = "Vie, équipe, carte et autres infos à l'écran"
			},
			{
				convar = "aeris_rappel_touches",
				name = "Rappel des touches",
				description = "Les touches utiles, en petit en bas à droite"
			},
			{
				convar = "aeris_tips",
				name = "Astuces",
				description = "Conseils affichés de temps en temps en haut"
			}
		}
	},
	{
		title = "CHAT",
		rows = {
			{
				convar = "aeris_chat_taille",
				name = "Taille du chat",
				min = Aeris.Chatbox.Config.Size.min,
				max = Aeris.Chatbox.Config.Size.max
			}
		}
	},
	{
		title = "DÉCORS ET EFFETS",
		rows = {
			{
				convar = "aeris_vagues",
				name = "Vagues sur la mer",
				description = "À couper si le jeu est lent près de la Plage"
			},
			{
				convar = "aeris_vol_effets",
				name = "Effets de vol",
				description = "Traînées, poussière et éclaboussures"
			},
			{
				convar = "aeris_biomes",
				name = "Vie des biomes",
				description = "Éruptions, braises, tourbillons, aurores, papillons"
			}
		}
	},
	{
		title = "S'ASSEOIR",
		rows = {
			{
				convar = "sitting_hotkey",
				name = "S'asseoir avec la touche Utiliser",
				description = "Sur un rebord, un muret, une table"
			},
			{
				convar = "sitting_use_walk",
				name = "Demander aussi la touche Marcher",
				description = "Évite de s'asseoir sans le vouloir"
			},
			{
				convar = "sitting_force_left_alt",
				name = "Alt gauche compte comme Marcher",
				description = "Utile si votre touche Marcher est différente"
			},
			{
				convar = "sitting_ground_sit",
				name = "S'asseoir par terre",
				description = "En regardant le sol à ses pieds"
			},
			{
				convar = "sitting_allow_on_me",
				name = "Autoriser à s'asseoir sur moi",
				description = "Les autres joueurs peuvent s'installer sur vous"
			}
		}
	}
}

Settings.Volumes = {
	{
		title = "MONDE",
		rows = {
			{convar = "aeris_ambiance", name = "Ambiance de la map"},
			{convar = "aeris_weather_volume", name = "Météo et nuit"}
		}
	},
	{
		title = "ARÈNES",
		rows = {
			{convar = "aeris_arenes_volume", name = "Épreuves d'arène"},
			{convar = "turffield_volume", name = "Arène Plante"}
		}
	}
}

if AerisArenes.CITY then
	for _, group in ipairs(Settings.Toggles) do
		if group.title ~= "DÉCORS ET EFFETS" then continue end

		table.insert(group.rows, {
			convar = "aeris_nuages",
			name = "Mer de nuages",
			description = "Autour de la ville"
		})
	end
	table.insert(Settings.Volumes[1].rows, {convar = "aeris_ville_musique", name = "Musique de la ville"})
end

