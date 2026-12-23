-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/60-caisses.lua



































































KAVEN.Caisses = KAVEN.Caisses or {}
local C = KAVEN.Caisses





























C.Paliers = {
	{ id = "S", nom = "Secret",     couleur = Color(255, 59, 59),   hex = "#FF3B3B", valeur = 0, horsAide = true },
	{ id = "M", nom = "Mythique",   couleur = Color(255, 209, 102), hex = "#FFD166", valeur = 0 },
	{ id = "L", nom = "Légendaire", couleur = Color(255, 138, 76),  hex = "#FF8A4C", valeur = 3000000 },
	{ id = "E", nom = "Épique",     couleur = Color(183, 140, 242), hex = "#B78CF2", valeur = 375000 },
	{ id = "R", nom = "Rare",       couleur = Color(78, 168, 240),  hex = "#4EA8F0", valeur = 75000 },
	{ id = "C", nom = "Commun",     couleur = Color(143, 169, 176), hex = "#8FA9B0", valeur = 15000 },
}
C.Palier = {}
for i, p in ipairs(C.Paliers) do p.rang = i C.Palier[p.id] = p end

C.PalierSerie = { S = true, M = true }

C.TauxStatTrak = 0.10
C.BonusStatTrak = 1.5
C.EstimeMythique = 12000000


C.EstimeSecret = 22000000





C.Jour = { caisse = "kill_confirmed", bonus = "wild_lotus", jours = 7, minutes = 10 }










C.PaiementMin = 149
C.Remises = { { n = 5, r = 0.10 }, { n = 10, r = 0.15 }, { n = 25, r = 0.20 } }












C.PremierAchatMax = 10





















C.PremiereOuverture = { L = 0, chance = 0 }

C.EclatsCle = 100
C.EclatsCadeau = "kill_confirmed"


function C.EclatsDe(caisseId)
	local c = C.ParId[caisseId]
	return c and math.max(2, math.floor(c.prix / 25 + 0.5)) or 0
end




C.FiletLegendaire = math.huge













































C.Liste = {


















	{

		id = "kill_confirmed", nom = "COUP D'ESSAI", prix = 50, dollars = 175000, vedette = "usp_kill_confirmed",
		desc = "Une clé offerte chaque jour. La Kill Confirmed et la Desert Hydra peuvent tomber.",
		amb = "255,138,40", accent = "#FFB070",
		chances = { L = 0.272, E = 0.85, R = 11.054, C = 87.824 },
		objets = {
			{ id = "usp_kill_confirmed", p = "L", chance = 0.034 },
			{ id = "awp_hydra", p = "L", chance = 0.034 },
			{ id = "mac10_neonrider", p = "L", chance = 0.034 },
			{ id = "mac10_nacre", p = "L", chance = 0.034 },
			{ id = "mp9_starlight", p = "L", chance = 0.034 },
			{ id = "sawedoff_kisslove", p = "L", chance = 0.034 },
			{ id = "xm1014_caritas", p = "L", chance = 0.034 },
			{ id = "nova_antique", p = "L", chance = 0.034 },
			{ id = "awp_limbo_snake", p = "E", chance = 0.17 },
			{ id = "glock_liquescent", p = "E", chance = 0.17 },
			{ id = "mp9_island_floral", p = "E", chance = 0.17 },
			{ id = "sawedoff_devourer", p = "E", chance = 0.17 },
			{ id = "xm1014_spectrum", p = "E", chance = 0.17 },
			{ id = "usp_cyrex", p = "R", chance = 2.2108 },
			{ id = "glock_moon_rabbit", p = "R", chance = 2.2108 },
			{ id = "mac10_redhot", p = "R", chance = 2.2108 },
			{ id = "mp9_food_chain", p = "R", chance = 2.2108 },
			{ id = "nova_sci_fi", p = "R", chance = 2.2108 },
			{ id = "mp9_deadly_poison", p = "C", chance = 4.1821 },
			{ id = "mac10_fish_bait", p = "C", chance = 4.1821 },
			{ id = "mp9_goo", p = "C", chance = 4.1821 },
			{ id = "deagle_corroden", p = "C", chance = 4.1821 },
			{ id = "mac10_checker", p = "C", chance = 4.1821 },
			{ id = "glock_dark_fall", p = "C", chance = 4.1821 },
			{ id = "m4a1_metritera", p = "C", chance = 4.1821 },
			{ id = "xm1014_watchdog", p = "C", chance = 4.1821 },
			{ id = "m4a1_milspec", p = "C", chance = 4.1821 },
			{ id = "mp9_superlight", p = "C", chance = 4.1821 },
			{ id = "sawedoff_fubar", p = "C", chance = 4.1821 },
			{ id = "xm1014_oxide_blaze", p = "C", chance = 4.1821 },
			{ id = "usp_voltage", p = "C", chance = 4.1821 },
			{ id = "usp_tactical_camo", p = "C", chance = 4.1821 },
			{ id = "glock_elite_camo", p = "C", chance = 4.1821 },
			{ id = "ak47_strone", p = "C", chance = 4.1821 },
			{ id = "nova_ranger", p = "C", chance = 4.1821 },
			{ id = "nova_walnut", p = "C", chance = 4.1821 },
			{ id = "awp_exoskeleton", p = "C", chance = 4.1821 },
			{ id = "sawedoff_black_sand", p = "C", chance = 4.1821 },
			{ id = "mac10_monkeyflage", p = "C", chance = 4.1821 },
		},
	},
	{

		id = "printstream", nom = "SANG-FROID", prix = 99, dollars = 350000, vedette = "m4a1_printstream",
		desc = "Les deux Printstream : la M4A1-S et la Desert Eagle.",
		amb = "130,215,255", accent = "#BFEBFF",
		chances = { M = 0.2805, L = 0.5576, E = 4, R = 95.1619 },
		objets = {
			{ id = "m4a1_printstream", p = "M", chance = 0.14025 },
			{ id = "deagle_printstream", p = "M", chance = 0.14025 },
			{ id = "deagle_mecha", p = "L", chance = 0.185867 },
			{ id = "glock_noir", p = "L", chance = 0.185867 },
			{ id = "awp_enamel", p = "L", chance = 0.185867 },
			{ id = "m4a1_nightmare", p = "E", chance = 1.33333 },
			{ id = "deagle_exo", p = "E", chance = 1.33333 },
			{ id = "usp_cut", p = "E", chance = 1.33333 },
			{ id = "m4a1_basilisk", p = "R", chance = 13.5946 },
			{ id = "m4a1_ct_elegant_update", p = "R", chance = 13.5946 },
			{ id = "m4a4_chopper_ghost", p = "R", chance = 13.5946 },
			{ id = "awp_strone", p = "R", chance = 13.5946 },
			{ id = "deagle_corinthian", p = "R", chance = 13.5946 },
			{ id = "usp_progressiv", p = "R", chance = 13.5946 },
			{ id = "glock_wrathys", p = "R", chance = 13.5946 },
		},
	},
	{

		id = "wild_lotus", nom = "KALASH", prix = 149, dollars = 525000, vedette = "ak47_island_floral",
		desc = "Deux AK de légende : la Wild Lotus et la Gold Arabesque.",
		amb = "255,200,70", accent = "#FFE08A",
		chances = { M = 0.442, L = 0.884, E = 6, R = 92.674 },
		objets = {
			{ id = "ak47_island_floral", p = "M", chance = 0.221 },
			{ id = "ak47_gold_arabesque", p = "M", chance = 0.221 },
			{ id = "ak47_empress", p = "L", chance = 0.294667 },
			{ id = "ak47_anarchy", p = "L", chance = 0.294667 },
			{ id = "m4a1_snakebite_gold", p = "L", chance = 0.294667 },
			{ id = "ak47_phantom_disruptor", p = "E", chance = 2 },
			{ id = "m4a4_hellfire", p = "E", chance = 2 },
			{ id = "deagle_exo", p = "E", chance = 2, invite = true },
			{ id = "ak47_mastery", p = "R", chance = 13.2391 },
			{ id = "ak47_aztec", p = "R", chance = 13.2391 },
			{ id = "ak47_professional", p = "R", chance = 13.2391 },
			{ id = "awp_mastery", p = "R", chance = 13.2391 },
			{ id = "deagle_aureus", p = "R", chance = 13.2391 },
			{ id = "glock_moon_rabbit", p = "R", chance = 13.2391, invite = true },
			{ id = "m4a4_chopper_ghost", p = "R", chance = 13.2391, invite = true },
		},
	},
	{

		id = "neo_noir", nom = "BÊTE NOIRE", prix = 290, dollars = 1000000, vedette = "ak47_bloodsport",
		desc = "Quatre Mythiques dans la même caisse. La plus généreuse.",
		amb = "255,46,56", accent = "#FF7A82",
		chances = { M = 0.9, L = 1.8, E = 11, R = 86.3 },
		objets = {
			{ id = "ak47_bloodsport", p = "M", chance = 0.225 },
			{ id = "awp_neonoir", p = "M", chance = 0.225 },
			{ id = "m4a1_hyper_beast", p = "M", chance = 0.225 },
			{ id = "deagle_aggressor", p = "M", chance = 0.225 },
			{ id = "m4a4_emperor", p = "L", chance = 0.36 },
			{ id = "m4a4_neo_noir", p = "L", chance = 0.36 },
			{ id = "m4a1_soultaker", p = "L", chance = 0.36 },
			{ id = "awp_enamel", p = "L", chance = 0.36, invite = true },
			{ id = "ak47_empress", p = "L", chance = 0.36, invite = true },
			{ id = "ak47_phantom_disruptor", p = "E", chance = 2.2, invite = true },
			{ id = "m4a4_hellfire", p = "E", chance = 2.2, invite = true },
			{ id = "m4a1_nightmare", p = "E", chance = 2.2, invite = true },
			{ id = "usp_cut", p = "E", chance = 2.2, invite = true },
			{ id = "awp_limbo_snake", p = "E", chance = 2.2, invite = true },
			{ id = "ak47_professional", p = "R", chance = 10.7875, invite = true },
			{ id = "ak47_mastery", p = "R", chance = 10.7875, invite = true },
			{ id = "awp_strone", p = "R", chance = 10.7875, invite = true },
			{ id = "awp_mastery", p = "R", chance = 10.7875, invite = true },
			{ id = "m4a1_basilisk", p = "R", chance = 10.7875, invite = true },
			{ id = "m4a4_chopper_ghost", p = "R", chance = 10.7875, invite = true },
			{ id = "deagle_aureus", p = "R", chance = 10.7875, invite = true },
			{ id = "usp_cyrex", p = "R", chance = 10.7875, invite = true },
		},
	},
	{

		id = "vice", nom = "SECONDE PEAU", prix = 215, dollars = 750000, vedette = "gants_sport_pandoras_box",
		desc = "Les 42 paires de gants. La Pandora's Box et la Vice peuvent tomber.",
		amb = "190,92,255", accent = "#D9A6FF",
		chances = { M = 0.65, L = 1.3, E = 8.5, R = 89.55 },
		objets = {
			{ id = "gants_sport_amphibious", p = "M", chance = 0.1625 },
			{ id = "gants_sport_hedge_maze", p = "M", chance = 0.1625 },
			{ id = "gants_sport_pandoras_box", p = "M", chance = 0.1625 },
			{ id = "gants_sport_vice", p = "M", chance = 0.1625 },
			{ id = "gants_driver_imperial_plaid", p = "L", chance = 0.1625 },
			{ id = "gants_driver_king_snake", p = "L", chance = 0.1625 },
			{ id = "gants_moto_pow", p = "L", chance = 0.1625 },
			{ id = "gants_moto_sand", p = "L", chance = 0.1625 },
			{ id = "gants_moto_spearmint", p = "L", chance = 0.1625 },
			{ id = "gants_specialist_crimson_kimono", p = "L", chance = 0.1625 },
			{ id = "gants_specialist_marble_fade", p = "L", chance = 0.1625 },
			{ id = "gants_sport_superconductor", p = "L", chance = 0.1625 },
			{ id = "gants_driver_crimson_weave", p = "E", chance = 0.85 },
			{ id = "gants_handwrap_cobalt_skulls", p = "E", chance = 0.85 },
			{ id = "gants_handwrap_slaughter", p = "E", chance = 0.85 },
			{ id = "gants_moto_cool_mint", p = "E", chance = 0.85 },
			{ id = "gants_moto_polygon", p = "E", chance = 0.85 },
			{ id = "gants_specialist_crimson_web", p = "E", chance = 0.85 },
			{ id = "gants_specialist_emerald_web", p = "E", chance = 0.85 },
			{ id = "gants_specialist_field_agent", p = "E", chance = 0.85 },
			{ id = "gants_sport_omega", p = "E", chance = 0.85 },
			{ id = "gants_sport_slingshot", p = "E", chance = 0.85 },
			{ id = "gants_driver_black_tie", p = "R", chance = 4.4775 },
			{ id = "gants_driver_convoy", p = "R", chance = 4.4775 },
			{ id = "gants_driver_queen_jaguar", p = "R", chance = 4.4775 },
			{ id = "gants_driver_rezan_the_red", p = "R", chance = 4.4775 },
			{ id = "gants_driver_snow_leopard", p = "R", chance = 4.4775 },
			{ id = "gants_handwrap_badlands", p = "R", chance = 4.4775 },
			{ id = "gants_handwrap_caution", p = "R", chance = 4.4775 },
			{ id = "gants_handwrap_leather", p = "R", chance = 4.4775 },
			{ id = "gants_handwrap_overprint", p = "R", chance = 4.4775 },
			{ id = "gants_handwrap_spruce_ddpat", p = "R", chance = 4.4775 },
			{ id = "gants_moto_eclipse", p = "R", chance = 4.4775 },
			{ id = "gants_moto_finish_line", p = "R", chance = 4.4775 },
			{ id = "gants_moto_smoke_out", p = "R", chance = 4.4775 },
			{ id = "gants_specialist_buckshot", p = "R", chance = 4.4775 },
			{ id = "gants_specialist_forest_ddpat", p = "R", chance = 4.4775 },
			{ id = "gants_specialist_foundation", p = "R", chance = 4.4775 },
			{ id = "gants_specialist_mogul", p = "R", chance = 4.4775 },
			{ id = "gants_sport_arid", p = "R", chance = 4.4775 },
			{ id = "gants_sport_big_game", p = "R", chance = 4.4775 },
			{ id = "gants_sport_nocts", p = "R", chance = 4.4775 },
		},
	},
	{

		id = "cosmetiques", nom = "COUP DE FOLIE", prix = 215, dollars = 750000, vedette = "cosm_microondes",
		desc = "Un truc absurde sur toi, et toute la ville le voit.",
		amb = "170,240,50", accent = "#D4FF7A",
		chances = { M = 0.65, L = 1.3, E = 8.5, R = 89.55 },
		objets = {
			{ id = "cosm_bebe", p = "M", chance = 0.216667 },
			{ id = "cosm_deuxieme_tete", p = "M", chance = 0.216667 },
			{ id = "cosm_microondes", p = "M", chance = 0.216667 },
			{ id = "cosm_helico", p = "L", chance = 0.433333 },
			{ id = "cosm_ange_demon", p = "L", chance = 0.433333 },
			{ id = "cosm_gardes", p = "L", chance = 0.433333 },
			{ id = "cosm_collier_or", p = "E", chance = 2.125 },
			{ id = "cosm_poule", p = "E", chance = 2.125 },
			{ id = "cosm_violon", p = "E", chance = 2.125 },
			{ id = "cosm_bouton_rouge", p = "E", chance = 2.125 },
			{ id = "cosm_gants_boxe", p = "R", chance = 29.85 },
			{ id = "cosm_hotdog", p = "R", chance = 29.85 },
			{ id = "cosm_pq", p = "R", chance = 29.85 },
		},
	},

	{
		id = "bloodsport", nom = "BLOODSPORT", prix = 599, dollars = 1575000, vedette = "ak47_bloodsport", retiree = true,
		desc = "Bloodsport et Hyper Beast : que dans cette caisse.",
		amb = "255,46,61", accent = "#FF6B76",
		chances = { M = 1.904, L = 3.808, E = 7.14, R = 76.328, C = 10.82 },
		objets = {
			{ id = "ak47_bloodsport", p = "M", chance = 0.952 },
			{ id = "m4a1_hyper_beast", p = "M", chance = 0.952 },
			{ id = "ak47_anarchy", p = "L", chance = 0.736842, invite = true },
			{ id = "m4a4_emperor", p = "L", chance = 1.178948, invite = true },
			{ id = "ak47_empress", p = "L", chance = 1.842106 },
			{ id = "awp_enamel", p = "L", chance = 1.842106 },
			{ id = "m4a1_nightmare", p = "E", chance = 3.294118, invite = true },
			{ id = "deagle_exo", p = "E", chance = 5.270589, invite = true },
			{ id = "ak47_phantom_disruptor", p = "E", chance = 8.235294 },
			{ id = "usp_cyrex", p = "R", chance = 50.4, invite = true },
			{ id = "nova_walnut", p = "C", chance = 0.461395, invite = true },
			{ id = "usp_voltage", p = "C", chance = 0.461395, invite = true },
			{ id = "awp_strone", p = "R", chance = 0.72093 },
			{ id = "ak47_professional", p = "R", chance = 0.72093 },
			{ id = "m4a1_basilisk", p = "R", chance = 0.72093 },
			{ id = "m4a1_ct_elegant_update", p = "R", chance = 0.72093 },
			{ id = "glock_elite_camo", p = "C", chance = 1.153488 },
		},
	},
	{
		id = "pandoras_box", nom = "PANDORA'S BOX", prix = 499, dollars = 1750000, vedette = "gants_sport_pandoras_box", retiree = true,
		desc = "Les gants les plus rares de la ville. La Pandora's Box t'attend.",
		amb = "150,90,255", accent = "#B48CFF",
		chances = { M = 1.564, L = 3.128, E = 7.82, R = 87.488 },
		objets = {
			{ id = "gants_sport_pandoras_box", p = "M", chance = 0.782 },
			{ id = "gants_sport_hedge_maze", p = "M", chance = 0.782 },



			{ id = "gants_driver_imperial_plaid", p = "L", chance = 0.9775 },
			{ id = "gants_specialist_crimson_kimono", p = "L", chance = 0.9775 },
			{ id = "gants_specialist_marble_fade", p = "L", chance = 0.9775 },
			{ id = "gants_driver_king_snake", p = "L", chance = 0.9775 },
			{ id = "gants_specialist_emerald_web", p = "E", chance = 3.128 },
			{ id = "gants_sport_omega", p = "E", chance = 3.128 },
			{ id = "gants_specialist_field_agent", p = "E", chance = 3.128 },
			{ id = "gants_handwrap_cobalt_skulls", p = "E", chance = 3.128 },
			{ id = "gants_moto_polygon", p = "E", chance = 3.128 },
			{ id = "gants_sport_nocts", p = "R", chance = 14.72 },
			{ id = "gants_specialist_mogul", p = "R", chance = 14.72 },
			{ id = "gants_driver_snow_leopard", p = "R", chance = 14.72 },
			{ id = "gants_driver_queen_jaguar", p = "R", chance = 14.72 },
			{ id = "gants_handwrap_overprint", p = "R", chance = 14.72 },
			{ id = "gants_handwrap_leather", p = "R", chance = 1.0572 },
			{ id = "gants_specialist_forest_ddpat", p = "R", chance = 1.0572 },
			{ id = "gants_moto_smoke_out", p = "R", chance = 1.0572 },
			{ id = "gants_driver_convoy", p = "R", chance = 1.0572 },
			{ id = "gants_handwrap_spruce_ddpat", p = "R", chance = 1.0572 },
		},
	},
	{



		id = "gold_arabesque", nom = "GOLD ARABESQUE", prix = 499, dollars = 1250000, vedette = "ak47_gold_arabesque", retiree = true,
		desc = "L'AK en or, le seul Mythique de la caisse.",
		amb = "255,201,74", accent = "#FFE29A",
		chances = { M = 1.564, L = 3.128, E = 7.82, R = 82.202, C = 5.286 },
		objets = {
			{ id = "ak47_gold_arabesque", p = "M", chance = 1.314285 },


			{ id = "m4a1_soultaker", p = "L", chance = 0.4, invite = true },
			{ id = "m4a1_snakebite_gold", p = "L", chance = 1 },
			{ id = "m4a4_emperor", p = "L", chance = 1.600001 },
			{ id = "nova_antique", p = "L", chance = 1.600001 },
			{ id = "deagle_exo", p = "E", chance = 9.2 },
			{ id = "xm1014_spectrum", p = "E", chance = 9.2 },
			{ id = "glock_moon_rabbit", p = "R", chance = 21.02857, invite = true },
			{ id = "mac10_redhot", p = "R", chance = 52.57143 },
			{ id = "mp9_deadly_poison", p = "C", chance = 0.107586, invite = true },
			{ id = "sawedoff_fubar", p = "C", chance = 0.107586, invite = true },
			{ id = "deagle_aureus", p = "R", chance = 0.268965 },
			{ id = "deagle_corinthian", p = "R", chance = 0.268965 },
			{ id = "glock_dark_fall", p = "C", chance = 0.268965 },
			{ id = "mac10_checker", p = "C", chance = 0.268965 },
			{ id = "usp_progressiv", p = "R", chance = 0.268965 },
		},
	},
	{


		id = "gungnir", nom = "GUNGNIR", prix = 749, dollars = 1875000, vedette = "awp_dragon", retiree = true,
		desc = "Le sommet : la Gungnir et le Dragon Lore.",
		amb = "90,184,255", accent = "#A9DBFF",
		chances = { M = 2.38, L = 4.76, E = 8.925, R = 73.115, C = 10.82 },
		objets = {
			{ id = "awp_dragon", p = "M", chance = 1.12 },
			{ id = "awp_gungnir", p = "M", chance = 1.68 },
			{ id = "ak47_anarchy", p = "L", chance = 0.921052, invite = true },
			{ id = "m4a4_emperor", p = "L", chance = 1.473685, invite = true },
			{ id = "ak47_empress", p = "L", chance = 2.302632 },
			{ id = "awp_enamel", p = "L", chance = 2.302632 },
			{ id = "m4a1_nightmare", p = "E", chance = 4.117647, invite = true },
			{ id = "deagle_exo", p = "E", chance = 6.588236, invite = true },
			{ id = "ak47_phantom_disruptor", p = "E", chance = 10.294117 },
			{ id = "usp_cyrex", p = "R", chance = 63, invite = true },
			{ id = "nova_walnut", p = "C", chance = 0.576744, invite = true },
			{ id = "usp_voltage", p = "C", chance = 0.576744, invite = true },
			{ id = "awp_strone", p = "R", chance = 0.901163 },
			{ id = "ak47_professional", p = "R", chance = 0.901163 },
			{ id = "m4a1_basilisk", p = "R", chance = 0.901163 },
			{ id = "m4a1_ct_elegant_update", p = "R", chance = 0.901163 },
			{ id = "glock_elite_camo", p = "C", chance = 1.44186 },
		},
	},
	{








		id = "noel", nom = "RÉVEILLON", prix = 215, vedette = "awp_noel",
		evenement = { edition = "NOËL", debut = 1797483600, fin = 1798239599, exclusivite = "Noël 2026", sansAvant = true, jusque = "jusqu'au 25 décembre, 23h59" },
		desc = "Deux skins faits pour KAVEN.",
		amb = "255,96,92", accent = "#FFD98A",
		chances = { S = 0.3, M = 0.65, L = 1.3, E = 8.5, R = 89.25 },
		objets = {
			{ id = "awp_noel", p = "S", chance = 0.15 },
			{ id = "ak47_noel", p = "S", chance = 0.15 },
			{ id = "ak47_fireserpent", p = "M", chance = 0.325 },
			{ id = "awp_zone9", p = "M", chance = 0.325 },
			{ id = "glock_warmaiden", p = "L", chance = 0.325 },
			{ id = "m4a1_soultaker", p = "L", chance = 0.325, invite = true },
			{ id = "usp_kill_confirmed", p = "L", chance = 0.325, invite = true },
			{ id = "m4a4_emperor", p = "L", chance = 0.325, invite = true },
			{ id = "ak47_point_disarray", p = "E", chance = 1.7 },
			{ id = "m4a4_hellfire", p = "E", chance = 1.7, invite = true },
			{ id = "awp_limbo_snake", p = "E", chance = 1.7, invite = true },
			{ id = "m4a1_nightmare", p = "E", chance = 1.7, invite = true },
			{ id = "glock_liquescent", p = "E", chance = 1.7, invite = true },
			{ id = "ak47_mastery", p = "R", chance = 9.91667, invite = true },
			{ id = "awp_strone", p = "R", chance = 9.91667, invite = true },
			{ id = "m4a4_chopper_ghost", p = "R", chance = 9.91667, invite = true },
			{ id = "m4a1_ct_elegant_update", p = "R", chance = 9.91667, invite = true },
			{ id = "deagle_aureus", p = "R", chance = 9.91667, invite = true },
			{ id = "usp_cyrex", p = "R", chance = 9.91667, invite = true },
			{ id = "glock_moon_rabbit", p = "R", chance = 9.91667, invite = true },
			{ id = "mp9_food_chain", p = "R", chance = 9.91667, invite = true },
			{ id = "mac10_redhot", p = "R", chance = 9.91667, invite = true },
		},
	},
	{
		id = "black_friday", nom = "WILDFIRE", prix = 210, vedette = "awp_wildfire",



		evenement = { edition = "BLACK FRIDAY", debut = 1795791600, fin = 1795906799, exclusivite = "Black Friday 2026", sansAvant = true },

		desc = "L'AWP Wildfire : 10 dans tout le serveur. Ce week-end seulement.",
		amb = "255,94,40", accent = "#FF7A45",
		chances = { S = 0.3, M = 0.6, L = 1.76, E = 5, R = 45.44, C = 46.9 },
		objets = {
			{ id = "awp_wildfire", p = "S", chance = 0.3 },
			{ id = "m4a4_howling", p = "M", chance = 0.3, invite = true },
			{ id = "m4a1_printstream", p = "M", chance = 0.3, invite = true },
			{ id = "ak47_empress", p = "L", chance = 0.55, invite = true },
			{ id = "m4a1_soultaker", p = "L", chance = 0.55, invite = true },
			{ id = "usp_kill_confirmed", p = "L", chance = 0.55, invite = true },
			{ id = "glock_noir", p = "L", chance = 0.55, invite = true },
			{ id = "m4a4_hellfire", p = "E", chance = 1.666667, invite = true },
			{ id = "xm1014_spectrum", p = "E", chance = 1.666667, invite = true },
			{ id = "awp_limbo_snake", p = "E", chance = 1.666667, invite = true },
			{ id = "m4a1_nightmare", p = "E", chance = 1.666667, invite = true },
			{ id = "sawedoff_devourer", p = "E", chance = 1.666667, invite = true },
			{ id = "ak47_phantom_disruptor", p = "E", chance = 1.666667, invite = true },
			{ id = "mac10_redhot", p = "R", chance = 10, invite = true },
			{ id = "usp_cyrex", p = "R", chance = 10, invite = true },
			{ id = "mp9_food_chain", p = "R", chance = 10, invite = true },
			{ id = "glock_moon_rabbit", p = "R", chance = 10, invite = true },
			{ id = "xm1014_oxide_blaze", p = "C", chance = 7.855, invite = true },
			{ id = "deagle_corroden", p = "C", chance = 7.855, invite = true },
			{ id = "glock_wrathys", p = "R", chance = 7.855, invite = true },
			{ id = "mp9_deadly_poison", p = "C", chance = 7.855, invite = true },
			{ id = "sawedoff_black_sand", p = "C", chance = 7.855, invite = true },
			{ id = "awp_strone", p = "R", chance = 7.855, invite = true },
		},
	},
}








C.Skins = {
	ak47_anarchy = { arme = "AK-47", nom = "Neon Revolution", palier = "L" },
	ak47_aztec = { arme = "AK-47", nom = "Uncharted", palier = "R" },
	ak47_empress = { arme = "AK-47", nom = "The Empress", palier = "L" },
	ak47_gold_arabesque = { arme = "AK-47", nom = "Gold Arabesque", palier = "M" },
	ak47_island_floral = { arme = "AK-47", nom = "Wild Lotus", palier = "M" },
	ak47_mastery = { arme = "AK-47", nom = "Elite Build", palier = "R" },
	ak47_phantom_disruptor = { arme = "AK-47", nom = "Phantom Disruptor", palier = "E" },
	ak47_professional = { arme = "AK-47", nom = "Slate", palier = "R" },
	ak47_strone = { arme = "AK-47", nom = "Steel Delta", palier = "C" },
	awp_dragon = { arme = "AWP", nom = "Dragon Lore", palier = "M" },
	awp_enamel = { arme = "AWP", nom = "The Prince", palier = "L" },
	awp_exoskeleton = { arme = "AWP", nom = "Exoskeleton", palier = "C" },
	awp_gungnir = { arme = "AWP", nom = "Gungnir", palier = "M" },
	awp_hydra = { arme = "AWP", nom = "Desert Hydra", palier = "L" },
	awp_limbo_snake = { arme = "AWP", nom = "Duality", palier = "E" },
	awp_mastery = { arme = "AWP", nom = "Elite Build", palier = "R" },
	awp_strone = { arme = "AWP", nom = "Black Nile", palier = "R" },
	awp_wildfire = { arme = "AWP", nom = "Wildfire", palier = "S" },

	awp_noel = { arme = "AWP", nom = "Nuit de Noël", palier = "S" },
	ak47_noel = { arme = "AK-47", nom = "Pain d'épices", palier = "S" },
	deagle_aggressor = { arme = "Desert Eagle", nom = "Code Red", palier = "M" },


	ak47_bloodsport = { arme = "AK-47", nom = "Bloodsport", palier = "M" },
	awp_neonoir = { arme = "AWP", nom = "Neo-Noir", palier = "M" },
	deagle_aureus = { arme = "Desert Eagle", nom = "Conspiracy", palier = "R" },
	deagle_corinthian = { arme = "Desert Eagle", nom = "Corinthian", palier = "R" },
	deagle_corroden = { arme = "Desert Eagle", nom = "Oxide Blaze", palier = "C" },
	deagle_exo = { arme = "Desert Eagle", nom = "Light Rail", palier = "E" },
	deagle_mecha = { arme = "Desert Eagle", nom = "Mecha Industries", palier = "L" },
	glock_dark_fall = { arme = "Glock-18", nom = "Ironwork", palier = "C" },
	glock_elite_camo = { arme = "Glock-18", nom = "Winterized", palier = "C" },
	glock_liquescent = { arme = "Glock-18", nom = "Water Elemental", palier = "E" },
	glock_moon_rabbit = { arme = "Glock-18", nom = "Umbral Rabbit", palier = "R" },
	glock_noir = { arme = "Glock-18", nom = "Neo-Noir", palier = "L" },
	glock_wrathys = { arme = "Glock-18", nom = "Wraiths", palier = "R" },
	m4a1_basilisk = { arme = "M4A1-S", nom = "Basilisk", palier = "R" },
	m4a1_ct_elegant_update = { arme = "M4A1-S", nom = "Guardian", palier = "R" },
	m4a1_metritera = { arme = "M4A1-S", nom = "Briefing", palier = "C" },
	m4a1_milspec = { arme = "M4A1-S", nom = "Mud-Spec", palier = "C" },
	m4a1_nightmare = { arme = "M4A1-S", nom = "Nightmare", palier = "E" },
	m4a1_printstream = { arme = "M4A1-S", nom = "Printstream", palier = "M" },
	m4a1_snakebite_gold = { arme = "M4A1-S", nom = "Golden Coil", palier = "L" },
	m4a1_soultaker = { arme = "M4A1-S", nom = "Chantico’s Fire", palier = "L" },
	m4a4_chopper_ghost = { arme = "M4A4", nom = "Magnesium", palier = "R" },
	m4a4_emperor = { arme = "M4A4", nom = "The Emperor", palier = "L" },
	m4a4_hellfire = { arme = "M4A4", nom = "Hellfire", palier = "E" },
	m4a4_howling = { arme = "M4A4", nom = "Howl", palier = "M" },
	m4a4_neo_noir = { arme = "M4A4", nom = "Neo-Noir", palier = "L" },
	mac10_checker = { arme = "MAC-10", nom = "Calf Skin", palier = "C" },
	mac10_fish_bait = { arme = "MAC-10", nom = "Whitefish", palier = "C" },
	mac10_monkeyflage = { arme = "MAC-10", nom = "Monkeyflage", palier = "C" },
	mac10_nacre = { arme = "MAC-10", nom = "Disco Tech", palier = "L" },
	mac10_neonrider = { arme = "MAC-10", nom = "Neon Rider", palier = "L" },
	mac10_redhot = { arme = "MAC-10", nom = "Heat", palier = "R" },
	mp9_deadly_poison = { arme = "MP9", nom = "Deadly Poison", palier = "C" },
	mp9_food_chain = { arme = "MP9", nom = "Food Chain", palier = "R" },
	mp9_goo = { arme = "MP9", nom = "Goo", palier = "C" },
	mp9_island_floral = { arme = "MP9", nom = "Wild Lily", palier = "E" },
	mp9_starlight = { arme = "MP9", nom = "Starlight Protector", palier = "L" },
	mp9_superlight = { arme = "MP9", nom = "Featherweight", palier = "C" },
	nova_antique = { arme = "Nova", nom = "Antique", palier = "L" },
	nova_ranger = { arme = "Nova", nom = "Ranger", palier = "C" },
	nova_sci_fi = { arme = "Nova", nom = "Exo", palier = "R" },
	nova_walnut = { arme = "Nova", nom = "Walnut", palier = "C" },
	sawedoff_black_sand = { arme = "Sawed-Off", nom = "Black Sand", palier = "C" },
	sawedoff_devourer = { arme = "Sawed-Off", nom = "Devourer", palier = "E" },
	sawedoff_fubar = { arme = "Sawed-Off", nom = "Fubar", palier = "C" },
	sawedoff_kisslove = { arme = "Sawed-Off", nom = "Kiss♥Love", palier = "L" },
	usp_cut = { arme = "USP-S", nom = "Cortex", palier = "E" },
	usp_cyrex = { arme = "USP-S", nom = "Cyrex", palier = "R" },
	usp_kill_confirmed = { arme = "USP-S", nom = "Kill Confirmed", palier = "L" },
	usp_progressiv = { arme = "USP-S", nom = "Torque", palier = "R" },
	usp_tactical_camo = { arme = "USP-S", nom = "Desert Tactical", palier = "C" },
	usp_voltage = { arme = "USP-S", nom = "Lead Conduit", palier = "C" },
	xm1014_caritas = { arme = "XM1014", nom = "Tranquility", palier = "L" },
	xm1014_oxide_blaze = { arme = "XM1014", nom = "Oxide Blaze", palier = "C" },
	xm1014_spectrum = { arme = "XM1014", nom = "Black Tie", palier = "E" },
	xm1014_watchdog = { arme = "XM1014", nom = "Watchdog", palier = "C" },



	ak47_point_disarray = { arme = "AK-47", nom = "Point Disarray", palier = "E" },
	glock_warmaiden = { arme = "Glock-18", nom = "Bullet Queen", palier = "L" },



	deagle_printstream = { arme = "Desert Eagle", nom = "Printstream", palier = "M" },
	m4a1_hyper_beast = { arme = "M4A1-S", nom = "Hyper Beast", palier = "M" },
	awp_zone9 = { arme = "AWP", nom = "Asiimov", palier = "M" },
	ak47_fireserpent = { arme = "AK-47", nom = "Fire Serpent", palier = "M" },
	awp_medusa = { arme = "AWP", nom = "Medusa", palier = "M" },



	gants_driver_black_tie = { arme = "Gants", famille = "Driver Gloves", nom = "Black Tie", palier = "R", gant = true },
	gants_driver_convoy = { arme = "Gants", famille = "Driver Gloves", nom = "Convoy", palier = "R", gant = true },
	gants_driver_crimson_weave = { arme = "Gants", famille = "Driver Gloves", nom = "Crimson Weave", palier = "E", gant = true },
	gants_driver_imperial_plaid = { arme = "Gants", famille = "Driver Gloves", nom = "Imperial Plaid", palier = "L", gant = true },
	gants_driver_king_snake = { arme = "Gants", famille = "Driver Gloves", nom = "King Snake", palier = "L", gant = true },
	gants_driver_queen_jaguar = { arme = "Gants", famille = "Driver Gloves", nom = "Queen Jaguar", palier = "R", gant = true },
	gants_driver_rezan_the_red = { arme = "Gants", famille = "Driver Gloves", nom = "Rezan the Red", palier = "R", gant = true },
	gants_driver_snow_leopard = { arme = "Gants", famille = "Driver Gloves", nom = "Snow Leopard", palier = "R", gant = true },
	gants_handwrap_badlands = { arme = "Gants", famille = "Hand Wraps", nom = "Badlands", palier = "R", gant = true },
	gants_handwrap_caution = { arme = "Gants", famille = "Hand Wraps", nom = "CAUTION!", palier = "R", gant = true },
	gants_handwrap_cobalt_skulls = { arme = "Gants", famille = "Hand Wraps", nom = "Cobalt Skulls", palier = "E", gant = true },
	gants_handwrap_leather = { arme = "Gants", famille = "Hand Wraps", nom = "Leather", palier = "R", gant = true },
	gants_handwrap_overprint = { arme = "Gants", famille = "Hand Wraps", nom = "Overprint", palier = "R", gant = true },
	gants_handwrap_slaughter = { arme = "Gants", famille = "Hand Wraps", nom = "Slaughter", palier = "E", gant = true },
	gants_handwrap_spruce_ddpat = { arme = "Gants", famille = "Hand Wraps", nom = "Spruce DDPAT", palier = "R", gant = true },
	gants_moto_cool_mint = { arme = "Gants", famille = "Moto Gloves", nom = "Cool Mint", palier = "E", gant = true },
	gants_moto_eclipse = { arme = "Gants", famille = "Moto Gloves", nom = "Eclipse", palier = "R", gant = true },
	gants_moto_finish_line = { arme = "Gants", famille = "Moto Gloves", nom = "Finish Line", palier = "R", gant = true },
	gants_moto_polygon = { arme = "Gants", famille = "Moto Gloves", nom = "Polygon", palier = "E", gant = true },
	gants_moto_pow = { arme = "Gants", famille = "Moto Gloves", nom = "POW!", palier = "L", gant = true },
	gants_moto_sand = { arme = "Gants", famille = "Moto Gloves", nom = "Sand", palier = "L", gant = true },
	gants_moto_smoke_out = { arme = "Gants", famille = "Moto Gloves", nom = "Smoke Out", palier = "R", gant = true },
	gants_moto_spearmint = { arme = "Gants", famille = "Moto Gloves", nom = "Spearmint", palier = "L", gant = true },
	gants_specialist_buckshot = { arme = "Gants", famille = "Specialist Gloves", nom = "Buckshot", palier = "R", gant = true },
	gants_specialist_crimson_kimono = { arme = "Gants", famille = "Specialist Gloves", nom = "Crimson Kimono", palier = "L", gant = true },
	gants_specialist_crimson_web = { arme = "Gants", famille = "Specialist Gloves", nom = "Crimson Web", palier = "E", gant = true },
	gants_specialist_emerald_web = { arme = "Gants", famille = "Specialist Gloves", nom = "Emerald Web", palier = "E", gant = true },
	gants_specialist_field_agent = { arme = "Gants", famille = "Specialist Gloves", nom = "Field Agent", palier = "E", gant = true },
	gants_specialist_forest_ddpat = { arme = "Gants", famille = "Specialist Gloves", nom = "Forest DDPAT", palier = "R", gant = true },
	gants_specialist_foundation = { arme = "Gants", famille = "Specialist Gloves", nom = "Foundation", palier = "R", gant = true },
	gants_specialist_marble_fade = { arme = "Gants", famille = "Specialist Gloves", nom = "Marble Fade", palier = "L", gant = true },
	gants_specialist_mogul = { arme = "Gants", famille = "Specialist Gloves", nom = "Mogul", palier = "R", gant = true },
	gants_sport_amphibious = { arme = "Gants", famille = "Sport Gloves", nom = "Amphibious", palier = "M", gant = true },
	gants_sport_arid = { arme = "Gants", famille = "Sport Gloves", nom = "Arid", palier = "R", gant = true },
	gants_sport_big_game = { arme = "Gants", famille = "Sport Gloves", nom = "Big Game", palier = "R", gant = true },
	gants_sport_hedge_maze = { arme = "Gants", famille = "Sport Gloves", nom = "Hedge Maze", palier = "M", gant = true },
	gants_sport_nocts = { arme = "Gants", famille = "Sport Gloves", nom = "Nocts", palier = "R", gant = true },
	gants_sport_omega = { arme = "Gants", famille = "Sport Gloves", nom = "Omega", palier = "E", gant = true },
	gants_sport_pandoras_box = { arme = "Gants", famille = "Sport Gloves", nom = "Pandora's Box", palier = "M", gant = true },
	gants_sport_slingshot = { arme = "Gants", famille = "Sport Gloves", nom = "Slingshot", palier = "E", gant = true },
	gants_sport_superconductor = { arme = "Gants", famille = "Sport Gloves", nom = "Superconductor", palier = "L", gant = true },
	gants_sport_vice = { arme = "Gants", famille = "Sport Gloves", nom = "Vice", palier = "M", gant = true },


	cosm_ange_demon = { arme = "Cosmétiques", nom = "L'ange et le démon", palier = "L", cosm = "ange_demon" },
	cosm_bebe = { arme = "Cosmétiques", nom = "Bébé en porte-bébé", palier = "M", cosm = "bebe" },
	cosm_bouton_rouge = { arme = "Cosmétiques", nom = "Gros bouton rouge", palier = "E", cosm = "bouton_rouge" },
	cosm_collier_or = { arme = "Cosmétiques", nom = "Collier en or", palier = "E", cosm = "collier_or" },
	cosm_deuxieme_tete = { arme = "Cosmétiques", nom = "La deuxième tête", palier = "M", cosm = "deuxieme_tete" },
	cosm_gants_boxe = { arme = "Cosmétiques", nom = "Gants de boxe", palier = "R", cosm = "gants_boxe" },
	cosm_gardes = { arme = "Cosmétiques", nom = "Gardes du corps de poche", palier = "L", cosm = "gardes" },
	cosm_helico = { arme = "Cosmétiques", nom = "Hélico de poche", palier = "L", cosm = "helico" },
	cosm_hotdog = { arme = "Cosmétiques", nom = "Hot-dog sur l'épaule", palier = "R", cosm = "hotdog" },
	cosm_microondes = { arme = "Cosmétiques", nom = "Micro-ondes sur la tête", palier = "M", cosm = "microondes" },
	cosm_poule = { arme = "Cosmétiques", nom = "Poule sur la tête", palier = "E", cosm = "poule" },
	cosm_pq = { arme = "Cosmétiques", nom = "PQ coincé", palier = "R", cosm = "pq" },
	cosm_violon = { arme = "Cosmétiques", nom = "Le plus petit violon du monde", palier = "E", cosm = "violon" },
}



C.Series = { awp_dragon = 10, awp_gungnir = 15, m4a4_howling = 20, ak47_gold_arabesque = 20, ak47_island_floral = 25, deagle_aggressor = 30, m4a1_printstream = 30, awp_wildfire = 10,

	gants_sport_pandoras_box = 15, gants_sport_hedge_maze = 20, gants_sport_vice = 20, gants_sport_amphibious = 25,


	cosm_bebe = 10, cosm_deuxieme_tete = 10, cosm_microondes = 10,

	ak47_bloodsport = 15, m4a1_hyper_beast = 15, awp_neonoir = 10, deagle_printstream = 15,

	awp_noel = 10, ak47_noel = 10, ak47_fireserpent = 15, awp_zone9 = 15 }

C.RareteFigee = { ak47_anarchy = 1.46, ak47_aztec = 0.5, ak47_empress = 0.81, ak47_mastery = 0.5, ak47_phantom_disruptor = 0.57, ak47_professional = 0.5, ak47_strone = 0.5, awp_enamel = 0.81, awp_exoskeleton = 0.5, awp_hydra = 1.43, awp_limbo_snake = 0.5, awp_mastery = 0.5, awp_strone = 0.5, cosm_ange_demon = 0.95, cosm_bouton_rouge = 1, cosm_collier_or = 1, cosm_gants_boxe = 0.86, cosm_gardes = 0.95, cosm_helico = 0.95, cosm_hotdog = 0.86, cosm_poule = 1, cosm_pq = 0.86, cosm_violon = 1, deagle_aureus = 0.5, deagle_corinthian = 0.5, deagle_corroden = 1.06, deagle_exo = 0.5, deagle_mecha = 0.9, gants_driver_black_tie = 0.5, gants_driver_convoy = 0.5, gants_driver_crimson_weave = 1.02, gants_driver_imperial_plaid = 1.27, gants_driver_king_snake = 1.27, gants_driver_queen_jaguar = 1.53, gants_driver_rezan_the_red = 1, gants_driver_snow_leopard = 1.53, gants_handwrap_badlands = 0.5, gants_handwrap_caution = 1, gants_handwrap_cobalt_skulls = 1.25, gants_handwrap_leather = 0.5, gants_handwrap_overprint = 1.53, gants_handwrap_slaughter = 1.02, gants_handwrap_spruce_ddpat = 0.5, gants_moto_cool_mint = 1.02, gants_moto_eclipse = 0.5, gants_moto_finish_line = 1, gants_moto_polygon = 1.25, gants_moto_pow = 1.3, gants_moto_sand = 1.3, gants_moto_smoke_out = 0.5, gants_moto_spearmint = 1.3, gants_specialist_buckshot = 0.5, gants_specialist_crimson_kimono = 1.27, gants_specialist_crimson_web = 1.02, gants_specialist_emerald_web = 1.25, gants_specialist_field_agent = 1.25, gants_specialist_forest_ddpat = 0.5, gants_specialist_foundation = 1, gants_specialist_marble_fade = 1.27, gants_specialist_mogul = 1.53, gants_sport_arid = 0.5, gants_sport_big_game = 1, gants_sport_nocts = 1.53, gants_sport_omega = 1.25, gants_sport_slingshot = 1.02, gants_sport_superconductor = 1.3, glock_dark_fall = 0.5, glock_elite_camo = 2.5, glock_liquescent = 0.5, glock_moon_rabbit = 0.5, glock_noir = 0.9, glock_wrathys = 0.5, m4a1_basilisk = 0.5, m4a1_ct_elegant_update = 0.5, m4a1_metritera = 0.5, m4a1_milspec = 0.5, m4a1_nightmare = 0.8, m4a1_snakebite_gold = 1.24, m4a1_soultaker = 1.45, m4a4_chopper_ghost = 0.5, m4a4_emperor = 0.78, m4a4_hellfire = 0.5, m4a4_neo_noir = 0.9, mac10_checker = 2.5, mac10_fish_bait = 0.5, mac10_monkeyflage = 0.5, mac10_nacre = 0.91, mac10_neonrider = 0.91, mac10_redhot = 0.5, mp9_deadly_poison = 1.43, mp9_food_chain = 0.5, mp9_goo = 0.5, mp9_island_floral = 0.5, mp9_starlight = 1, mp9_superlight = 0.5, nova_antique = 0.78, nova_ranger = 0.5, nova_sci_fi = 0.5, nova_walnut = 0.5, sawedoff_black_sand = 0.5, sawedoff_devourer = 0.5, sawedoff_fubar = 1.43, sawedoff_kisslove = 1, usp_cut = 0.5, usp_cyrex = 0.5, usp_kill_confirmed = 0.9, usp_progressiv = 0.5, usp_tactical_camo = 0.5, usp_voltage = 0.5, xm1014_caritas = 1, xm1014_oxide_blaze = 1.43, xm1014_spectrum = 0.5, xm1014_watchdog = 0.5 }




C.ParId = {}
C.PREFIXE = "moka_csgo_skin_"



C.AccessoirePropre = { awp_noel = "kvn_skin_noel_awp", ak47_noel = "kvn_skin_noel_ak" }
C.IdPropre = {}
for id, att in pairs(C.AccessoirePropre) do C.IdPropre[att] = id end
function C.Accessoire(id) return C.AccessoirePropre[id] or (C.PREFIXE .. id) end
function C.IdDe(att)
	if isstring(att) and C.IdPropre[att] then return C.IdPropre[att] end
	if isstring(att) and string.sub(att, 1, #C.PREFIXE) == C.PREFIXE then return string.sub(att, #C.PREFIXE + 1) end
	return nil
end





C.ErreursCatalogue = {}
local function erreurCatalogue(texte)
	C.ErreursCatalogue[#C.ErreursCatalogue + 1] = texte
	ErrorNoHalt("[KAVEN] catalogue des skins : " .. texte .. "\n")
end
for i, c in ipairs(C.Liste) do
	c.rang = i
	C.ParId[c.id] = c
	for _, o in ipairs(c.objets) do
		local s = C.Skins[o.id]
		if not s then
			erreurCatalogue("la caisse " .. c.id .. " cite " .. o.id .. ", absent du catalogue (C.Skins)")
		else
			if not s.palier then
				erreurCatalogue(o.id .. " n'a pas de palier au catalogue : il prend celui de la caisse " .. c.id .. " (" .. o.p .. ")")
				s.palier = o.p
			elseif o.p ~= s.palier then
				erreurCatalogue("la caisse " .. c.id .. " declare " .. o.id .. " en " .. o.p .. ", le catalogue le dit " .. s.palier .. " : le catalogue gagne")
				o.p = s.palier
			end
			if not s.caisse or (s.invite and not o.invite) then s.caisse, s.invite = c.id, o.invite end
		end
	end
end
for id, s in pairs(C.Skins) do
	if not C.Palier[s.palier or ""] then erreurCatalogue(id .. " : palier inconnu (" .. tostring(s.palier) .. ")") end
end












for id, r in pairs(C.RareteFigee) do if C.Skins[id] then C.Skins[id].rarete = r end end










for _, c in ipairs(C.Liste) do
	local n = {}
	for _, o in ipairs(c.objets) do n[o.p] = (n[o.p] or 0) + 1 end
	for _, o in ipairs(c.objets) do
		o.chanceOrigine = o.chanceOrigine or o.chance
		local total = c.chances and c.chances[o.p] or 0
		if total > 0 and (n[o.p] or 0) > 0 then o.chance = total / n[o.p] end
	end
end












C.CoteCosmetique = { R = 400000, E = 1000000 }

function C.EstimeSkin(skin, palier, stattrak)
	local s, p = C.Skins[skin], C.Palier[palier]
	if not s or not p then return 0 end
	if s.cosm and C.CoteCosmetique[palier] then return C.CoteCosmetique[palier] end
	local st = stattrak and C.BonusStatTrak or 1
	local regle = C.Marche.Regles[palier]
	if C.PalierSerie[palier] then

		local serie = C.Series[skin] or 30
		local base = palier == "S" and C.EstimeSecret or C.EstimeMythique
		return math.min(math.floor(base * math.sqrt(10 / serie) * st / 100000) * 100000, regle.plafond)
	end
	return math.min(math.max(math.floor(p.valeur * (s.rarete or 1) * st / 1000) * 1000, 1000), regle.plafond)
end




function C.PlafondMarche(skin, palier)
	local r = C.Marche.Regles[palier] or C.Marche.Regles.C
	local s = C.Skins[skin or ""]
	if s and s.cosm and C.CoteCosmetique[palier] then return math.floor(C.CoteCosmetique[palier] * r.max / 1000) * 1000 end
	return r.plafond
end


function C.EstimeObjet(o)
	return C.EstimeSkin(o.skin, o.p, o.st)
end





local packsParCaisse = {}
function C.PacksDe(caisseId)
	local c = C.ParId[caisseId]
	if not c then return {} end
	if not packsParCaisse[c.id] then
		local l = {}
		local grille = KAVEN.VIP and KAVEN.VIP.Kristaux
		if grille and istable(grille.ClesRemises) and grille.Cles and grille.Cles[c.id] then
			for _, p in ipairs(grille.ClesRemises) do l[#l + 1] = { n = p.n, r = p.r } end
		else
			l[1] = { n = math.max(1, math.ceil(C.PaiementMin / c.prix)), r = 0 }
			for _, p in ipairs(C.Remises) do l[#l + 1] = { n = p.n, r = p.r } end
		end
		packsParCaisse[c.id] = l
	end
	return packsParCaisse[c.id]
end


function C.PrixKristaux(caisseId, n)
	local K = KAVEN.Credits
	return K and K.PrixCles and K.PrixCles(caisseId, n) or nil
end





function C.PrixPack(caisseId, n)
	local c = C.ParId[caisseId]
	if not c then return 0 end
	local r = 0
	for _, p in ipairs(C.PacksDe(caisseId)) do if p.n == n then r = p.r end end
	if r == 0 then return n * c.prix end
	local brut = math.floor(c.prix * n * (1 - r) + 1e-6)
	return math.floor((brut - 9) / 10) * 10 + 9
end







C.Decalage = C.Decalage or 0
C.EcartServeur = C.EcartServeur or 0
function C.Maintenant()
	if SERVER then return os.time() + (C.Decalage or 0) end
	return os.time() + (C.EcartServeur or 0)
end


function C.MomentDe(caisse, t)
	local c = istable(caisse) and caisse or C.ParId[caisse or ""]
	local ev = c and c.evenement
	if not ev then return nil end
	t = t or C.Maintenant()
	if t < ev.debut then return ev.sansAvant and "pendant" or "avant" end
	if t > ev.fin then return "apres" end
	return "pendant"
end




local function jourCivil(y, m, d)
	y = m <= 2 and y - 1 or y
	local ere = math.floor(y / 400)
	local an = y - ere * 400
	local jour = math.floor((153 * ((m + 9) % 12) + 2) / 5) + d - 1
	return ere * 146097 + an * 365 + math.floor(an / 4) - math.floor(an / 100) + jour - 719468
end
local function dernierDimanche(an, mois)
	local j = jourCivil(an, mois, 31)
	return (j - (j + 4) % 7) * 86400 + 3600
end

function C.HeureParis(t)
	local an = tonumber(os.date("!%Y", t))
	local ete = t >= dernierDimanche(an, 3) and t < dernierDimanche(an, 10)
	return os.date("!*t", t + (ete and 7200 or 3600))
end
local JOURS = { "dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi" }

function C.QuandTexte(t)
	local d = C.HeureParis(t)
	return JOURS[d.wday] .. " " .. d.hour .. "h" .. (d.min > 0 and string.format("%02d", d.min) or "")
end

function C.QuandRelatif(t)
	local d, auj = C.HeureParis(t), C.HeureParis(C.Maintenant())
	local heure = d.hour .. "h" .. (d.min > 0 and string.format("%02d", d.min) or "")
	local ecart = jourCivil(d.year, d.month, d.day) - jourCivil(auj.year, auj.month, auj.day)
	if ecart == 0 then return "aujourd'hui à " .. heure end
	if ecart == 1 then return "demain à " .. heure end
	return JOURS[d.wday] .. " à " .. heure
end



function C.Jusque(caisse)
	local ev = caisse and caisse.evenement
	if not ev then return "" end
	return ev.jusque or ("jusqu'à " .. C.QuandTexte(ev.fin))
end

function C.SecretsDe(caisse)
	local l = {}
	for _, o in ipairs(caisse and caisse.objets or {}) do if o.p == "S" then l[#l + 1] = o.id end end
	return l
end
function C.RestantsSecrets(caisse, lire)
	local r, tot = 0, 0
	for _, id in ipairs(C.SecretsDe(caisse)) do
		local serie = C.Series[id] or 0
		tot = tot + serie
		r = r + math.max(0, math.min(serie, tonumber(lire and lire(id)) or serie))
	end
	return r, tot
end




function C.VenteOuverte(caisse)
	local c = istable(caisse) and caisse or C.ParId[caisse or ""]
	if not c then return false, "Cette caisse n'existe pas." end
	local m = C.MomentDe(c)


	if m == "avant" or (c.evenement and C.Maintenant() < c.evenement.debut) then return false, "La caisse " .. c.nom .. " ouvre " .. C.QuandTexte(c.evenement.debut) .. ". Encore un peu de patience !" end
	if m == "apres" then return false, "La caisse " .. c.nom .. " n'est plus en vente. Tes clés, elles, s'ouvrent toujours." end

	if c.retiree then return false, "La caisse " .. c.nom .. " n'est plus en vente. Tes clés, elles, s'ouvrent toujours." end


	if C.SansMythique(c) then return false, "La caisse " .. c.nom .. " n'est plus en vente : ses Mythiques sont tous sortis. Tes clés, elles, s'ouvrent toujours." end
	return true
end



function C.SansMythique(caisse)
	local c = istable(caisse) and caisse or C.ParId[caisse or ""]
	if not (c and C.Restants) then return false end
	local serie = false
	for _, o in ipairs(c.objets or {}) do
		if C.PalierSerie[o.p] then
			serie = true
			local r = C.Restants(o.id)
			if r == nil or r > 0 then return false end
		end
	end
	return serie
end


function C.AVendre(caisse)
	local c = istable(caisse) and caisse or C.ParId[caisse or ""]
	return c ~= nil and not c.retiree and C.MomentDe(c) ~= "apres"
end



C.MotifsOfferts = { ["cle du jour"] = true, eclats = true, ["salon afk"] = true }






















C.Bonus = { S = 15, M = 12, L = 8, E = 6, R = 4, C = 2 }



function C.BonusSkin(id)
	local s = C.Skins[id or ""]
	if s and (s.gant or s.cosm) then return 0 end
	return s and C.Bonus[s.palier] or 0
end


function C.BonusArme(ply, arme)
	local att = C.SkinPose(arme)
	local id = C.IdDe(att)
	if not (id and C.Skins[id]) then return 0, nil end
	local NV = KAVEN.Niveaux
	if not (C.APossede(ply, att) or (NV and NV.SkinPossede and NV.SkinPossede(ply, att))) then return 0, id end
	return C.BonusSkin(id), id
end















C.ReculGant = { S = 15, M = 12, L = 8, E = 6, R = 4, C = 2 }


function C.ReculGantDe(id)
	local s = C.Skins[id or ""]
	if not (s and s.gant) then return 0 end
	return C.ReculGant[s.palier] or 0
end


function C.ReculJoueur(ply)
	local G = KAVEN.Gants
	local id = G and G.Porte and G.Porte(ply)
	if not id then return 0, nil end
	return C.ReculGantDe(id), id
end


function C.CataloguePage()
	local caisses = {}
	for _, c in ipairs(C.Liste) do
		local objets = {}
		for _, o in ipairs(c.objets) do objets[#objets + 1] = { id = o.id, p = o.p, invite = o.invite or nil } end
		local packs = {}


		for _, p in ipairs(C.PacksDe(c.id)) do packs[#packs + 1] = { n = p.n, r = p.r, prix = C.PrixPack(c.id, p.n), k = C.PrixKristaux(c.id, p.n) } end


		local ev = c.evenement and { edition = c.evenement.edition, debut = c.evenement.debut, fin = c.evenement.fin, sansAvant = c.evenement.sansAvant } or nil
		caisses[#caisses + 1] = { id = c.id, nom = c.nom, prix = c.prix, k = C.PrixKristaux(c.id, 1), dollars = c.dollars, desc = c.desc, amb = c.amb, accent = c.accent, objets = objets, packs = packs, eclats = C.EclatsDe(c.id), evenement = ev, vedette = c.vedette, retiree = c.retiree or nil, nouvelle = c.nouvelle }
	end
	local skins = {}





	local L = KvnCosm and KvnCosm.Liste or {}
	for id, s in pairs(C.Skins) do skins[id] = { arme = s.arme, nom = s.nom, cote = s.palier and C.EstimeSkin(id, s.palier, false) or 0, famille = s.famille, gant = s.gant or nil, cosm = s.cosm, desc = s.cosm and L[s.cosm] and L[s.cosm].annonce or nil } end

	local paliers = {}

	for _, p in ipairs(C.Paliers) do paliers[#paliers + 1] = { id = p.id, nom = p.nom, couleur = p.hex, bonus = C.Bonus[p.id] or 0, recul = C.ReculGant[p.id] or 0 } end
	return { caisses = caisses, skins = skins, series = C.Series, eclats = { cle = C.EclatsCle, cadeau = C.EclatsCadeau }, premierMax = C.PremierAchatMax,
		promo = KAVEN.Credits and KAVEN.Credits.Promo or nil,
		marche = { taxe = C.Marche.Taxe, regles = C.Marche.Regles, plafond = 25000000, annonces = C.Marche.MaxAnnonces,
			rapide = C.VenteRapide, coteCosm = C.CoteCosmetique }, bonus = C.Bonus, recul = C.ReculGant, paliers = paliers }
end




function C.Argent(n)
	n = math.floor(tonumber(n) or 0)
	local s = tostring(math.abs(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	return (n < 0 and "-" or "") .. s .. " $"
end


function C.Euros(centimes)
	return string.format("%d,%02d €", math.floor(centimes / 100), centimes % 100)
end



function C.NomComplet(id)
	local s = C.Skins[id]
	if s and s.gant then return s.famille .. " | " .. s.nom end

	if s and s.cosm then return s.nom end
	return s and (s.arme .. " | " .. s.nom) or tostring(id)
end

function C.EstGant(id)
	local s = C.Skins[id or ""]
	return s ~= nil and s.gant == true
end

function C.EstCosm(id)
	local s = C.Skins[id or ""]
	return s and s.cosm or nil
end

function C.Portable(id)
	local s = C.Skins[id or ""]
	return s ~= nil and (s.gant == true or s.cosm ~= nil)
end



local N = KAVEN.Net


N.Declarer("kvn.caisses.ouvrir", {
	cadence = 3,
	champs = {
		{ nom = "caisse", type = "chaine", max = 24 },
		{ nom = "nombre", type = "entier", min = 1, max = 10 },
	},
})

N.Declarer("kvn.caisses.acheter", {
	cadence = 2,
	champs = {
		{ nom = "caisse", type = "chaine", max = 24 },
		{ nom = "nombre", type = "entier", min = 1, max = 25 },
	},
})

N.Declarer("kvn.caisses.jour", { cadence = 1, champs = {} })

N.Declarer("kvn.caisses.equiper", {
	cadence = 4,
	champs = {
		{ nom = "objet", type = "entier", min = 1, max = 2147483647 },
		{ nom = "retirer", type = "booleen" },
	},
})

N.Declarer("kvn.caisses.equiperNiveau", {
	cadence = 4,
	champs = {
		{ nom = "rang", type = "entier", min = 1, max = 64 },
		{ nom = "retirer", type = "booleen" },
	},
})

N.Declarer("kvn.caisses.demander", { cadence = 2, champs = {} })



N.Declarer("kvn.caisses.vu", { cadence = 3, champs = { { nom = "quoi", type = "chaine", max = 32 } } })






C.Contrat = { nombre = 10, suivant = { C = "R", R = "E", E = "L" } }
N.Declarer("kvn.caisses.contrat", {
	cadence = 1,
	champs = { { nom = "liste", type = "chaine", max = 200 } },
})





C.Marche = C.Marche or {}
local M = C.Marche
M.Taxe = 0.10













M.Regles = {
	S = { min = 0.75, max = 1.1, plafond = 25000000 },
	M = { min = 0.75, max = 1.1, plafond = 20000000 },
	L = { min = 0.75, max = 2,  plafond = 7500000 },
	E = { min = 0.5, max = 3,   plafond = 1750000 },
	R = { min = 0.6, max = 3,   plafond = 350000 },
	C = { min = 0.6, max = 3,   plafond = 75000 },
}
M.Verrou = 7 * 86400




C.VenteRapide = 0.25

function C.PrixRapide(o)
	return math.floor(C.EstimeObjet(o) * C.VenteRapide)
end
M.Duree = 7 * 86400
M.MaxAnnonces = 20
M.ParPage = 48

N.Declarer("kvn.caisses.marche.voir", {
	cadence = 3,
	champs = {
		{ nom = "page", type = "entier", min = 0, max = 200 },
		{ nom = "tri", type = "entier", min = 1, max = 3 },
		{ nom = "palier", type = "chaine", max = 2 },
		{ nom = "texte", type = "chaine", max = 32 },
		{ nom = "miennes", type = "booleen" },
	},
})
N.Declarer("kvn.caisses.marche.mettre", {
	cadence = 2,
	champs = {
		{ nom = "objet", type = "entier", min = 1, max = 2147483647 },
		{ nom = "demande", type = "entier", min = 1000, max = 25000000 },
	},
})
N.Declarer("kvn.caisses.marche.retirer", {
	cadence = 3,
	champs = { { nom = "annonce", type = "entier", min = 1, max = 2147483647 } },
})
N.Declarer("kvn.caisses.marche.acheter", {
	cadence = 2,
	champs = {
		{ nom = "annonce", type = "entier", min = 1, max = 2147483647 },
		{ nom = "attendu", type = "entier", min = 1, max = 25000000 },
	},
})


N.Declarer("kvn.caisses.venteRapide", {
	cadence = 4,
	champs = {
		{ nom = "objet", type = "entier", min = 1, max = 2147483647 },
		{ nom = "attendu", type = "entier", min = 1, max = 25000000 },
	},
})




N.Declarer("kvn.caisses.page", {})









function C.APossede(ply, att)
	local id = C.IdDe(att) or att
	if SERVER then return C.Possede and C.Possede(ply, id) or false end
	if ply ~= LocalPlayer() then return false end
	return C.Moi ~= nil and C.Moi.refs ~= nil and C.Moi.refs[id] ~= nil
end


function C.ExemplaireDe(ply, att)
	local id = C.IdDe(att) or att
	if SERVER then return C.Exemplaire and C.Exemplaire(ply, id) or nil end
	if ply ~= LocalPlayer() or not (C.Moi and C.Moi.refs) then return nil end
	return C.Moi.refs[id]
end


function C.SkinPose(arme)
	if not (IsValid(arme) and arme.ARC9 and istable(arme.Attachments)) then return nil end
	for _, slot in pairs(arme.Attachments) do
		if istable(slot) and isstring(slot.Installed) then
			local cats = slot.Category
			cats = isstring(cats) and { cats } or (istable(cats) and cats or {})
			for _, c in ipairs(cats) do
				if isstring(c) and string.sub(c, 1, 8) == "go_skins" then return slot.Installed end
			end
		end
	end
	return nil
end


function C.EstCompteur(att)
	local t = ARC9 and ARC9.Attachments and ARC9.Attachments[att]
	return istable(t) and (t.Killcounter == true or string.sub(att, 1, 9) == "arc9_stat") or false
end


function C.StatTrakSur(ply, arme)
	local skin = C.SkinPose(arme)
	if not skin then return nil end
	local o = C.ExemplaireDe(ply, skin)
	return o and o.st and o or nil
end






function C.OuSortir(att)
	local id = C.IdDe(att) or att
	local s = id and C.Skins[id]
	if not s then return nil end
	local c = C.ParId[s.caisse or ""]
	if not c then
		local NV = KAVEN.Niveaux
		local rang = NV and NV.SkinRang and NV.SkinRang[C.Accessoire(id)]
		local p = rang and NV.Paliers[rang]
		if p then return nil, "au niveau " .. p.niveau .. " (F6)", false, "Se débloque", p.niveau end
		return nil
	end
	if C.MomentDe(c) == "apres" then return c, c.evenement.exclusivite or c.nom, true, "Exclusivité" end
	return c, "caisse " .. c.nom, false, "Dans la"
end

