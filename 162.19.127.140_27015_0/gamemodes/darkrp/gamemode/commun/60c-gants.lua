-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/60c-gants.lua
















KAVEN = KAVEN or {}
KAVEN.Gants = KAVEN.Gants or {}
local G = KAVEN.Gants

G.Var = {
	gants_driver_black_tie = { modele = "models/kaven/gants/driver.mdl", peau = 1 },
	gants_driver_convoy = { modele = "models/kaven/gants/driver.mdl", peau = 6 },
	gants_driver_crimson_weave = { modele = "models/kaven/gants/driver.mdl", peau = 0 },
	gants_driver_imperial_plaid = { modele = "models/kaven/gants/driver.mdl", peau = 4 },
	gants_driver_king_snake = { modele = "models/kaven/gants/driver.mdl", peau = 2 },
	gants_driver_queen_jaguar = { modele = "models/kaven/gants/driver.mdl", peau = 3 },
	gants_driver_rezan_the_red = { modele = "models/kaven/gants/driver.mdl", peau = 5 },
	gants_driver_snow_leopard = { modele = "models/kaven/gants/driver.mdl", peau = 7 },
	gants_handwrap_badlands = { modele = "models/kaven/gants/handwrap.mdl", peau = 3, mitaine = true },
	gants_handwrap_caution = { modele = "models/kaven/gants/handwrap.mdl", peau = 4, mitaine = true },
	gants_handwrap_cobalt_skulls = { modele = "models/kaven/gants/handwrap.mdl", peau = 6, mitaine = true },
	gants_handwrap_leather = { modele = "models/kaven/gants/handwrap.mdl", peau = 0, mitaine = true },
	gants_handwrap_overprint = { modele = "models/kaven/gants/handwrap.mdl", peau = 1, mitaine = true },
	gants_handwrap_slaughter = { modele = "models/kaven/gants/handwrap.mdl", peau = 2, mitaine = true },
	gants_handwrap_spruce_ddpat = { modele = "models/kaven/gants/handwrap.mdl", peau = 5, mitaine = true },
	gants_moto_cool_mint = { modele = "models/kaven/gants/moto.mdl", peau = 4 },
	gants_moto_eclipse = { modele = "models/kaven/gants/moto.mdl", peau = 0 },
	gants_moto_finish_line = { modele = "models/kaven/gants/moto.mdl", peau = 3 },
	gants_moto_polygon = { modele = "models/kaven/gants/moto.mdl", peau = 6 },
	gants_moto_pow = { modele = "models/kaven/gants/moto.mdl", peau = 5 },
	gants_moto_sand = { modele = "models/kaven/gants/moto.mdl", peau = 7 },
	gants_moto_smoke_out = { modele = "models/kaven/gants/moto.mdl", peau = 2 },
	gants_moto_spearmint = { modele = "models/kaven/gants/moto.mdl", peau = 1 },
	gants_specialist_buckshot = { modele = "models/kaven/gants/specialist.mdl", peau = 0 },
	gants_specialist_crimson_kimono = { modele = "models/kaven/gants/specialist.mdl", peau = 8 },
	gants_specialist_crimson_web = { modele = "models/kaven/gants/specialist.mdl", peau = 4 },
	gants_specialist_emerald_web = { modele = "models/kaven/gants/specialist.mdl", peau = 5 },
	gants_specialist_field_agent = { modele = "models/kaven/gants/specialist.mdl", peau = 6 },
	gants_specialist_forest_ddpat = { modele = "models/kaven/gants/specialist.mdl", peau = 1 },
	gants_specialist_foundation = { modele = "models/kaven/gants/specialist.mdl", peau = 3 },
	gants_specialist_marble_fade = { modele = "models/kaven/gants/specialist.mdl", peau = 7 },
	gants_specialist_mogul = { modele = "models/kaven/gants/specialist.mdl", peau = 2 },
	gants_sport_amphibious = { modele = "models/kaven/gants/sport.mdl", peau = 0 },
	gants_sport_arid = { modele = "models/kaven/gants/sport.mdl", peau = 7 },
	gants_sport_big_game = { modele = "models/kaven/gants/sport.mdl", peau = 5 },
	gants_sport_hedge_maze = { modele = "models/kaven/gants/sport.mdl", peau = 2 },
	gants_sport_nocts = { modele = "models/kaven/gants/sport.mdl", peau = 8 },
	gants_sport_omega = { modele = "models/kaven/gants/sport.mdl", peau = 4 },
	gants_sport_pandoras_box = { modele = "models/kaven/gants/sport.mdl", peau = 6 },
	gants_sport_slingshot = { modele = "models/kaven/gants/sport.mdl", peau = 9 },
	gants_sport_superconductor = { modele = "models/kaven/gants/sport.mdl", peau = 1 },
	gants_sport_vice = { modele = "models/kaven/gants/sport.mdl", peau = 3 },
}






function G.Porte(ply)
	if not IsValid(ply) then return nil end
	local v = ply:GetNW2String("kvn_gant", "")
	local s = ply:SteamID64() or ""


	if ply.KvnGantBrut == v and ply.KvnGantSid == s then return ply.KvnGantId end
	local id, sid = string.match(v, "^([^|]*)|(%d+)$")
	if not id then
		id = v
	elseif s ~= "" and s ~= "0" and s ~= sid then
		id = ""
	end
	local r = id ~= "" and G.Var[id] and id or nil
	ply.KvnGantBrut, ply.KvnGantSid, ply.KvnGantId = v, s, r
	return r
end

