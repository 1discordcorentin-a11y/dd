-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bind/client/constants.lua
Aeris.Bind = Aeris.Bind or {}
Aeris.Bind.Constants = Aeris.Bind.Constants or {}

local CST = Aeris.Bind.Constants

CST["binds"] = {
	{
		convar_name = "aeris_attack_first",
		character = "pokemon",
		default_key = KEY_C,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Première attaque",
		action_id = "aeris_attack_first"
	},
	{
		convar_name = "aeris_attack_second",
		character = "pokemon",
		default_key = KEY_F,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Deuxième attaque",
		action_id = "aeris_attack_second"
	},
	{
		convar_name = "aeris_attack_third",
		character = "pokemon",
		default_key = KEY_E,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Troisième attaque",
		action_id = "aeris_attack_third"
	},
	{
		convar_name = "aeris_attack_fourth",
		character = "pokemon",
		default_key = KEY_G,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Quatrième attaque",
		action_id = "aeris_attack_fourth"
	},
	{
		convar_name = "aeris_bind_menu_key",
		default_key = KEY_B,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 2,
		label = "Menu des binds",
		action_id = "bind_menu_open"
	},
	{
		convar_name = "aeris_thirdperson_key",
		default_key = KEY_F1,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 2,
		label = "Caméra 3e personne",
		action_id = "thirdperson_toggle"
	},
	{
		convar_name = "aeris_music_menu_key",
		default_key = KEY_N,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 2,
		label = "Menu de l'OST Player",
		action_id = "music_menu_toggle"
	},
	{
		convar_name = "aeris_voice_mode_key",
		default_key = KEY_L,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 2,
		label = "Changer le mode de voix",
		action_id = "voice_mode_toggle"
	},
	{
		convar_name = "aeris_inventory_menu_key",
		default_key = KEY_I,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 2,
		label = "Ouvrir l'inventaire",
		action_id = "inventory_open"
	},
	{
		convar_name = "aeris_shop_menu_key",
		default_key = KEY_O,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 2,
		label = "Ouvrir la boutique",
		action_id = "shop_open"
	},
	{
		convar_name = "aeris_fly_toggle_key",
		character = "pokemon",
		default_key = KEY_V,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Activer / désactiver le vol",
		action_id = "aeris_fly_toggle"
	},
	{
		convar_name = "aeris_pokemon_talkmode",
		character = "pokemon",
		default_key = KEY_P,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Parler entre Pokémons",
		action_id = "aeris_pokemon_talkmode"
	},
	{
		convar_name = "aeris_tip_open",
		default_key = KEY_F7,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Ouvrir l'astuce affichée",
		action_id = "aeris_tip_open"
	},
	{
		convar_name = "aeris_animation_wheel",
		default_key = KEY_H,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Roue d'animations / émotions",
		action_id = "aeris_animation_wheel"
	},
	{
		convar_name = "aeris_animation_stop",
		character = "trainer",
		default_key = KEY_J,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Arrêter l'animation",
		action_id = "aeris_animation_stop"
	},
	{
		convar_name = "aeris_trainer_roll",
		character = "trainer",
		default_key = KEY_F,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Roulade",
		action_id = "aeris_trainer_roll"
	},
	{
		convar_name = "aeris_stop_being_carried",
		character = "trainer",
		default_key = KEY_X,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 2,
		label = "Descendre (portage)",
		action_id = "aeris_stop_being_carried"
	},
	{
		convar_name = "aeris_mount_toggle_key",
		default_key = KEY_T,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Monter / faire descendre (monture)",
		action_id = "aeris_mount_toggle"
	},
	{
		convar_name = "aeris_phone_key",
		character = "trainer",
		default_key = KEY_G,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Téléphone Motisma",
		action_id = "aeris_phone_toggle"
	},
	{
		convar_name = "aeris_trainer_team_use",
		character = "trainer",
		default_key = KEY_E,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Utiliser le Pokémon sélectionné",
		action_id = "aeris_trainer_team_use"
	},
	{
		convar_name = "aeris_trainer_team_prev",
		character = "trainer",
		default_key = KEY_LEFT,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Pokémon précédent",
		action_id = "aeris_trainer_team_prev"
	},
	{
		convar_name = "aeris_trainer_team_next",
		character = "trainer",
		default_key = KEY_RIGHT,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Pokémon suivant",
		action_id = "aeris_trainer_team_next"
	},
	{
		convar_name = "aeris_quick_slot_1",
		character = "trainer",
		default_key = KEY_1,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Premier objet rapide",
		action_id = "aeris_quick_slot_1"
	},
	{
		convar_name = "aeris_quick_slot_2",
		character = "trainer",
		default_key = KEY_2,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Deuxième objet rapide",
		action_id = "aeris_quick_slot_2"
	},
	{
		convar_name = "aeris_quick_slot_3",
		character = "trainer",
		default_key = KEY_3,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Troisième objet rapide",
		action_id = "aeris_quick_slot_3"
	},
	{
		convar_name = "aeris_quick_slot_4",
		character = "trainer",
		default_key = KEY_4,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Quatrième objet rapide",
		action_id = "aeris_quick_slot_4"
	},
	{
		convar_name = "aeris_stats_menu_key",
		character = "pokemon",
		default_key = KEY_K,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Ouvrir le menu des stats",
		action_id = "stats_menu_open"
	},
	{
		convar_name = "aeris_world_map_key",
		default_key = KEY_M,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Ouvrir la carte",
		action_id = "world_map_toggle"
	},
	{
		convar_name = "aeris_evolution_menu_key",
		character = "pokemon",
		default_key = KEY_U,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Autel d'évolution",
		action_id = "evolution_menu_open"
	},
	{
		convar_name = "aeris_police_backup_key",
		default_key = KEY_NONE,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Appeler du renfort (PokéPolice)",
		action_id = "aeris_police_backup"
	},
	{
		convar_name = "aeris_party_menu_key",
		default_key = KEY_F6,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Ouvrir le menu du groupe",
		action_id = "aeris_party_menu"
	},
	{
		convar_name = "aeris_missions_menu_key",
		default_key = KEY_F9,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Suivre les missions du jour",
		action_id = "aeris_missions_menu"
	},
	{
		convar_name = "aeris_tutorial_key",
		default_key = KEY_F8,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Ouvrir le tutoriel",
		action_id = "aeris_tutorial_menu"
	},
	{
		convar_name = "aeris_attack_basic",
		character = "pokemon",
		default_key = KEY_R,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 1,
		label = "Attaque de base",
		action_id = "aeris_attack_basic"
	},
	{
		convar_name = "aeris_dodge",
		character = "pokemon",
		default_key = KEY_X,
		default_key_secondary = MOUSE_4,
		save = true,
		network = false,
		category = 1,
		label = "Esquive",
		action_id = "aeris_dodge"
	},
	{
		convar_name = "aeris_furniture_move_key",
		default_key = MOUSE_MIDDLE,
		default_key_secondary = KEY_NONE,
		save = true,
		network = false,
		category = 2,
		label = "Déplacer un meuble (maison)",
		action_id = "aeris_furniture_move"
	},
}

function Aeris.Bind:IsForCharacter(bindConfig, sCharacter)
	return not bindConfig.character or bindConfig.character == sCharacter
end

function Aeris.Bind:GetSecondaryConVar(convar_name)
	return convar_name .. "_2"
end

function Aeris.Bind:CreateBindConVar(convar_name, default_key, save, network)
	if not CreateClientConVar then return nil end

	local existing_cvar = GetConVar(convar_name)
	if existing_cvar then
		return existing_cvar
	end

	return CreateClientConVar(convar_name, tostring(default_key), save, network)
end

function Aeris.Bind:InitBind(bindConfig)
	self:CreateBindConVar(bindConfig.convar_name, bindConfig.default_key, bindConfig.save, bindConfig.network)
	self:CreateBindConVar(
		self:GetSecondaryConVar(bindConfig.convar_name),
		bindConfig.default_key_secondary or KEY_NONE,
		bindConfig.save,
		bindConfig.network
	)
end

function Aeris.Bind:GetBindCode(convar_name, default_key)
	local cvar = GetConVar(convar_name)
	return (cvar and cvar:GetInt()) or default_key or KEY_NONE
end

function Aeris.Bind:GetKeyDisplay(code)
	if not code or code == KEY_NONE then return "" end
	local name = input.GetKeyName(code)
	return name and string.upper(name) or "?"
end

function Aeris.Bind:GetBindValue(convar_name, default_key)
	return self:GetKeyDisplay(self:GetBindCode(convar_name, default_key))
end

function Aeris.Bind:GetKeyLabel(convar_name, default_key)
	local value = self:GetBindValue(convar_name, default_key)

	return value == "MOUSE3" and "MOLETTE" or value
end

function Aeris.Bind:SetBindValue(convar_name, key, save, network)
	if not CreateClientConVar or not GetConVar then return end

	local cvar = GetConVar(convar_name)
	if not cvar then
		CreateClientConVar(convar_name, tostring(key), save, network)
	end
	RunConsoleCommand(convar_name, tostring(key))
end

