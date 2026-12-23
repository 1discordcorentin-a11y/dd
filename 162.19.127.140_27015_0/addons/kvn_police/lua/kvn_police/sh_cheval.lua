-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_cheval.lua












KvnPolice = KvnPolice or {}
KvnPolice.Cheval = KvnPolice.Cheval or {}
local CH = KvnPolice.Cheval

local C = {}
CH.Config = C

C.Modele = "models/skyrim/horse.mdl"
C.Atelier = nil
C.Robe = 0
C.Selle = { groupe = "saddle", valeur = 2 }
C.Tapis = { motif = "saddleimperial", matiere = "models/kaven/cheval/tapis_gn" }
C.Echelle = 0.86




C.Metiers = { policier = true, commissaire = true }
C.Grade = 3


C.Allures = {
	{ id = "pas",   nom = "Pas",   vitesse = 80,  sequence = "walkforward",  sol = 75 },
	{ id = "trot",  nom = "Trot",  vitesse = 170, sequence = "trotforwardl", sol = 175 },
	{ id = "galop", nom = "Galop", vitesse = 310, sequence = "runforward",   sol = 291 },
}


C.Recul = 45
C.Acceleration = 220
C.Freinage = 420
C.Virage = { arret = 95, galop = 55 }
C.Marche = 22
C.Pente = 0.72
C.Hauteur = 150
C.Demi = 15
C.Avant = 52
C.Gravite = 600
C.Eau = 34

C.Siege = { pos = Vector(-6, 0, 58), modele = "models/nova/airboat_seat.mdl" }
C.Vie = 400
C.Abandon = 300
C.Max = 6
C.DelaiEcurie = 20
C.Distance = 140


C.Sons = {
	pas = { "npc/horse/foot/horse_walk_front01.mp3", "npc/horse/foot/horse_walk_back01.mp3",
		"npc/horse/foot/horse_walk_front02.mp3", "npc/horse/foot/horse_walk_back02.mp3",
		"npc/horse/foot/horse_walk_front03.mp3", "npc/horse/foot/horse_walk_back03.mp3",
		"npc/horse/foot/horse_walk_front04.mp3", "npc/horse/foot/horse_walk_back04.mp3",
		"npc/horse/foot/horse_walk_front05.mp3", "npc/horse/foot/horse_walk_back05.mp3",
		"npc/horse/foot/horse_walk_front06.mp3", "npc/horse/foot/horse_walk_back06.mp3" },
	course = { "npc/horse/foot/horse_sprint_front01.mp3", "npc/horse/foot/horse_sprint_back01.mp3",
		"npc/horse/foot/horse_sprint_front02.mp3", "npc/horse/foot/horse_sprint_back02.mp3",
		"npc/horse/foot/horse_sprint_front03.mp3", "npc/horse/foot/horse_sprint_back03.mp3",
		"npc/horse/foot/horse_sprint_front04.mp3", "npc/horse/foot/horse_sprint_back04.mp3",
		"npc/horse/foot/horse_sprint_front05.mp3", "npc/horse/foot/horse_sprint_back05.mp3",
		"npc/horse/foot/horse_sprint_front06.mp3", "npc/horse/foot/horse_sprint_back06.mp3" },

	cadence = { pas = 0.36, trot = 0.24, galop = 0.12 },
	monter = "npc/horse/horse_mount01.mp3",
	descendre = "npc/horse/horse_dismount01.mp3",
	repos = { "npc/horse/horse_idle_headshake01.mp3", "npc/horse/horse_idle_headshake02.mp3",
		"npc/horse/horse_idle_head01_a01.mp3", "npc/horse/horse_idle_head03_01.mp3" },
	blesse = { "npc/horse/horse_injured01.mp3", "npc/horse/horse_injured02.mp3" },
	cabre = "npc/horse/horse_rearup01.mp3",
}




C.Ecurie = {
	rp_rockford_glife_new_v1b = { pos = Vector(-9640, 2262, 8), ang = Angle(0, 270, 0) },
}
C.Ecurie.rp_rockford_kaven = C.Ecurie.rp_rockford_glife_new_v1b
C.SortieEcurie = Vector(150, 0, 0)
C.LacetSortie = 90



do
	local PC = KvnPolice.Config
	if PC then
		if PC.Positions then
			for carte, p in pairs(C.Ecurie) do
				PC.Positions[carte] = PC.Positions[carte] or {}
				PC.Positions[carte].ecurie = p
			end
		end
		if PC.OrdreObjets and not table.HasValue(PC.OrdreObjets, "ecurie") then PC.OrdreObjets[#PC.OrdreObjets + 1] = "ecurie" end
		if PC.TenuesPNJ and PC.TenuesPNJ.geolier then PC.TenuesPNJ.ecurie = PC.TenuesPNJ.geolier end
	end
end


C.Pose = {
	["ValveBiped.Bip01_Pelvis"] = Angle(0, 0, 4),
	["ValveBiped.Bip01_L_Thigh"] = Angle(-14, -6, 22),
	["ValveBiped.Bip01_L_Calf"] = Angle(-4, 40, 0),
	["ValveBiped.Bip01_L_Foot"] = Angle(0, -25, 0),
	["ValveBiped.Bip01_R_Thigh"] = Angle(14, -6, -22),
	["ValveBiped.Bip01_R_Calf"] = Angle(4, 40, 0),
	["ValveBiped.Bip01_R_Foot"] = Angle(0, -25, 0),
}
C.SequenceCavalier = "drive_airboat"



function CH.Allure(id)
	for i, a in ipairs(C.Allures) do
		if a.id == id then return a, i end
	end
end


function CH.ChevalDuSiege(siege)
	if not IsValid(siege) then return nil end
	local p = siege:GetParent()
	if IsValid(p) and p:GetClass() == "kvn_police_cheval" then return p end
	return nil
end


function CH.Monture(ply)
	if not (IsValid(ply) and ply:IsPlayer() and ply:InVehicle()) then return nil end
	return CH.ChevalDuSiege(ply:GetVehicle())
end


function CH.Raison(ply)
	if not IsValid(ply) then return "Joueur invalide." end
	if SERVER and ply:IsSuperAdmin() then return nil end
	local cle = KvnPolice.CleDeTeam and KvnPolice.CleDeTeam(ply:Team())
	if not (cle and C.Metiers[cle]) then return "L'écurie est réservée à la gendarmerie." end
	local g
	if SERVER and KvnPolice.GradeDe then g = KvnPolice.GradeDe(ply)
	elseif CLIENT and ply == LocalPlayer() and KvnPolice.Moi then g = KvnPolice.Moi.grade end
	if cle ~= "commissaire" and (tonumber(g) or 1) < C.Grade then
		local info = KvnPolice.InfoGrade and KvnPolice.InfoGrade(C.Grade)
		return "La garde à cheval ouvre au grade de " .. (info and info.nom or ("grade " .. C.Grade)) .. "."
	end
	return nil
end


hook.Add("CalcMainActivity", "KvnPolice_Cheval", function(ply)
	if not CH.Monture(ply) then return end
	local seq = ply:LookupSequence(C.SequenceCavalier)
	if seq and seq >= 0 then return ACT_MP_STAND_IDLE, seq end
end)

