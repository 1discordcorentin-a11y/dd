-- oink.industries
-- lua source: addons/kvn_armes_visibles/lua/kvn_armes_visibles/sh_config.lua


local AV = KvnArmesVisibles



AV.NW = "kvn_av"


AV.Reglage = "armes_visibles.actif"


AV.ConVar = "kaven_armes_visibles"




AV.Metiers = { "policier", "psig", "gipn", "colonel", "commissaire" }


AV.Entree = 1500
AV.Sortie = 1650
AV.Cuisse = 800



AV.ParSorte = 2
AV.MaxLongueur = 500






AV.Armes = {

	arc9_go_awp       = { "precision", 100 },
	arc9_go_m4a1      = { "fusil", 90 },
	arc9_go_aug       = { "fusil", 88 },
	arc9_go_sg556     = { "fusil", 86 },
	arc9_go_m4a4      = { "fusil", 80 },
	arc9_go_famas     = { "fusil", 70 },
	arc9_go_xm1014    = { "pompe", 60 },
	arc9_go_m3        = { "pompe", 55 },
	arc9_go_nova      = { "pompe", 50 },
	arc9_go_mp5sd     = { "pm", 40 },
	arc9_go_ump       = { "pm", 30 },

	arc9_go_deagle    = { "pistolet", 30 },
	arc9_go_fiveseven = { "pistolet", 20 },
	arc9_go_usp       = { "pistolet", 10 },
}



AV.TypeParTenue = {
	pistol = "pistolet", revolver = "pistolet", duel = "pistolet",
	smg = "pm", shotgun = "pompe", ar2 = "fusil", crossbow = "precision",
}


AV.Poing = { pistolet = true }






















AV.PosesDefaut = {
	fusil     = { os = "ValveBiped.Bip01_Spine2", pos = { -2, -8, -3 },  ang = { -40, 0, 180 } },
	pompe     = { os = "ValveBiped.Bip01_Spine2", pos = { -2, -8, -3 },  ang = { -40, 0, 180 } },
	pm        = { os = "ValveBiped.Bip01_Spine2", pos = { 0, -7.5, -2 }, ang = { -45, 0, 180 } },
	precision = { os = "ValveBiped.Bip01_Spine2", pos = { -6, -8.5, -2 }, ang = { -25, 0, 180 } },
	pistolet  = { os = "ValveBiped.Bip01_R_Thigh", pos = { 4, 1.5, -6 }, ang = { 0, 10, 90 } },
}



function AV.RemettrePoses()
	AV.Poses = {}
	for t, p in pairs(AV.PosesDefaut) do
		AV.Poses[t] = { os = p.os, pos = { p.pos[1], p.pos[2], p.pos[3] }, ang = { p.ang[1], p.ang[2], p.ang[3] } }
	end
	AV.VersionPoses = (AV.VersionPoses or 0) + 1
end
if not AV.Poses then AV.RemettrePoses() end







local equipes, prochain = {}, 0
function AV.EquipesPolice()
	local t = RealTime()
	if t < prochain then return equipes end
	local KP = KvnPolice
	local neuf, n = {}, 0
	if KP and isfunction(KP.TeamDe) then
		for _, cle in ipairs(AV.Metiers) do
			local e = KP.TeamDe(cle)
			if e then neuf[e] = true n = n + 1 end
		end
	end
	equipes = neuf
	prochain = t + (n > 0 and 60 or 10)
	return equipes
end

