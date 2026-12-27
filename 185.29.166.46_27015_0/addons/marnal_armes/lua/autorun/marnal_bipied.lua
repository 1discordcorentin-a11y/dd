-- oink.industries
-- lua source: addons/marnal_armes/lua/autorun/marnal_bipied.lua
if SERVER then AddCSLuaFile() end
-- Bipieds déployables (demande de Mickael, 25/12/2026).
--
-- Une touche (molette par défaut, réglable dans le menu Paramètres) pose le bipied sur un appui : muret, sac de sable,
-- rebord, capot, ou le sol. Se déplacer, sauter ou changer d'arme le replie.
--
-- Le corps s'adapte seul à la hauteur de l'appui (marnal_posture.lua) : allongé au sol, accroupi, demi-fléchi ou debout.
-- Sans surface solide sous les pieds du bipied, il ne se pose pas.
--
-- Équilibrage : bipied posé et arme en visée, la dispersion est EXACTEMENT celle d'un tireur accroupi qui vise, jamais
-- meilleure (IsOwnerCrouching répond oui, la base fait le reste). Sans viser, la dispersion ne change pas. Le recul et
-- le balancement de l'arme baissent fortement. Les dégâts ne changent pas.

MARNAL_BIPIED = MARNAL_BIPIED or {}
local B = MARNAL_BIPIED

B.Config = {
	Recoil = 0.35,           -- part du recul gardée, bipied posé
	Sway = 0.25,             -- part du balancement de l'arme gardée
	Yaw = 45,                -- débattement de chaque côté de l'axe de pose, en degrés
	PitchUp = -25,           -- limites de tangage (négatif = vers le haut)
	PitchDown = 12,
	PitchTurn = 160,         -- vitesse à laquelle le regard rejoint ces limites à la pose, en degrés par seconde
	LookDown = 65,           -- au-delà, le joueur regarde ses pieds : pas de pose
	Ground = 5,              -- en dessous de cette hauteur, l'appui est le sol : le joueur s'allonge
	Below = 7,               -- pente descendante acceptée devant un joueur allongé
	MaxTop = 48,             -- appui le plus haut, joueur debout
	Drop = 18,               -- hauteur des yeux au-dessus de l'appui
	StandEye = 64,
	Same = 2.5,              -- l'appui a changé si sa hauteur varie de plus
	RestShift = 14,          -- vue des autres : les bras montent ou baissent l'arme d'autant au plus pour la poser
	Reach = {16, 22, 28},    -- distances sondées devant le joueur
	Clear = 44,              -- la ligne de tir doit être dégagée jusque-là
	HandShift = 2,           -- en main : l'arme monte ou descend d'autant au plus pour poser les pieds
	CheckEvery = 0.2,
	GestureTime = 0.8        -- durée du geste pour les armes sans animation d'origine
}

local C = B.Config
local STATUS = 90            -- numéro fixe : identique sur le serveur et les clients, loin de ceux de la base
local DEFAULT_KEY = MOUSE_MIDDLE or 109
local KEY_CVAR = "marnal_bipied_touche"

local HARRIS = "models/marnal/armes/mk14ebr/9f85d14e/a_bipod_m14.mdl"
local HARRIS_W = "models/marnal/armes/upgrades/e6880aa4/a_bipod_m40.mdl"

-- Bipied ajouté sur les armes dont le modèle n'a pas de pieds mobiles. Positions calculées sur les modèles.
-- v : vue première personne ; w : arme vue par les autres.
local ADDED = {
	tfa_mw_pkm = {v = {bone = "tag_weapon", pos = {11.776, -0.107, -2.331}, ang = {0, 0, 2.001}, size = 1.319}, w = {bone = "tag_grip_show", pos = {6.417, 0.103, -1.698}, ang = {-0.025, 0.003, -3.444}, size = 0.786}},
	tfa_ins2_ultimax100 = {v = {bone = "Weapon", pos = {0.227, 11.043, 1.113}, ang = {-0.003, -89.986, 0.049}, size = 1.109}, w = {bone = "R Hand", pos = {24.965, 1.368, 6.1}, ang = {3.235, -5.148, 3.346}, size = 0.890}},
	tfa_ins2_hk_mg36 = {v = {bone = "Weapon", pos = {-0.001, 10.021, -1.433}, ang = {0, -90.005, 0}, size = 0.897}, w = {bone = "R Hand", pos = {24.141, -0.669, 2.304}, ang = {2.541, -0.966, 8.364}, size = 0.745}},
	tfa_ins2_hecateii = {v = {bone = "body", pos = {-0.018, -0.126, 17.327}, ang = {89.998, -52.765, -37.234}, size = 1.026}, w = {bone = "R Hand", pos = {25.018, -0.335, 4.285}, ang = {2.374, -0.972, 6.743}, size = 0.703}},
	tfa_ins2_barrett_m98_bravo = {v = {bone = "body", pos = {-0.003, -0.785, 15.282}, ang = {89.997, -51.482, -38.516}, size = 0.994}, w = {bone = "R Hand", pos = {22.514, -0.515, 3.932}, ang = {2.474, -1.094, 7.743}, size = 0.800}},
	tfa_ins2_warface_orsis_t5000 = {v = {bone = "body", pos = {0.013, -0.626, 21.78}, ang = {89.999, -51.009, -38.99}, size = 1.124}, w = {bone = "R Hand", pos = {27.924, 1.609, 5.497}, ang = {3.162, -5.655, 1.573}, size = 0.771}},
	tfa_ins2_sv98 = {v = {bone = "Weapon", pos = {0.802, 5.969, 0.462}, ang = {0, -90, 0}, size = 1.024}, w = {bone = "M40_LP", pos = {0.769, 7.778, 1.412}, ang = {0.274, -89.979, -0.405}, size = 0.693}},
	tfa_ins2_mosin_nagant = {v = {bone = "Weapon", pos = {0, 10.805, -0.584}, ang = {0, -89.999, 0}, size = 1.234}, w = {bone = "W_WEP_SPEC", pos = {0.089, 14.468, 0.215}, ang = {0.256, -89.744, 1.161}, size = 0.773}},
	tfa_ins2_sks = {v = {bone = "Weapon", pos = {-0.001, 9.785, -0.834}, ang = {0, -90, 0}, size = 1.206}, w = {bone = "R Hand", pos = {18.873, -0.698, 3.237}, ang = {4.051, -1.658, 7.785}, size = 0.754}},
	tfa_ins2_sr25_eft = {v = {bone = "Weapon", pos = {0.061, 11.058, 0.966}, ang = {0, -90, 0}, size = 0.993}, w = {bone = "R Hand", pos = {23.154, 1.044, 5.779}, ang = {2.513, -5.135, 1.661}, size = 0.817}},
	tfa_ins2_g28 = {v = {bone = "b_wpn", pos = {0.062, 13.844, -0.116}, ang = {0, -90, 0}, size = 1.032}, w = {bone = "R Hand", pos = {26.538, 1.482, 4.955}, ang = {2.494, -5.148, 1.863}, size = 0.822}},
	tfa_inss_wpn_m110sass = {v = {bone = "b_wpn", pos = {0.001, 13.009, 0.084}, ang = {0, -90, 0}, size = 0.942}, w = {bone = "R Hand", pos = {23.101, 0.951, 5.519}, ang = {3.169, -5.162, 1.826}, size = 0.823}},
	tfa_ins2_mk12 = {v = {bone = "Weapon", pos = {0.021, 11.325, 1.434}, ang = {0, -89.999, 0}, size = 1.087}, w = {bone = "R Hand", pos = {26.25, 1.259, 5.519}, ang = {1.937, -5.133, 1.951}, size = 0.904}},
	tfa_inss_mk14ebr = {v = {bone = "b_wpn", pos = {0.014, 10.715, 0.176}, ang = {0, -90, 0}, size = 0.924}, w = {bone = "R Hand", pos = {25.66, 1.149, 4.777}, ang = {3.624, -5.09, 2.613}, size = 0.958}},
	tfa_eft_svd = {v = {bone = "b_wpn", pos = {0.412, 6.826, 0.661}, ang = {0, -90, 0}, size = 1.002}, w = {bone = "root", pos = {1.654, 11.471, 2.832}, ang = {14.826, -81.715, 4.608}, size = 0.644}},
}

-- Rotation des pieds entre plié (0) et ouvert (1), autour d'un axe dans le repère de l'os.
local LEGS = {
	[HARRIS] = {
		{bone = "b_wpn_bipod_base_l", axis = {-0.204, -0.963, -0.179}, deg = 92.48},
		{bone = "b_wpn_bipod_base_r", axis = {0.204, -0.963, 0.178}, deg = 92.48},
		{bone = "b_wpn_bipod_spring_l", axis = {0, 1, 0.015}, deg = 69.83},
		{bone = "b_wpn_bipod_spring_r", axis = {0, 1, -0.012}, deg = 69.18},
	},
	[HARRIS_W] = {
		{bone = "Bipod_RightLeg", axis = {0.231, 0.954, 0.192}, deg = 92.48},
		{bone = "Bipod_LeftLeg", axis = {0.231, 0.954, 0.192}, deg = 92.48},
	}
}

-- Bipied d'origine rendu par un groupe de pièces : numéros {replié, ouvert}.
local FAMAS = {v = {0, 1}, w = {0, 1}}
local GROUPS = {
	tfa_tom_giat_famas_f1 = FAMAS, tfa_tom_giat_famas_inf = FAMAS,
	tfa_tom_giat_famas_valorise = FAMAS, tfa_tom_giat_famas_felin = FAMAS,
	tfa_tom_giat_frf2 = FAMAS, tfa_tom_pgm_hecate_2 = FAMAS,
	tfa_tom_hk417_dmr = {v = {1, 1}, w = {1, 2}},
	tfa_tom_fn_scarh_pr = {v = {1, 1}, w = {1, 2}}
}

-- Ces modèles ont un bipied plié soudé à l'arme : il est masqué, le bipied articulé le remplace.
local HIDDEN = {tfa_ins2_hk_mg36 = {v = 1, w = 1}, tfa_ins2_hecateii = {v = 4, w = 3}}

-- Modèles portés dont une séquence montre les pieds ouverts.
local WORLD_POSE = {tfa_tom_fn_minimi_mk1 = true, tfa_tom_fn_minimi_mk3 = true, tfa_tom_fn_maximi_mk1 = true}

-- Animations d'origine « bipied posé », jamais utilisées jusqu'ici : séquence normale = séquence posée.
-- L'arme y est exactement à la même place, la visée reste donc alignée.
local SEQUENCES = {
	-- tfa_tom_fn_minimi_mk1, tfa_tom_fn_minimi_mk3, tfa_tom_fn_maximi_mk1
	{classes = {"tfa_tom_fn_minimi_mk1", "tfa_tom_fn_minimi_mk3", "tfa_tom_fn_maximi_mk1"}, map = {
		base_dryfire = "deployed_dryfire", base_fire_1 = "deployed_fire_1", base_fire_2 = "deployed_fire_2", base_fire_3 = "deployed_fire_1",
		base_idle = "deployed_idle", base_reload = "deployed_reload", base_reload_empty = "deployed_reload_empty", base_reload_half = "deployed_reload_half",
		idle = "deployed_idle", iron_dryfire = "deployed_iron_dryfire", iron_fire_1 = "deployed_iron_fire_1", iron_fire_2 = "deployed_iron_fire_2",
		iron_fire_3 = "deployed_iron_fire_1", iron_fire_4 = "deployed_iron_fire_2",
	}},
	-- tfa_ins2_rpk_74m
	{classes = {"tfa_ins2_rpk_74m"}, map = {
		base_dryfire = "deployed_dryfire", base_fire = "deployed_fire", base_fireselect = "deployed_fireselect", base_idle = "deployed_idle",
		base_reload = "deployed_reload", base_reload_empty = "deployed_reload_empty", idle = "deployed_idle", iron_dryfire = "deployed_iron_dryfire",
		iron_fire_1 = "deployed_iron_fire_1", iron_fire_2 = "deployed_iron_fire_2", iron_fire_3 = "deployed_iron_fire_1", iron_fire_4 = "deployed_iron_fire_2",
		iron_fireselect = "deployed_iron_fireselect",
	}},
	-- tfa_tom_hk417_dmr
	{classes = {"tfa_tom_hk417_dmr"}, map = {
		base_dryfire = "deployed_dryfire", base_fire = "deployed_fire", base_fireselect = "deployed_fireselect", base_idle = "deployed_idle",
		base_reload = "deployed_reload_half", base_reloadempty = "deployed_reload_empty", foregrip_dryfire = "deployed_dryfire", foregrip_fire = "deployed_fire",
		foregrip_fireselect = "deployed_fireselect", foregrip_idle = "deployed_idle", foregrip_iron_dryfire = "deployed_iron_dryfire",
		foregrip_iron_fire = "deployed_iron_fire_2", foregrip_iron_fire_a = "deployed_iron_fire_1", foregrip_iron_fire_b = "deployed_iron_fire_2",
		foregrip_iron_fire_c = "deployed_iron_fire_1", foregrip_iron_fire_d = "deployed_iron_fire_2", foregrip_iron_fire_e = "deployed_iron_fire_1",
		foregrip_iron_fire_f = "deployed_iron_fire_2", foregrip_iron_fireselect = "deployed_iron_fireselect", foregrip_reload = "deployed_reload_half",
		foregrip_reloadempty = "deployed_reload_empty", idle = "deployed_idle", iron_dryfire = "deployed_iron_dryfire", iron_fire = "deployed_iron_fire_1",
		iron_fire_a = "deployed_iron_fire_2", iron_fire_b = "deployed_iron_fire_1", iron_fire_c = "deployed_iron_fire_2", iron_fire_d = "deployed_iron_fire_1",
		iron_fire_e = "deployed_iron_fire_2", iron_fire_f = "deployed_iron_fire_1", iron_fireselect = "deployed_iron_fireselect",
	}},
	-- tfa_tom_fn_scarh_pr
	{classes = {"tfa_tom_fn_scarh_pr"}, map = {
		base_dryfire = "deployed_dryfire", base_dryfire_empty = "deployed_dryfire_empty", base_fire = "deployed_fire", base_fire_last = "deployed_fire_last",
		base_fireselect = "deployed_fireselect", base_fireselect_empty = "deployed_fireselect_empty", base_idle = "deployed_idle",
		base_idle_empty = "deployed_idle_empty", base_reload = "deployed_reload_half", base_reloadempty = "deployed_reload_empty",
		foregrip_dryfire = "deployed_dryfire", foregrip_dryfire_empty = "deployed_dryfire_empty", foregrip_fire = "deployed_fire",
		foregrip_fire_last = "deployed_fire_last", foregrip_fireselect = "deployed_fireselect", foregrip_fireselect_empty = "deployed_fireselect_empty",
		foregrip_iron_dryfire = "deployed_iron_dryfire", foregrip_iron_dryfire_empty = "deployed_iron_dryfire_empty",
		foregrip_iron_fire = "deployed_iron_fire_2", foregrip_iron_fire_a = "deployed_iron_fire_1", foregrip_iron_fire_b = "deployed_iron_fire_2",
		foregrip_iron_fire_c = "deployed_iron_fire_1", foregrip_iron_fire_d = "deployed_iron_fire_2", foregrip_iron_fire_e = "deployed_iron_fire_1",
		foregrip_iron_fire_f = "deployed_iron_fire_2", foregrip_iron_fire_last = "deployed_iron_fire_last",
		foregrip_iron_fireselect = "deployed_iron_fireselect", foregrip_iron_fireselect_empty = "deployed_iron_fireselect_empty",
		foregrip_reload = "deployed_reload_half", foregrip_reloadempty = "deployed_reload_empty", idle = "deployed_idle", iron_dryfire = "deployed_iron_dryfire",
		iron_dryfire_empty = "deployed_iron_dryfire_empty", iron_fire = "deployed_iron_fire_1", iron_fire_a = "deployed_iron_fire_2",
		iron_fire_b = "deployed_iron_fire_1", iron_fire_c = "deployed_iron_fire_2", iron_fire_d = "deployed_iron_fire_1", iron_fire_e = "deployed_iron_fire_2",
		iron_fire_f = "deployed_iron_fire_1", iron_fire_last = "deployed_iron_fire_last", iron_fireselect = "deployed_iron_fireselect",
		iron_fireselect_empty = "deployed_iron_fireselect_empty",
	}},
	-- tfa_eft_svd
	{classes = {"tfa_eft_svd"}, map = {
		base_dryfire = "deployed_dryfire", base_fire = "deployed_fire", base_firelast = "deployed_firelast", base_idle = "deployed_idle",
		base_reload = "deployed_reload", base_reloadempty = "deployed_reloadempty", empty_idle = "deployed_empty", foregrip_dryfire = "deployed_dryfire",
		foregrip_empty_idle = "deployed_empty", foregrip_empty_iron = "deployed_empty", foregrip_fire = "deployed_fire", foregrip_firelast = "deployed_firelast",
		foregrip_iron_dryfire_b = "deployed_iron_dryfire", foregrip_iron_fire_b = "deployed_iron_fire", foregrip_iron_firelast_b = "deployed_iron_fire_last",
		foregrip_reload = "deployed_reload", foregrip_reloadempty = "deployed_reloadempty", idle = "deployed_idle", iron_dryfire = "deployed_iron_dryfire",
		iron_empty_idle = "deployed_empty", iron_fire = "deployed_iron_fire", iron_firelast = "deployed_iron_fire_last",
	}},
	-- tfa_inss_mk14ebr
	{classes = {"tfa_inss_mk14ebr"}, map = {
		base_dryfire = "deployed_dryfire", base_fire = "deployed_fire", base_fire_last = "deployed_fire_last", base_fireselect = "deployed_fireselect",
		base_fireselect_empty = "deployed_fireselect_empty", base_idle = "deployed_idle", base_idle_empty = "deployed_empty",
		base_reload = "deployed_reload_half", base_reloadempty = "deployed_reload_empty", foregrip_dryfire = "deployed_dryfire",
		foregrip_empty_idle = "deployed_empty", foregrip_empty_iron = "deployed_iron_empty", foregrip_fire = "deployed_fire",
		foregrip_fire_last = "deployed_fire_last", foregrip_fireselect = "deployed_fireselect", foregrip_fireselect_empty = "deployed_fireselect_empty",
		foregrip_idle = "deployed_idle", foregrip_iron_dryfire_b = "deployed_iron_dryfire", foregrip_iron_fire = "deployed_iron_fire",
		foregrip_iron_fire_a = "deployed_iron_fire", foregrip_iron_fire_b = "deployed_iron_fire", foregrip_iron_fire_c = "deployed_iron_fire",
		foregrip_iron_fire_d = "deployed_iron_fire", foregrip_iron_fire_e = "deployed_iron_fire", foregrip_iron_fire_f = "deployed_iron_fire",
		foregrip_iron_fire_last = "deployed_iron_fire_last", foregrip_iron_fireselect = "deployed_iron_fireselect",
		foregrip_iron_fireselect_empty = "deployed_iron_fireselect_empty", foregrip_reload = "deployed_reload_half",
		foregrip_reloadempty = "deployed_reload_empty", idle = "deployed_idle", iron_dryfire = "deployed_iron_dryfire", iron_empty_idle = "deployed_iron_empty",
		iron_fire = "deployed_iron_fire", iron_fire_a = "deployed_iron_fire", iron_fire_b = "deployed_iron_fire", iron_fire_c = "deployed_iron_fire",
		iron_fire_d = "deployed_iron_fire", iron_fire_e = "deployed_iron_fire", iron_fire_f = "deployed_iron_fire", iron_fire_last = "deployed_iron_fire_last",
		iron_fireselect = "deployed_iron_fireselect", iron_fireselect_empty = "deployed_iron_fireselect_empty",
	}},
	-- tfa_tom_giat_frf2
	{classes = {"tfa_tom_giat_frf2"}, map = {
		base_dryfire = "deployed_dryfire", base_fire_end = "deployed_fire_end", base_fire_start = "deployed_fire_start", base_idle = "deployed_idle",
		base_reload_end = "deployed_reload_end", base_reload_end_empty = "deployed_reload_end", base_reload_insert = "deployed_reload_insert",
		base_reload_start = "deployed_reload_start", idle = "deployed_idle", iron_dryfire = "deployed_iron_dryfire", iron_fire_end = "deployed_iron_fire_end",
		iron_fire_start = "deployed_iron_fire_start",
	}},
	-- tfa_tom_pgm_hecate_2
	{classes = {"tfa_tom_pgm_hecate_2"}, map = {
		base_dryfire = "deployed_dryfire", base_fire_end = "deployed_fire_end", base_fire_start = "deployed_fire_start", base_reload_end = "deployed_reload_end",
		base_reload_end_empty = "deployed_reload_end", base_reload_insert = "deployed_reload_insert", base_reload_start = "deployed_reload_start",
		iron_dryfire = "deployed_iron_dryfire", iron_fire_end = "deployed_iron_fire_end", iron_fire_start = "deployed_iron_fire_start",
	}},
}

-- Pieds ouverts sur le modèle porté : distance derrière la bouche et hauteur sous le canon, en unités.
local FEET = {
	tfa_tom_fn_minimi_mk1 = {4.5, 11.3}, tfa_tom_fn_minimi_mk3 = {4.6, 11.7}, tfa_tom_fn_maximi_mk1 = {7.5, 11.1},
	tfa_ins2_rpk_74m = {3, 11}, tfa_tom_hk417_dmr = {9, 9.8}, tfa_tom_fn_scarh_pr = {9, 10},
	tfa_tom_giat_famas_f1 = {8.3, 13}, tfa_tom_giat_famas_inf = {8.3, 13},
	tfa_tom_giat_famas_valorise = {8.3, 13}, tfa_tom_giat_famas_felin = {8.3, 13},
	tfa_tom_giat_frf2 = {25, 12.3}, tfa_tom_pgm_hecate_2 = {25.6, 11.5}, tfa_ins2_warface_cheytac_m200 = {21.6, 7.9},
	tfa_mw_pkm = {-10.7, 12.8}, tfa_ins2_ultimax100 = {13.0, 12.6}, tfa_ins2_hk_mg36 = {8.7, 11.4},
	tfa_ins2_hecateii = {26.2, 11.1}, tfa_ins2_barrett_m98_bravo = {20.1, 12.4}, tfa_ins2_warface_orsis_t5000 = {16.2, 12.5},
	tfa_ins2_sv98 = {16.4, 11.5}, tfa_ins2_mosin_nagant = {17.5, 10.5}, tfa_ins2_sks = {13.0, 10.5},
	tfa_ins2_sr25_eft = {10.8, 12.1}, tfa_ins2_g28 = {3.6, 12.9}, tfa_inss_wpn_m110sass = {9.4, 12.4},
	tfa_ins2_mk12 = {9.5, 13.9}, tfa_inss_mk14ebr = {9.2, 15}, tfa_eft_svd = {18.5, 9.3}
}

-- Extrémité des deux pieds ouverts sur le modèle en main (avant, gauche, haut).
local VIEW_FEET = {
	tfa_tom_giat_famas_f1 = {{18.8, 0.7, -11.7}, {18.8, -5.9, -11.7}},
	tfa_tom_giat_famas_inf = {{18.8, 0.7, -11.7}, {18.8, -5.9, -11.7}},
	tfa_tom_giat_famas_valorise = {{17.1, 0.9, -12.3}, {17.1, -6.1, -12.3}},
	tfa_tom_giat_famas_felin = {{17.1, 0.9, -12.3}, {17.1, -6.1, -12.3}},
	tfa_tom_giat_frf2 = {{20.1, 3.6, -14.9}, {20.1, -9.2, -14.9}},
	tfa_tom_pgm_hecate_2 = {{19.1, 3.3, -13.0}, {19.1, -9.1, -13.0}},
	tfa_tom_hk417_dmr = {{22.4, 0.8, -10.6}, {22.5, -5.9, -10.7}},
	tfa_tom_fn_scarh_pr = {{27.4, 1.3, -11.5}, {27.4, -6.3, -11.5}},
	tfa_tom_fn_minimi_mk1 = {{20.4, 2.3, -11.1}, {20.4, -6.4, -11.1}},
	tfa_tom_fn_minimi_mk3 = {{21.0, 3.7, -11.4}, {21.0, -7.8, -11.4}},
	tfa_tom_fn_maximi_mk1 = {{21.5, 3.0, -10.9}, {21.5, -7.2, -10.9}},
	tfa_ins2_rpk_74m = {{39.3, 5.9, -16.8}, {39.3, -11.8, -16.8}},
	tfa_ins2_warface_cheytac_m200 = {{27.7, 2.8, -8.7}, {27.7, -8.0, -8.7}},
	tfa_mw_pkm = {{30.6, 0.7, -18.6}, {30.7, -9.6, -18.6}},
	tfa_ins2_ultimax100 = {{23.7, 2.0, -13.0}, {23.7, -6.6, -13.0}},
	tfa_ins2_hk_mg36 = {{20.4, 1.2, -12.0}, {20.5, -5.8, -12.0}},
	tfa_ins2_hecateii = {{24.2, -0.1, -13.2}, {24.2, -8.1, -13.2}},
	tfa_ins2_barrett_m98_bravo = {{22.2, 1.3, -12.5}, {22.2, -6.5, -12.5}},
	tfa_ins2_warface_orsis_t5000 = {{28.6, 1.8, -13.8}, {28.7, -7.0, -13.8}},
	tfa_ins2_sv98 = {{22.1, 1.6, -13.2}, {22.2, -6.4, -13.2}},
	tfa_ins2_mosin_nagant = {{30.7, 1.7, -15.2}, {30.8, -7.9, -15.2}},
	tfa_ins2_sks = {{21.1, 1.8, -16.2}, {21.2, -7.6, -16.2}},
	tfa_ins2_sr25_eft = {{24.6, 2.1, -12.3}, {24.6, -5.7, -12.3}},
	tfa_ins2_g28 = {{28.6, 1.1, -14.9}, {28.7, -6.9, -14.9}},
	tfa_inss_wpn_m110sass = {{22.2, 0.6, -12.6}, {22.2, -6.7, -12.6}},
	tfa_ins2_mk12 = {{26.1, 1.8, -13.9}, {26.2, -6.7, -13.9}},
	tfa_inss_mk14ebr = {{21.6, 0.9, -12.4}, {21.7, -6.3, -12.4}},
	tfa_eft_svd = {{24.2, 1.2, -13.1}, {24.3, -6.7, -13.1}}
}

-- Pieds télescopiques : le modèle les montre rentrés, le bas de chaque jambe est redessiné plus loin dans son axe.
-- Point juste au-dessus du pied et axe de la jambe, dans le repère de l'os. slide : longueur sortie (7 cm).
local TELESCOPE = {
	tfa_tom_giat_frf2 = {
		v = {bone = "Weapon", slide = 2.92, legs = {
			{{-4.442, 0.735, -6.879}, {-0.3878, -0.0081, -0.9217}}, {{5.915, 0.738, -6.881}, {0.3878, -0.0081, -0.9217}}
		}},
		w = {bone = "W_WEP_SPEC", slide = 2.93, legs = {
			{{-5.166, -1.314, -8.733}, {-0.384, -0.0019, -0.9233}}, {{5.19, -1.277, -8.693}, {0.3915, 0.0006, -0.9202}}
		}}
	}
}

-- Séquences pour poser et replier : la première qui existe est jouée. Les autres armes font un geste calculé.
local IN = {
	empty = {"deployed_empty_in", "deployed_in_empty", "deployed_in"},
	normal = {"deployed_in"}
}
local OUT = {
	empty = {"deployed_empty_out", "deployed_out_empty", "deployed_out"},
	normal = {"deployed_out"}
}

B.Weapons = B.Weapons or {}
local W = {}

for cls in pairs(ADDED) do W[cls] = {} end
for cls in pairs(GROUPS) do W[cls] = W[cls] or {} end
for _, entry in ipairs(SEQUENCES) do
	for _, cls in ipairs(entry.classes) do
		W[cls] = W[cls] or {}
		W[cls].map = entry.map
	end
end

W.tfa_ins2_warface_cheytac_m200 = {} -- pieds toujours ouverts sur le modèle

for cls, def in pairs(W) do
	def.added, def.groups, def.pose = ADDED[cls], GROUPS[cls], WORLD_POSE[cls]
	def.telescope = TELESCOPE[cls]
	def.feet, def.viewFeet = FEET[cls], VIEW_FEET[cls]
end

table.Empty(B.Weapons)
table.Merge(B.Weapons, W)
W = B.Weapons

local GetTable = FindMetaTable("Entity").GetTable
local AngleDifference = math.AngleDifference

function B.Has(wep) return IsValid(wep) and W[wep:GetClass()] ~= nil end

function B.IsDeployed(wep)
	local get = GetTable(wep).GetBipied

	return get ~= nil and get(wep) == true
end

local IsDeployed = B.IsDeployed

-- Appui -----------------------------------------------------------------------------------------------------------------

local line = {mask = MASK_SOLID}
local lineResult = {}
line.output = lineResult

local function living(ent) return ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() or ent:IsRagdoll() end

-- Première surface plate et solide sous le point sondé : sa hauteur par rapport aux pieds du joueur, puis sa position.
local function probe(ply, from, forward, reach)
	local feet = ply:GetPos()
	local top = Vector(feet.x, feet.y, feet.z + from) + forward * reach

	line.filter = ply
	line.start = top
	line.endpos = Vector(top.x, top.y, feet.z - C.Below)
	util.TraceLine(line)

	if not lineResult.Hit or lineResult.StartSolid or lineResult.HitNormal.z <= 0.7 then return end

	local ent = lineResult.Entity
	if IsValid(ent) and (living(ent) or ent:GetVelocity():LengthSqr() >= 100) then return end

	return lineResult.HitPos.z - feet.z, lineResult.HitPos
end

local function clearAhead(ply, eye, forward)
	local start = ply:GetPos() + Vector(0, 0, eye)

	line.filter = ply
	line.start = start
	line.endpos = start + forward * C.Clear
	util.TraceLine(line)

	return not lineResult.Hit
end

local function posture() return MARNAL_POSTURE end

local function eyeHeight(ply)
	local P = posture()

	return P and P.Eye(ply) or ply:EyePos().z - ply:GetPos().z
end

-- Hauteur des yeux voulue pour un appui donné : la posture suit, d'allongé à debout.
local function eyeFor(height)
	local P = posture()
	if not P then return C.StandEye end
	if height < C.Ground then return P.Config.ProneEye end

	return math.Clamp(height + C.Drop, P.Config.LowEye, C.StandEye)
end

-- Cherche où poser : un rebord d'abord, sinon le sol. Rend la position de l'appui et la hauteur des yeux à prendre.
function B.Plan(ply, yaw)
	local forward = Angle(0, yaw, 0):Forward()
	local eye = eyeHeight(ply)
	local from = C.StandEye

	-- plafond bas : on ne sonde que sous lui
	line.filter = ply
	line.start = ply:GetPos() + Vector(0, 0, math.min(eye, C.StandEye - 1))
	line.endpos = ply:GetPos() + Vector(0, 0, C.StandEye)
	util.TraceLine(line)
	if lineResult.Hit then from = eye end

	local ground
	local flat = true

	for _, reach in ipairs(C.Reach) do
		local height, pos = probe(ply, from, forward, reach)

		if height and height >= C.Ground then
			if height > C.MaxTop then return end

			local wanted = eyeFor(height)
			if wanted > from or not clearAhead(ply, wanted, forward) then return end

			return pos, wanted
		end

		flat = flat and height ~= nil
		ground = ground or pos
	end

	local P = posture()
	if not flat or not P or not clearAhead(ply, P.Config.ProneEye, forward) or not P.CanLie(ply, yaw) then return end

	return ground, P.Config.ProneEye
end

-- L'arme est posée : l'appui est-il toujours là, à la même hauteur, dans la direction du regard ?
function B.FindSupport(ply, yaw)
	local P = posture()
	local eye = P and P.Target(ply) or C.StandEye
	local forward = Angle(0, yaw, 0):Forward()
	if not clearAhead(ply, eye, forward) then return false end

	for _, reach in ipairs(C.Reach) do
		local height, pos = probe(ply, eye, forward, reach)

		if height and height <= C.MaxTop and math.abs(eyeFor(height) - eye) <= C.Same then return true, pos end
	end

	return false
end

local function incapacitated(ply)
	if not ply:Alive() or ply:InVehicle() or ply:GetMoveType() ~= MOVETYPE_WALK or ply:WaterLevel() > 1 then return true end

	local medical = MarnalMedical

	return medical and medical.State and (medical.State(ply) ~= medical.NORMAL or medical.IsDragging(ply) or medical.IsBusy(ply)) or false
end

-- Poser et replier ------------------------------------------------------------------------------------------------------

local function firstSequence(vm, names)
	for _, name in ipairs(names) do
		local id = vm:LookupSequence(name)
		if id and id >= 0 then return id end
	end
end

-- Joue l'animation d'origine, ou lance le geste calculé, et bloque l'arme pendant ce temps.
local function transition(wep, names)
	local vm = wep:VMIV() and wep.OwnerViewModel
	local id = IsValid(vm) and W[wep:GetClass()].map and firstSequence(vm, wep:Clip1() <= 0 and names.empty or names.normal)
	local length = C.GestureTime

	if id then
		wep:PlayAnimation({type = TFA.Enum.ANIMATION_SEQ, value = id})
		length = vm:SequenceDuration(id) / math.max(vm:GetPlaybackRate(), 0.5)
	else
		wep:SetNextIdleAnim(-1)

		if CLIENT and IsFirstTimePredicted() then
			wep.BipiedGestureStart = CurTime()
			wep:EmitSound(names == IN and "TFA_TOM_UNIVERSAL_BIPOD_DEPLOYSTART" or "TFA_TOM_UNIVERSAL_BIPOD_RETRACT")
		end
	end

	wep:ScheduleStatus(STATUS, length)
end

-- La raison du refus sert à l'aide affichée au joueur.
function B.CanDeploy(ply, wep)
	if not TFA.Enum.ReadyStatus[wep:GetStatus()] or wep:GetSprinting() or wep:GetCustomizing() or wep:IsSafety() then return false end
	if wep.GLDeployed and wep:GLDeployed() then return false end
	if incapacitated(ply) or not ply:OnGround() or ply:GetVelocity():Length2DSqr() > 900 then return false end

	local ang = ply:EyeAngles()
	if ang.p < C.PitchUp or ang.p > C.LookDown then return false end

	local pos, eye = B.Plan(ply, ang.y)
	if not pos then return false end

	return true, pos, eye
end

function B.Deploy(ply, wep)
	if IsDeployed(wep) then return false end

	local possible, _, eye = B.CanDeploy(ply, wep)
	if not possible then return false end

	local P = posture()
	if P then P.Set(ply, eye) end

	wep:SetBipiedYaw(math.Round(math.NormalizeAngle(ply:EyeAngles().y) * 100))
	transition(wep, IN)
	wep:SetBipied(true)
	wep.BipiedNextCheck = CurTime() + C.CheckEvery

	return true
end

-- quiet : l'arme fait déjà autre chose (rangement, rechargement, blessure), son animation continue.
function B.Fold(wep, quiet)
	if not IsDeployed(wep) then return end

	local status = wep:GetStatus()
	wep:SetBipied(false)

	-- allongé, le joueur le reste : il peut ramper ou reposer le bipied
	local ply, P = wep:GetOwner(), posture()
	if P and IsValid(ply) and ply:IsPlayer() and not P.IsProne(ply) then P.Set(ply, nil) end

	if quiet or status ~= TFA.Enum.STATUS_IDLE and status ~= TFA.Enum.STATUS_SHOOTING and status ~= STATUS then
		wep:SetNextIdleAnim(-1) -- la pose de repos normale revient dès que l'arme est libre

		return
	end

	transition(wep, OUT)
end

local MOVE_KEYS = bit.bor(IN_FORWARD, IN_BACK, IN_MOVELEFT, IN_MOVERIGHT, IN_JUMP, IN_SPEED)

hook.Add("SetupMove", "MarnalBipied", function(ply, mv)
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or not IsDeployed(wep) then return end

	if incapacitated(ply) then
		B.Fold(wep, true)

		return
	end

	local ang = mv:GetAngles()

	if bit.band(mv:GetButtons(), MOVE_KEYS) ~= 0 or not ply:OnGround() or mv:GetVelocity():Length2DSqr() > 3600
		or math.abs(AngleDifference(ang.y, wep:GetBipiedYaw() / 100)) > C.Yaw + 15 then
		B.Fold(wep)

		return
	end

	local time = CurTime()
	if time < (wep.BipiedNextCheck or 0) then return end

	wep.BipiedNextCheck = time + C.CheckEvery

	if not B.FindSupport(ply, ang.y) then B.Fold(wep) end
end)

hook.Add("PlayerButtonDown", "MarnalBipied", function(ply, button)
	if button ~= ply:GetInfoNum(KEY_CVAR, DEFAULT_KEY) or not IsFirstTimePredicted() then return end

	local wep = ply:GetActiveWeapon()
	if not B.Has(wep) or not GetTable(wep).GetBipied then return end

	if IsDeployed(wep) then
		if wep:GetStatus() == TFA.Enum.STATUS_IDLE then B.Fold(wep) end
	else
		B.Deploy(ply, wep)
	end
end)

hook.Add("TFA_SetupDataTables", "MarnalBipied", function(wep)
	if not W[wep:GetClass()] then return end

	wep:NetworkVarTFA("Bool", "Bipied")
	wep:NetworkVarTFA("Int", "BipiedYaw")
end)

-- Armes -----------------------------------------------------------------------------------------------------------------

local sequenceMaps = {}

-- Numéros de séquence du modèle : posés une fois, les noms ne sont plus relus.
local function sequenceMap(vm, names)
	local model = vm:GetModel()
	local map = sequenceMaps[model]
	if map then return map end

	map = {}

	for from, to in pairs(names) do
		local a, b = vm:LookupSequence(from), vm:LookupSequence(to)
		if a and b and a >= 0 and b >= 0 then map[a] = b end
	end

	sequenceMaps[model] = map

	return map
end

local bodygroupIds = {}

local function bipodGroup(ent)
	local model = ent:GetModel()
	if not model then return end

	local id = bodygroupIds[model]

	if id == nil then
		if ent:GetNumBodyGroups() <= 1 then return end -- modèle pas encore chargé

		id = ent:FindBodygroupByName("Bipod")
		bodygroupIds[model] = id
	end

	return id >= 0 and id or nil
end

local function writeGroup(ent, value)
	local id = IsValid(ent) and bipodGroup(ent)
	if id and ent:GetBodygroup(id) ~= value then ent:SetBodygroup(id, value) end
end

local overriddenGroups = {}

local overrides = {}

function overrides:IsOwnerCrouching(base)
	if IsDeployed(self) and self:GetIronSights() then
		local ply = self:GetOwner()
		if ply:IsPlayer() and ply:OnGround() and not ply:InVehicle() then return true end
	end

	return base(self)
end

function overrides:CalculateConeRecoil(base)
	local cone, recoil = base(self)

	if IsDeployed(self) then recoil = recoil * C.Recoil end

	return cone, recoil
end

function overrides:ChooseAnimation(base, data)
	local kind, value = base(self, data)
	if not IsDeployed(self) then return kind, value end

	local names = W[self:GetClass()].map
	local vm = names and self:VMIV() and self.OwnerViewModel
	if not IsValid(vm) or not isnumber(value) then return kind, value end

	local sequence = value

	if kind ~= TFA.Enum.ANIMATION_SEQ then
		if value <= 0 then return kind, value end
		sequence = vm:SelectWeightedSequenceSeeded(value, self:GetSeedIrradical())
	end

	local deployed = sequenceMap(vm, names)[sequence]
	if deployed then return TFA.Enum.ANIMATION_SEQ, deployed end

	return kind, value
end

-- Vue par les autres, l'arme posée reste épaulée, même sans viser : elle ne retombe pas dans l'appui.
function overrides:ProcessHoldType(base)
	local status = self:GetStatus()

	if self.IronHoldType and IsDeployed(self)
		and (TFA.Enum.ReadyStatus[status] or status == TFA.Enum.STATUS_SHOOTING or status == STATUS) then
		if self:GetHoldType() ~= self.IronHoldType then self:SetHoldType(self.IronHoldType) end

		return
	end

	return base(self)
end

function overrides:Holster(base, target)
	B.Fold(self, true)

	return base(self, target)
end

function overrides:OnDrop(base, ...)
	B.Fold(self, true)

	return base(self, ...)
end

function overrides:ProcessBodygroups(base)
	base(self)

	if CLIENT and W[self:GetClass()].added then B.MoveLegs(self) end

	local groups = W[self:GetClass()].groups
	if not groups then return end

	local open = IsDeployed(self)

	if CLIENT then open = B.Opening(self) > 0.5 end

	if self:VMIV() then writeGroup(self.OwnerViewModel, groups.v[open and 2 or 1]) end
	writeGroup(self, groups.w[open and 2 or 1])
end

-- Le serveur ne remet pas à zéro les groupes annoncés ici : sans cela, il les réécrirait deux fois à chaque tick.
function overrides:GetOverriddenBodygroups(base, ent)
	local ids = base and base(self, ent)
	if not W[self:GetClass()].groups or not ids then return ids end

	local id = bipodGroup(ent)
	if not id then return ids end

	local model = ent:GetModel()

	if not overriddenGroups[model] then
		local all = table.Copy(ids)
		all[id] = true
		overriddenGroups[model] = all
	end

	return overriddenGroups[model]
end

if CLIENT then
	-- Ouverture des pieds, de 0 à 1 : calculée ici pour chaque arme, y compris celles des autres joueurs.
	function B.Opening(wep)
		local tab = GetTable(wep)
		local target = IsDeployed(wep) and 1 or 0
		local value = tab.BipiedOpening or target
		local time = CurTime()

		if value ~= target then
			local step = math.Clamp(time - (tab.BipiedOpeningTime or time), 0, 0.1) / 0.45
			value = math.Approach(value, target, step)
		end

		tab.BipiedOpening, tab.BipiedOpeningTime = value, time

		return value
	end

	local function moveLegs(elements, opening)
		local element = elements and (elements.marnal_bipied or elements.bipod)
		local model = element and element.curmodel
		if not IsValid(model) or model.BipiedOpening == opening then return end

		model.BipiedOpening = opening

		for _, leg in ipairs(LEGS[element.legs] or {}) do
			local bone = model:LookupBone(leg.bone)

			if bone then
				local ang = Angle()
				ang:RotateAroundAxis(Vector(leg.axis[1], leg.axis[2], leg.axis[3]), leg.deg * math.ease.InOutSine(opening))
				model:ManipulateBoneAngles(bone, ang)
			end
		end
	end

	-- Appelé par la base juste avant de dessiner l'arme, en main comme portée. Ne pas remplacer PreDrawViewModel :
	-- la base croit alors à une vieille arme et la dessine deux fois.
	function B.MoveLegs(wep)
		local opening = B.Opening(wep)
		moveLegs(wep:GetStatRawL("ViewModelElements"), opening)
		moveLegs(wep:GetStatRawL("WorldModelElements"), opening)
	end

	-- Arme posée vue par les autres : les deux bras montent ou baissent ensemble jusqu'à ce que les pieds touchent
	-- l'appui. L'arme suit la main droite. resting[joueur] = {offset, applied, ...}
	local resting = {}
	B.Resting = resting
	local armBones = {}

	local function descendants(ply, root)
		local list = {}

		for bone = 0, ply:GetBoneCount() - 1 do
			local parent = bone
			while parent >= 0 and parent ~= root do parent = ply:GetBoneParent(parent) end
			if parent == root then list[bone] = true end
		end

		return list
	end

	local function armsOf(ply)
		local model = ply:GetModel()
		local arms = armBones[model]
		if arms ~= nil then return arms end
		if ply:GetBoneCount() <= 1 then return false end -- modèle pas encore chargé

		arms = {}

		for _, side in ipairs({"R", "L"}) do
			local upper = ply:LookupBone("ValveBiped.Bip01_" .. side .. "_UpperArm")
			local fore = ply:LookupBone("ValveBiped.Bip01_" .. side .. "_Forearm")
			local hand = ply:LookupBone("ValveBiped.Bip01_" .. side .. "_Hand")

			if not upper or not fore or not hand then
				armBones[model] = false

				return false
			end

			local foreList, handList = descendants(ply, fore), descendants(ply, hand)
			local segments = {}

			for bone in pairs(descendants(ply, upper)) do
				segments[bone] = handList[bone] and 3 or foreList[bone] and 2 or 1
			end

			arms[#arms + 1] = {upper = upper, fore = fore, hand = hand, segments = segments}
		end

		armBones[model] = arms

		return arms
	end

	-- Rotation qui amène la direction from sur to, le point pivot arrivant en target.
	local function swing(from, to, pivot, target)
		local axis = from:Cross(to)
		local ang = Angle()

		if axis:LengthSqr() > 1e-8 then
			axis:Normalize()
			ang:RotateAroundAxis(axis, math.deg(math.acos(math.Clamp(from:GetNormalized():Dot(to:GetNormalized()), -1, 1))))
		end

		local moved = Vector(pivot)
		moved:Rotate(ang)

		local matrix = Matrix()
		matrix:SetAngles(ang)
		matrix:SetTranslation(target - moved)

		return matrix
	end

	local function shiftArm(ply, arm, offset)
		local upper, fore, hand = ply:GetBoneMatrix(arm.upper), ply:GetBoneMatrix(arm.fore), ply:GetBoneMatrix(arm.hand)
		if not upper or not fore or not hand then return end

		local shoulder, elbow, wrist = upper:GetTranslation(), fore:GetTranslation(), hand:GetTranslation()
		local length1, length2 = elbow:Distance(shoulder), wrist:Distance(elbow)
		local reach = wrist + offset - shoulder
		local distance = math.Clamp(reach:Length(), math.abs(length1 - length2) + 0.1, (length1 + length2) * 0.99)

		reach:Normalize()

		local along = (length1 * length1 - length2 * length2 + distance * distance) / (2 * distance)
		local side = elbow - shoulder
		side = side - reach * side:Dot(reach)
		if side:LengthSqr() < 0.001 then return end
		side:Normalize()

		local newElbow = shoulder + reach * along + side * math.sqrt(math.max(0, length1 * length1 - along * along))
		local newWrist = shoulder + reach * distance
		local slide = Matrix()
		slide:SetTranslation(newWrist - wrist)

		local parts = {
			swing(elbow - shoulder, newElbow - shoulder, shoulder, shoulder),
			swing(wrist - elbow, newWrist - newElbow, elbow, newElbow),
			slide
		}

		for bone, segment in pairs(arm.segments) do
			local matrix = ply:GetBoneMatrix(bone)
			if matrix then ply:SetBoneMatrix(bone, parts[segment] * matrix) end
		end
	end

	local function poseArms(ply)
		local rest = resting[ply]
		if not rest or rest.busy then return end

		rest.applied = 0

		if math.abs(rest.offset) < 0.05 or ply:GetActiveWeapon() ~= rest.weapon then return end

		local arms = armsOf(ply)
		if not arms then return end

		rest.busy = true

		local offset = Vector(0, 0, rest.offset)
		for _, arm in ipairs(arms) do shiftArm(ply, arm, offset) end

		rest.applied = rest.offset
		rest.busy = nil
	end

	local function muzzlePos(wep)
		local id = wep:LookupAttachment("muzzle")
		if id <= 0 then id = wep:LookupAttachment("muzzle_flash") end

		local muzzle = wep:GetAttachment(id > 0 and id or 1)

		return muzzle and muzzle.Pos
	end

	function B.Rest(wep, feet)
		local ply = wep:GetOwner()
		if not IsValid(ply) or not ply:IsPlayer() then return end

		local rest = resting[ply]
		local deployed = IsDeployed(wep)

		if not rest or rest.weapon ~= wep then
			if not deployed then return end

			rest = {weapon = wep, offset = 0, applied = 0, target = 0, frame = 0, nextLook = 0}
			resting[ply] = rest

			if not ply.MarnalBipiedCallback then
				ply.MarnalBipiedCallback = ply:AddCallback("BuildBonePositions", poseArms)
			end
		end

		local frame = FrameNumber()
		if rest.frame == frame then return end

		local time = CurTime()
		local drawnBefore = rest.frame == frame - 1
		rest.frame = frame

		if not deployed then
			rest.target = 0
		elseif time >= rest.nextLook then
			rest.nextLook = time + 0.25

			local found, support = B.FindSupport(ply, ply:EyeAngles().y)
			rest.top = found and support.z or nil
		end

		-- La bouche de l'image précédente, moins le décalage déjà appliqué, donne la place naturelle de l'arme.
		local status = wep:GetStatus()

		if deployed and rest.top and drawnBefore and (TFA.Enum.ReadyStatus[status] or status == TFA.Enum.STATUS_SHOOTING) then
			local muzzle = muzzlePos(wep)

			if muzzle then
				local aim = ply:GetAimVector()
				local natural = muzzle.z - rest.applied - aim.z * feet[1] - aim:Angle():Up().z * feet[2]
				rest.target = math.Clamp(rest.top - natural, -C.RestShift, C.RestShift)
			end
		end

		rest.offset = Lerp(1 - math.exp(-8 * FrameTime()), rest.offset, rest.target)

		if not deployed and math.abs(rest.offset) < 0.05 then resting[ply] = nil end
	end

	hook.Add("EntityRemoved", "MarnalBipied", function(ent) resting[ent] = nil end)

	-- En main : l'arme monte ou descend un peu pour que les pieds touchent vraiment le dessus de l'appui, au lieu de
	-- flotter devant son bord. L'arme en main a son propre champ de vision : tout se compare donc à l'écran.
	local hand = {shift = 0, nextLook = 0, frame = 0}
	B.Hand = hand

	-- Zone libre du dessus de l'appui, de near à far, devant l'œil.
	local function lookAtSurface(ply, yaw)
		local found, support = B.FindSupport(ply, yaw)
		hand.near = nil
		if not found then return end

		local eye = ply:EyePos()
		local forward = Angle(0, yaw, 0):Forward()

		for reach = 8, 53, 3 do
			local top = eye + forward * reach
			line.filter = ply
			line.start = top
			line.endpos = Vector(top.x, top.y, support.z - 2)
			util.TraceLine(line)

			if lineResult.Hit and not lineResult.StartSolid and math.abs(lineResult.HitPos.z - support.z) < 2 then
				hand.near = hand.near or reach
				hand.far = reach
			elseif hand.near and hand.far > hand.near + 6 then
				break
			else
				hand.near = nil
			end
		end

		hand.top = support.z
	end

	-- Direction, dans le monde, du point de l'écran où apparaît un point de l'arme en main.
	local function apparent(vm, point, eye, ang, ratio)
		local seen = WorldToLocal(vm:LocalToWorld(point), angle_zero, eye, ang)

		return seen, ang:Forward() * seen.x - ang:Right() * (seen.y * ratio) + ang:Up() * (seen.z * ratio)
	end

	function B.RestInHand(wep)
		local ply, vm = LocalPlayer(), wep.OwnerViewModel
		local points = W[wep:GetClass()].viewFeet
		if wep:GetOwner() ~= ply or not IsValid(vm) or not points or not wep.pos_cached then return end

		if hand.weapon ~= wep then
			hand.weapon, hand.shift, hand.applied, hand.near, hand.nextLook = wep, 0, 0, nil, 0
		end

		local target = 0
		local eye, ang = EyePos(), EyeAngles()
		local time = CurTime()

		if IsDeployed(wep) then
			if time >= hand.nextLook then
				hand.nextLook = time + 0.25
				lookAtSurface(ply, ang.y)
			end

			if hand.near then
				local worldTan = math.tan(math.rad(ply:GetFOV() / 2)) -- demi-largeur en 4:3
				hand.ratio = worldTan / math.tan(math.rad(wep.ViewModelFOV / 2))

				local middle = Vector((points[1][1] + points[2][1]) / 2, (points[1][2] + points[2][2]) / 2, points[1][3])
				local seen = apparent(vm, middle, eye, ang, hand.ratio)
				local pitch = math.rad(ang.p)
				local sin, cos = math.sin(pitch), math.cos(pitch)
				local height = eye.z - hand.top

				-- hauteur à l'écran d'un point de l'appui situé à distance de l'œil
				local function onSurface(distance)
					local slope = height / distance

					return seen.x * (sin - slope * cos) / (cos + slope * sin)
				end

				local natural = (seen.z - hand.applied) * hand.ratio
				local bottom = -0.75 * worldTan * seen.x -- bas de l'écran
				local far = onSurface(math.max(hand.far, hand.near + 6))
				-- pieds juste sous l'image : un léger relèvement suffit à les montrer posés
				local wanted = math.max(natural, math.min(natural + 1.2 * hand.ratio, bottom * 0.93, far))

				-- pieds visibles au-delà de l'appui : l'arme descend, au plus jusqu'à les sortir de l'image
				if wanted > bottom * 1.05 then
					wanted = math.min(wanted, math.max(far, bottom * 1.05))
				end

				-- bord de l'appui visible : les pieds passent au-dessus de lui, jamais devant sa face
				if onSurface(hand.near) > bottom then wanted = math.max(wanted, onSurface(hand.near + 3)) end

				target = math.Clamp(wanted / hand.ratio - (seen.z - hand.applied), -C.HandShift, C.HandShift)
			end
		else
			hand.near = nil
		end

		hand.shift = Lerp(1 - math.exp(-7 * RealFrameTime()), hand.shift, target)
		-- en visée, les organes de visée restent exactement à leur place
		hand.applied = hand.shift * (1 - math.Clamp((wep.IronSightsProgressUnpredicted or wep:GetIronSightsProgress()) * 1.2, 0, 1))
		wep.pos_cached.z = wep.pos_cached.z + hand.applied
		hand.frame = FrameNumber()
	end

	local contact = CreateMaterial("marnal_bipied_contact", "UnlitGeneric", {
		["$basetexture"] = "color/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1"
	})

	-- disque sombre au centre, transparent au bord : 16 triangles, sommets réutilisés d'une image à l'autre
	local rim = {}
	for i = 1, 17 do rim[i] = Vector(math.cos(i * math.pi / 8) * 2.4, math.sin(i * math.pi / 8) * 2.4, 0) end

	local function drawContact(spot, alpha)
		render.SetMaterial(contact)
		mesh.Begin(MATERIAL_TRIANGLES, 16)

		for i = 1, 16 do
			mesh.Position(spot + rim[i + 1])
			mesh.Color(0, 0, 0, 0)
			mesh.AdvanceVertex()
			mesh.Position(spot)
			mesh.Color(0, 0, 0, alpha)
			mesh.AdvanceVertex()
			mesh.Position(spot + rim[i])
			mesh.Color(0, 0, 0, 0)
			mesh.AdvanceVertex()
		end

		mesh.End()
	end

	-- Petite ombre sous chaque pied : l'arme en main n'en projette pas, et sans elle les pieds semblent flotter.
	hook.Add("PostDrawTranslucentRenderables", "MarnalBipied", function(depth, sky)
		local wep = hand.weapon
		if depth or sky or not hand.near or not IsValid(wep) or FrameNumber() - hand.frame > 1 or not IsDeployed(wep) then return end

		local ply, vm = LocalPlayer(), wep.OwnerViewModel
		if ply:GetActiveWeapon() ~= wep or ply:ShouldDrawLocalPlayer() or not IsValid(vm) then return end

		local alpha = 130 * math.Clamp(B.Opening(wep) * 2 - 1, 0, 1)
		if alpha < 1 then return end

		local eye, ang = EyePos(), EyeAngles()

		for _, point in ipairs(W[wep:GetClass()].viewFeet) do
			local _, direction = apparent(vm, Vector(point[1], point[2], point[3]), eye, ang, hand.ratio)

			if direction.z < -0.01 then
				local spot = eye + direction * ((hand.top + 0.2 - eye.z) / direction.z)
				local distance = math.Distance(spot.x, spot.y, eye.x, eye.y)

				if distance > hand.near and distance < hand.far + 3 then
					drawContact(spot, alpha)
				end
			end
		end
	end)

	-- Une copie de l'arme, décalée dans l'axe de la jambe et coupée au-dessus du pied, prolonge le tube.
	local copies = {}

	local function legCopy(ent, boneName)
		local model = ent:GetModel()
		local copy = copies[model]

		if not copy or not IsValid(copy.ent) then
			local cs = ClientsideModel(model, RENDERGROUP_OTHER)
			if not IsValid(cs) then return end

			cs:SetNoDraw(true)
			cs:SetPos(vector_origin)
			cs:SetAngles(angle_zero)
			cs:ResetSequence(0)
			cs:SetCycle(0)
			cs:SetPlaybackRate(0)
			cs:SetupBones()

			local bone = cs:LookupBone(boneName)
			local rest = bone and cs:GetBoneMatrix(bone)

			if not rest then
				cs:Remove()

				return
			end

			copy = {ent = cs, bone = bone, toRoot = rest:GetInverseTR()}
			copies[model] = copy
		end

		return copy
	end

	local function drawTelescope(ent, data, opening)
		local slide = data.slide * math.Clamp(opening * 2 - 1, 0, 1)
		local id = bipodGroup(ent)
		if slide <= 0 or not id then return end

		local copy = legCopy(ent, data.bone)
		local matrix = copy and ent:GetBoneMatrix(ent:LookupBone(data.bone) or -1)
		if not matrix then return end

		local cs = copy.ent
		local root = matrix * copy.toRoot
		local pos, ang = root:GetTranslation(), root:GetAngles()

		cs:SetBodygroup(id, ent:GetBodygroup(id))
		cs:SetSkin(ent:GetSkin())
		cs:SetMaterial(ent:GetMaterial())

		for i = 0, #ent:GetMaterials() - 1 do
			local material = ent:GetSubMaterial(i)
			if cs:GetSubMaterial(i) ~= material then cs:SetSubMaterial(i, material) end
		end

		local clipping = render.EnableClipping(true)

		for _, leg in ipairs(data.legs) do
			local point = matrix * Vector(leg[1][1], leg[1][2], leg[1][3])
			local axis = matrix * Vector(leg[1][1] + leg[2][1], leg[1][2] + leg[2][2], leg[1][3] + leg[2][3]) - point
			axis:Normalize()

			cs:SetPos(pos + axis * slide)
			cs:SetAngles(ang)
			cs:InvalidateBoneCache()
			cs:SetupBones()

			render.PushCustomClipPlane(axis, axis:Dot(point))
			cs:DrawModel()
			render.PopCustomClipPlane()
		end

		render.EnableClipping(clipping)
	end

	hook.Add("PostDrawViewModel", "MarnalBipied", function(vm, _, wep)
		local def = IsValid(wep) and W[wep:GetClass()]
		if not def or not def.telescope or vm ~= wep.OwnerViewModel or wep:GetHidden() then return end

		drawTelescope(vm, def.telescope.v, B.Opening(wep))
	end)

	function overrides:DrawWorldModel(base, ...)
		local feet = W[self:GetClass()].feet
		if feet then B.Rest(self, feet) end

		if W[self:GetClass()].pose then
			local open = B.Opening(self) > 0.5

			if open or self.BipiedPose then
				local id = self:LookupSequence(open and "deployed_idle" or "idle")
				if id >= 0 and self:GetSequence() ~= id then self:SetSequence(id) end

				self.BipiedPose = open
			end
		end

		local telescope = W[self:GetClass()].telescope
		if not telescope then return base(self, ...) end

		base(self, ...)
		drawTelescope(self, telescope.w, B.Opening(self))
	end

	-- Contre un muret, la base recule l'arme : le bipied est justement posé dessus.
	function overrides:CalculateNearWall(base, pos, ang)
		if IsDeployed(self) then return pos, ang end

		return base(self, pos, ang)
	end

	function overrides:Sway(base, pos, ang, ftv)
		if ftv or not IsDeployed(self) then return base(self, pos, ang, ftv) end

		local stillPos, stillAng = Vector(pos), Angle(ang)
		local newPos, newAng = base(self, pos, ang)

		return LerpVector(C.Sway, stillPos, newPos), LerpAngle(C.Sway, stillAng, newAng)
	end

	function overrides:WalkBob(base, pos, ang, breath, ...)
		return base(self, pos, ang, IsDeployed(self) and breath * C.Sway or breath, ...)
	end

	-- Geste des armes sans animation d'origine : l'arme plonge vers l'appui, bascule un peu, puis se cale.
	function overrides:CalculateViewModelOffset(base, delta)
		base(self, delta)
		B.RestInHand(self)

		local start = GetTable(self).BipiedGestureStart
		if not start then return end

		local progress = (CurTime() - start) / C.GestureTime

		if progress >= 1 or progress < 0 then
			self.BipiedGestureStart = nil

			return
		end

		local dip = math.sin(progress * math.pi) ^ 1.5
		local knock = progress > 0.6 and math.sin((progress - 0.6) / 0.4 * math.pi) * 0.35 or 0
		local pos, ang = self.pos_cached, self.ang_cached
		if not pos or not ang then return end

		pos.z = pos.z - 1.7 * dip - knock
		pos.y = pos.y + 0.8 * dip
		ang.p = ang.p - 5 * dip
		ang.r = ang.r - 11 * dip

		if progress > 0.62 and self.BipiedKnock ~= start and IsDeployed(self) then
			self.BipiedKnock = start
			self:EmitSound("TFA_TOM_UNIVERSAL_BIPOD_DEPLOYEND")
		end
	end

	CreateMaterial("marnal_bipied_masque", "UnlitGeneric", {["$basetexture"] = "color/white", ["$no_draw"] = "1"})
else
	function B.Opening(wep) return IsDeployed(wep) and 1 or 0 end
end

local function vec(t) return Vector(t[1], t[2], t[3]) end

local function element(model, data)
	return {
		type = "Model", model = model, legs = model, bone = data.bone, rel = "",
		pos = vec(data.pos), angle = Angle(data.ang[1], data.ang[2], data.ang[3]), size = Vector(data.size, data.size, data.size),
		color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {},
		bonemerge = false, active = true
	}
end

local function withElement(swep, key, item)
	local elements = table.Copy(swep[key] or {})
	elements[elements.bipod and "bipod" or "marnal_bipied"] = item -- MK14 : remplace son accessoire décoratif
	swep[key] = elements
end

-- La méthode d'origine : celle de l'arme si elle en a une, sinon celle de sa base, cherchée au premier appel
-- (les bases ne sont pas toujours déjà chargées quand l'arme est déclarée).
local function original(swep, name)
	local own = rawget(swep, name)
	if own then return function() return own end end

	local parent, found = swep.Base or "tfa_gun_base", nil

	return function()
		if found then return found end

		local cls = parent

		for _ = 1, 8 do
			local stored = weapons.GetStored(cls)
			if not stored then break end

			local method = rawget(stored, name)

			if method then
				found = method

				return found
			end

			if not stored.Base or stored.Base == cls then break end
			cls = stored.Base
		end
	end
end

local function install(swep, cls)
	local def = W[cls]
	if not def or rawget(swep, "MarnalBipied") then return end

	swep.MarnalBipied = true

	if TFA and TFA.Enum and TFA.Enum.InverseStatus then
		TFA.Enum.STATUS_BIPOD = STATUS
		TFA.Enum.InverseStatus[STATUS] = "STATUS_BIPOD"
	end

	if def.added then
		withElement(swep, swep.ViewModelElements and "ViewModelElements" or "VElements", element(HARRIS, def.added.v))
		withElement(swep, swep.WorldModelElements and "WorldModelElements" or "WElements", element(HARRIS_W, def.added.w))
	end

	local hidden = HIDDEN[cls]

	if hidden and CLIENT then
		for key, index in pairs({MaterialTable_V = hidden.v, MaterialTable_W = hidden.w}) do
			local materials = table.Copy(rawget(swep, key) or {})
			materials[index] = "!marnal_bipied_masque"
			swep[key] = materials
		end
	end

	for name, override in pairs(overrides) do
		local find = original(swep, name)

		swep[name] = function(self, ...) return override(self, find(), ...) end
	end
end

hook.Add("PreRegisterSWEP", "MarnalBipied", install)

-- Touche et aide à l'écran ----------------------------------------------------------------------------------------------

if SERVER then return end

local keyConVar = CreateClientConVar(KEY_CVAR, tostring(DEFAULT_KEY), false, true, "Touche du bipied, reprise du menu Paramètres")

local function syncKey()
	local binds = ParadoxMRP and ParadoxMRP.Binds
	local key = binds and binds.GetKey and tonumber(binds.GetKey("bipod")) or DEFAULT_KEY

	if key ~= keyConVar:GetInt() then keyConVar:SetInt(key) end
end

hook.Add("InitPostEntity", "MarnalBipiedTouche", syncKey)
hook.Add("ParadoxMRP:BindsChanged", "MarnalBipiedTouche", function() timer.Simple(0, syncKey) end)
timer.Simple(0, syncKey)

local function keyLabel()
	local binds = ParadoxMRP and ParadoxMRP.Binds
	local key = keyConVar:GetInt()

	if key == MOUSE_MIDDLE then return "Clic molette" end
	if binds and binds.GetKeyName then return binds.GetKeyName(key) end

	return string.upper(input.GetKeyName(key) or "?")
end

-- Le regard s'arrête au bout du débattement, sans à-coup : la commande envoyée est déjà bornée.
hook.Add("CreateMove", "MarnalBipied", function(cmd)
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or not IsDeployed(wep) then return end

	local ang = cmd:GetViewAngles()
	local axis = wep:GetBipiedYaw() / 100
	local yaw = AngleDifference(ang.y, axis)
	local pitch = math.Approach(ang.p, math.Clamp(ang.p, C.PitchUp, C.PitchDown), C.PitchTurn * FrameTime())
	local bounded = math.Clamp(yaw, -C.Yaw, C.Yaw)

	if bounded == yaw and pitch == ang.p then return end

	ang.p, ang.y = pitch, math.NormalizeAngle(axis + bounded)
	cmd:SetViewAngles(ang)
end)

local nextLook, ready, shown, hintSince = 0, false, 0, 0
local hint, hintColor, hintOutline = "", Color(235, 235, 228), Color(0, 0, 0)

hook.Add("HUDPaint", "MarnalBipied", function()
	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:GetActiveWeapon()

	if not B.Has(wep) or not GetTable(wep).GetBipied or ply:ShouldDrawLocalPlayer() and not ply:Alive() then
		shown = 0

		return
	end

	local time = RealTime()
	local deployed = IsDeployed(wep)

	if time > nextLook then
		nextLook = time + 0.2

		local now = deployed

		-- partout, le sol permet de s'allonger : l'aide ne s'affiche que devant un rebord ou déjà au sol
		if not now then
			local possible, _, eye = B.CanDeploy(ply, wep)
			local P = posture()
			now = possible and (not P or eye > P.Config.ProneEye or ply:Crouching()) or false
		end

		if now and not ready or deployed ~= B.WasDeployed then hintSince = time end

		ready, B.WasDeployed = now, deployed
		hint = "[" .. keyLabel() .. "]  " .. (deployed and "Replier le bipied" or "Poser le bipied")
	end

	-- Posé, l'aide s'efface au bout de quelques secondes pour laisser la visée libre.
	local wanted = ready and not (deployed and time - hintSince > 3) and wep:GetIronSightsProgress() < 0.5
	shown = math.Approach(shown, wanted and 1 or 0, RealFrameTime() * 6)
	if shown <= 0 then return end

	hintColor.a, hintOutline.a = 235 * shown, 150 * shown
	draw.SimpleTextOutlined(hint, "MarnalBipiedAide", ScrW() / 2, ScrH() * 0.72, hintColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, hintOutline)
end)

local function buildFont()
	surface.CreateFont("MarnalBipiedAide", {font = "Roboto Condensed", size = math.max(16, math.Round(ScrH() / 48)), weight = 600, extended = true})
end

buildFont()
hook.Add("OnScreenSizeChanged", "MarnalBipiedAide", buildFont)

hook.Add("TFA_PopulateKeyBindHints", "MarnalBipied", function(wep, keys)
	if B.Has(wep) then table.insert(keys, {label = "Bipied (rebord ou sol)", keys = {keyLabel()}}) end
end)

