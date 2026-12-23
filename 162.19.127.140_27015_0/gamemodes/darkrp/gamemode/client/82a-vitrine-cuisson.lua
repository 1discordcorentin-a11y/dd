-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/82a-vitrine-cuisson.lua




local VT = KAVEN.Vitrine

VT.Assemblages = {
	arc9_go_ak47 = { skins = {
		moka_csgo_skin_ak47_fireserpent = { pieces = {
			{ m = "models/weapons/csgo/c_rif_ak47.mdl", p = Vector(0, 0, 0), a = Angle(0, 0, 0), sous = { [0] = "csgoskins/custom/ak47_fireserpent", [1] = "csgoskins/custom/ak47_fireserpent" } },
		} },
		moka_csgo_skin_ak47_gold_arabesque = { pieces = {
			{ m = "models/weapons/csgo/c_rif_ak47.mdl", p = Vector(0, 0, 0), a = Angle(0, 0, 0), sous = { [0] = "csgoskins/gunsmith/ak47_gold_arabesque", [1] = "csgoskins/gunsmith/ak47_gold_arabesque" } },
		} },
		moka_csgo_skin_ak47_point_disarray = { pieces = {
			{ m = "models/weapons/csgo/c_rif_ak47.mdl", p = Vector(0, 0, 0), a = Angle(0, 0, 0), sous = { [0] = "csgoskins/custom/ak47_point_disarray", [1] = "csgoskins/custom/ak47_point_disarray" } },
		} },
	} },
	arc9_go_awp = { skins = {
		moka_csgo_skin_awp_dragon = { pieces = {
			{ m = "models/weapons/csgo/c_snip_awp.mdl", p = Vector(0, 0, 0), a = Angle(0, 0, 0), sous = { [0] = "csgoskins/custom/awp_dragon", [2] = "csgoskins/custom/awp_dragon" } },
			{ m = "models/weapons/csgo/atts/scopes/scope_awp.mdl", p = Vector(19.8091, -4.9626, -2.6462), a = Angle(-0.0516, -0.2044, 1.2102) },
		} },
		moka_csgo_skin_awp_medusa = { pieces = {
			{ m = "models/weapons/csgo/c_snip_awp.mdl", p = Vector(0, 0, 0), a = Angle(0, 0, 0), sous = { [0] = "csgoskins/antiqued/awp_medusa", [2] = "csgoskins/antiqued/awp_medusa" } },
			{ m = "models/weapons/csgo/atts/scopes/scope_awp.mdl", p = Vector(19.8091, -4.9626, -2.6462), a = Angle(-0.0516, -0.2044, 1.2102) },
		} },
		moka_csgo_skin_awp_zone9 = { pieces = {
			{ m = "models/weapons/csgo/c_snip_awp.mdl", p = Vector(0, 0, 0), a = Angle(0, 0, 0), sous = { [0] = "csgoskins/custom/awp_zone9", [2] = "csgoskins/custom/awp_zone9" } },
			{ m = "models/weapons/csgo/atts/scopes/scope_awp.mdl", p = Vector(19.8091, -4.9626, -2.6462), a = Angle(-0.0516, -0.2044, 1.2102) },
		} },
	} },
	arc9_go_deagle = { skins = {
		moka_csgo_skin_deagle_printstream = { pieces = {
			{ m = "models/weapons/csgo/c_pist_deagle.mdl", p = Vector(0, 0, 0), a = Angle(0, 0, 0), sous = { [0] = "csgoskins/custom/deagle_printstream", [1] = "csgoskins/custom/deagle_printstream", [2] = "csgoskins/custom/deagle_printstream" } },
		} },
	} },
	arc9_go_glock = { skins = {
		moka_csgo_skin_glock_liquescent = { pieces = {
			{ m = "models/weapons/csgo/c_pist_glock_tp.mdl", p = Vector(0, 0, 0), a = Angle(0, 0, 0), sous = { [0] = "csgoskins/custom/glock_liquescent", [1] = "csgoskins/custom/glock_liquescent" } },
		} },
		moka_csgo_skin_glock_warmaiden = { pieces = {
			{ m = "models/weapons/csgo/c_pist_glock_tp.mdl", p = Vector(0, 0, 0), a = Angle(0, 0, 0), sous = { [0] = "csgoskins/custom/glock_warmaiden", [1] = "csgoskins/custom/glock_warmaiden" } },
		} },
	} },
	arc9_go_m4a1 = { skins = {
		moka_csgo_skin_m4a1_hyper_beast = { pieces = {
			{ m = "models/weapons/csgo/c_rif_m4a1_s.mdl", p = Vector(0, 0, 0), a = Angle(0, 0, 0), bgs = { [6] = 1 }, sous = { [0] = "csgoskins/custom/m4a1_hyper_beast" } },
		} },
	} },
	arc9_go_usp = { skins = {
		moka_csgo_skin_usp_cyrex = { pieces = {
			{ m = "models/weapons/csgo/c_pist_usp.mdl", p = Vector(0, 0, 0), a = Angle(0, 0, 0), sous = { [0] = "csgoskins/custom/usp_cyrex", [1] = "csgoskins/custom/usp_cyrex" } },
		} },
		moka_csgo_skin_usp_kill_confirmed = { pieces = {
			{ m = "models/weapons/csgo/c_pist_usp.mdl", p = Vector(0, 0, 0), a = Angle(0, 0, 0), sous = { [0] = "csgoskins/custom/usp_kill_confirmed", [1] = "csgoskins/custom/usp_kill_confirmed" } },
		} },
	} },
}

VT.Cadres = {
	csgo_bayonet_fade = { c = Vector(0, 0.2148, 5.3711), t = Vector(10.3125, 1.2891, 12.4609) },
	csgo_butterfly_bright_water = { c = Vector(0.2148, 0.2148, 5.3711), t = Vector(8.1641, 0.4297, 9.8828) },
	csgo_default_t_golden = { c = Vector(0.2148, 0.2148, 4.7266), t = Vector(9.0234, 1.2891, 11.1719) },
	csgo_flip_lore = { c = Vector(0.4297, 0.2148, 4.7266), t = Vector(10.3125, 1.2891, 9.4531) },
	csgo_karambit_fade = { c = Vector(7.3047, 0, 0.4297), t = Vector(12.8906, 0.8594, 7.7344) },
	moka_csgo_skin_ak47_fireserpent = { c = Vector(18.9062, -5.3711, -6.6602), t = Vector(37.8125, 3.0078, 10.7422) },
	moka_csgo_skin_ak47_gold_arabesque = { c = Vector(18.9062, -5.3711, -6.6602), t = Vector(37.8125, 3.0078, 10.7422) },
	moka_csgo_skin_ak47_point_disarray = { c = Vector(18.9062, -5.3711, -6.6602), t = Vector(37.8125, 3.0078, 10.7422) },
	moka_csgo_skin_awp_dragon = { c = Vector(27.7148, -5.1562, -4.7266), t = Vector(53.7109, 4.2969, 10.3125) },
	moka_csgo_skin_awp_medusa = { c = Vector(27.7148, -5.1562, -4.7266), t = Vector(53.7109, 4.2969, 10.3125) },
	moka_csgo_skin_awp_zone9 = { c = Vector(27.7148, -5.1562, -4.7266), t = Vector(53.7109, 4.2969, 10.3125) },
	moka_csgo_skin_deagle_printstream = { c = Vector(18.2617, -3.6523, -3.8672), t = Vector(11.6016, 1.2891, 6.0156) },
	moka_csgo_skin_glock_liquescent = { c = Vector(17.6172, -2.3633, -4.5117), t = Vector(8.5937, 1.2891, 5.5859) },
	moka_csgo_skin_glock_warmaiden = { c = Vector(17.6172, -2.3633, -4.5117), t = Vector(8.5937, 1.2891, 5.5859) },
	moka_csgo_skin_m4a1_hyper_beast = { c = Vector(23.6328, -5.1562, -6.2305), t = Vector(47.2656, 3.4375, 11.6016) },
	moka_csgo_skin_usp_cyrex = { c = Vector(22.3437, -2.5781, -4.9414), t = Vector(18.0469, 1.7187, 6.4453) },
	moka_csgo_skin_usp_kill_confirmed = { c = Vector(22.3437, -2.5781, -4.9414), t = Vector(18.0469, 1.7187, 6.4453) },
	weapon_vape_american = { c = Vector(-4.7266, 0.2148, 2.1484), t = Vector(9.4531, 1.2891, 5.1562) },
	weapon_vape_butterfly = { c = Vector(-4.7266, 0.2148, 2.1484), t = Vector(9.4531, 1.2891, 5.1562) },
	weapon_vape_hallucinogenic = { c = Vector(-4.7266, 0.2148, 2.1484), t = Vector(9.4531, 1.2891, 5.1562) },
	weapon_vape_juicy = { c = Vector(-4.7266, 0.2148, 2.1484), t = Vector(9.4531, 1.2891, 5.1562) },
}

