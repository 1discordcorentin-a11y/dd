-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_f4_current/sh_profil.lua











KAVEN = KAVEN or {}
KAVEN.ProfilConfig = KAVEN.ProfilConfig or {}
local C = KAVEN.ProfilConfig

C.RangDecor = 2



C.Vues = C.Vues or {}


C.Vues.rp_rockford_glife_new_v1b = C.Vues.rp_rockford_glife_new_v1b or {
	station = { pos = { 12100, 6495, 216 }, ang = { 7.4, 90.0, 0 }, fov = 90 },
	kappels = { pos = { 9750, -2716, 168 }, ang = { 2.4, 90.0, 0 }, fov = 90 },
	boite = { pos = { -7751, 2632, -228 }, ang = { 3.8, 0.0, 0 }, fov = 90 },
	concession = { pos = { -6600, 7150, 150 }, ang = { 1.9, 180.0, 0 }, fov = 90 },
	immobilier = { pos = { -11500, 5300, 214 }, ang = { 2.9, 0.0, 0 }, fov = 90 },
	entrepot = { pos = { 4273, -7773, 450 }, ang = { 12.5, 135.0, 0 }, fov = 90 },
	mine = { pos = { 5445, 11502, 154 }, ang = { 7.3, 0.0, 0 }, fov = 90 },
	centrale = { pos = { -6949, -3210, 300 }, ang = { 4.1, 0.0, 0 }, fov = 90 },
}

C.Vues.rp_rockford_kaven = C.Vues.rp_rockford_kaven or C.Vues.rp_rockford_glife_new_v1b

