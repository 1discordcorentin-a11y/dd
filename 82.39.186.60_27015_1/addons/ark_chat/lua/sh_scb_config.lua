-- oink.industries
-- lua source: addons/ark_chat/lua/sh_scb_config.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if SCB_LOADED then return end

local config = scb.config

config.chatbox_title = "SERVER_NAME [PLAYER_COUNT joueurs]"

config.timestamps_format = "%H:%M:%S"

config.parse_in_chat = true

config.hide_language_sign = true

config.enable_custom_join_messages = false

config.enable_custom_leave_messages = false

config.enable_avatars = true

config.permissions = {

	-- PAR RANG UNIQUEMENT. La liste portait aussi trois SteamID64, dont celui
	-- d'exemple livre avec SCB : des comptes sans aucun rang y geraient les
	-- emojis et les tags de tout le serveur, et ce fichier partage les montrait
	-- a chaque client.
	menu = {
		"superadmin",
	},

	rainbow = {
		"superadmin",
		"admin",
		"VIP"
	},

	flashing = {
		"superadmin",
	},

	colored_texts = {
		"superadmin",
		"admin",
		"VIP"
	},

	custom_emojis = {
		true,
		"superadmin",
	}
}

config.colors = {
	red = "f44336",
	pink = "E91E63",
	purple = "9C27B0",
	blue = "1773c4",
	cyan = "00BCD4",
	green = "4CAF50",
	yellow = "FFEB3B",
	orange = "FF9800",
	brown = "7b5804",
	grey = "9E9E9E",
	white = "E0E0E0",
	black = "080808"
}

scb.language = {
	save = "Sauvegarder",
	cancel = "Annuler",
	edit = "Modifier",
	search = "Rechercher...",
	team = "Team",
	dead = "*MORT* ",
	console = "Console",
	remove = "Supprimer",

	type_something = "écrivez quelquechose...",

	settings_title = "Paramètres",

	client_title = "Client",
	tags_title = "Tags",
	emojis_title = "Emojis",

	show_avatars = "Show avatars",
	show_time = "Show timestapms",
	disable_rainbow = "Disable rainbow colors",
	disable_flashing = "Disable flashing texts",
	blur_theme = "Blur theme",
	join_messages = "Join/Disconnect messages",
	scale = "Scale",
	messages_fade = "Messages fade out time",
	max_messages = "Max messages",
	reset_size = "Reset chatbox size",
	reset_position = "Reset chatbox position",
	clear_reload = "Clear & Reload images (can fix problems if some images are outdated or not loading)",

	add_tag = "Add Tag",
	tag_owner = "SteamID/SteamID64/Rank",
	tag = "Tag",

	add_emoji = "Add Emoji",
	emoji_name = "Name",
	emoji_url = "URL",

	copy_text = "Copy Text",
	copy_message = "Copy Message",
	copy_steamid = "Copy Steamid",
	copy_steamid64 = "Copy Steamid64",
	show_profile = "Show Player Profile",
	copy_time = "Copy Message Time",
	copy_url = "Copy URL",

	bot_joined = "{#1773c4 NAME} a rejoint le serveur",
	bot_left = "{#f44336 NAME} a quitté le serveur",

	player_connecting = "{#1773c4 NAME} est en train de nous rejoindre",
	player_left = "{#f44336 NAME} nous a quitté: REASON",
}

