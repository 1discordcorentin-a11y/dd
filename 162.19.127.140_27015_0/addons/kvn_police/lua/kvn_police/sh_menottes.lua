-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_menottes.lua





































KvnPolice = KvnPolice or {}
KvnPolice.Menottes = KvnPolice.Menottes or {}
local KM = KvnPolice.Menottes



do
	local CODES = {
		MEN_CONFISQUER = 92, AMD_ENVOYER = 93, AMD_ABANDON = 94, AMD_REPONDRE = 98, COF_POSER = 99,
		MEN_FOUILLE = 240, MEN_FERMER = 241, AMD_CARNET = 242, AMD_AMENDE = 243,
	}
	KvnPolice.OP = KvnPolice.OP or {}
	for nom, code in pairs(CODES) do
		for autre, c in pairs(KvnPolice.OP) do
			if c == code and autre ~= nom then
				ErrorNoHalt("[Kaven Gendarmerie] code réseau " .. code .. " de " .. nom .. " déjà pris par " .. autre .. "\n")
			end
		end
		KvnPolice.OP[nom] = code
	end
end



KM.C = {
	MaxAmendes = 3,


	RecidiveDuree = 24 * 3600,
	RecidiveFacteur = 2,
	DelaiPaiement = 90,
	GelMax = 45,
	GelRepos = 90,
	PorteeCarnet = 300,
	PorteeMenottes = 110,
	DistanceMenottes = 120,
	PorteeVehicule = 160,
	RayonSuspect = 350,
	LiberationAuto = 300,
	RayonGarde = 500,
	VitesseMenotte = 80,
	TraineRayon = 200,
	TraineForce = 4,
	Crochetage = 10,
	PartAgent = 0.5,



	PartVilleAuCoffre = false,
	PropsMax = 10,
	HersesMax = 2,
	HerseDuree = 120,
	PorteePose = 300,
	CoffreRayon = 1200,
}




KM.Armes = { menottes = "kvn_menottes", menotte = "kvn_menotte", carnet = "kvn_carnet" }
KM.Modeles = {
	menottesV = "models/sterling/c_enchanced_handcuffs.mdl",
	menottesW = "models/sterling/w_enhanced_handcuffs.mdl",
	carnetW = "models/props_lab/clipboard.mdl",
}



function KvnPolice.EstMenotte(p)
	if not (IsValid(p) and p:IsPlayer()) then return false end
	if SERVER then return p.KvnMenotte ~= nil end
	return p:GetNW2Bool("kvn_menotte", false) == true
end


function KvnPolice.EscorteurClient(p)
	if not IsValid(p) then return nil end
	local a = p:GetNW2Entity("kvn_escorte_par")
	if IsValid(a) then return a end
	return nil
end








local cacheListe, cachePolice, cacheService = nil, {}, {}

local function liste()
	local VP = KAVEN and KAVEN.VoituresPolice
	local l = VP and VP.Liste
	if l ~= cacheListe then
		cacheListe, cachePolice, cacheService = l, {}, {}
	end
	return istable(l) and l or nil
end

local function estPolice(v)
	if not istable(v) then return false end
	if v.police ~= nil then return v.police == true end
	local c = string.lower(tostring(v.categorie or "KAVEN - Police"))
	return string.find(c, "police", 1, true) ~= nil or string.find(c, "gendarm", 1, true) ~= nil
		or string.find(c, "raid", 1, true) ~= nil
end

function KvnPolice.ClasseVehiculePolice(classe)
	if not isstring(classe) or classe == "" then return false end
	local l = liste()
	if not l then return false end
	local r = cachePolice[classe]
	if r == nil then
		r = estPolice(l[classe])
		cachePolice[classe] = r
	end
	return r
end

function KvnPolice.ClasseVehiculeService(classe)
	if not isstring(classe) or classe == "" then return false end
	local l = liste()
	if not l then return false end
	local r = cacheService[classe]
	if r == nil then
		r = l[classe] ~= nil
		cacheService[classe] = r
	end
	return r
end


function KvnPolice.ClasseDe(ent)
	if not IsValid(ent) then return nil end
	local p = ent.GetParent and ent:GetParent()
	if IsValid(p) then ent = p end
	if isfunction(ent.GetVehicleClass) then
		local c = ent:GetVehicleClass()
		if isstring(c) and c ~= "" then return c end
	end
	return nil
end

function KvnPolice.EstVehiculePolice(ent)
	return KvnPolice.ClasseVehiculePolice(KvnPolice.ClasseDe(ent))
end

function KvnPolice.EstVehiculeService(ent)
	return KvnPolice.ClasseVehiculeService(KvnPolice.ClasseDe(ent))
end







KM.Amendes = {

	{ "Excès de vitesse de moins de 30 km/h", 3000, "Circulation" },
	{ "Excès de vitesse de 30 à 50 km/h", 7500, "Circulation" },
	{ "Grand excès de vitesse, plus de 50 km/h", 15000, "Circulation" },
	{ "Conduite dangereuse", 6000, "Circulation" },
	{ "Feu rouge ou stop non respecté", 2500, "Circulation" },
	{ "Conduite sur le trottoir", 3000, "Circulation" },
	{ "Circulation à contresens", 4000, "Circulation" },
	{ "Refus de céder le passage aux secours", 5000, "Circulation" },
	{ "Délit de fuite après un accident", 10000, "Circulation" },
	{ "Rodéo urbain", 25000, "Circulation" },

	{ "Téléphone au volant", 2500, "Circulation" },
	{ "Dépassement dangereux", 4000, "Circulation" },
	{ "Conduite sans permis", 5000, "Circulation" },
	{ "Course de rue", 15000, "Circulation" },
	{ "Klaxon abusif ou nuisance sonore d'un véhicule", 1500, "Circulation" },
	{ "Tapage", 1500, "Ordre public" },
	{ "Insultes sur la voie publique", 2000, "Ordre public" },
	{ "Trouble à l'ordre public", 3000, "Ordre public" },
	{ "Dégradation du mobilier urbain", 4000, "Ordre public" },
	{ "Intrusion dans un lieu interdit", 5000, "Ordre public" },
	{ "Refus d'obtempérer léger", 5000, "Ordre public" },
	{ "Nuisance sonore (musique)", 1500, "Ordre public" },
	{ "Ivresse publique", 2000, "Ordre public" },
	{ "Dépôt d'ordures sauvage", 2000, "Ordre public" },
	{ "Vente à la sauvette", 3000, "Ordre public" },
	{ "Rassemblement non déclaré", 3000, "Ordre public" },
	{ "Consommation de stupéfiants en public", 4000, "Ordre public" },
	{ "Arme sortie en public", 5000, "Armes" },
	{ "Port d'arme visible", 7500, "Armes" },
	{ "Port d'arme lourde visible", 15000, "Armes" },
	{ "Tir en l'air", 10000, "Armes" },
	{ "Arme blanche visible", 3000, "Armes" },

	{ "Visage masqué en ville", 2000, "Identité et outrage" },
	{ "Outrage léger", 2500, "Identité et outrage" },
	{ "Refus de contrôle d'identité", 4000, "Identité et outrage" },
	{ "Fausse identité donnée à un agent", 5000, "Identité et outrage" },

	{ "Stationnement gênant", 1500, "Stationnement", true },
	{ "Stationnement sur le trottoir", 2000, "Stationnement", true },
	{ "Stationnement en double file", 2000, "Stationnement", true },
	{ "Stationnement sur un passage piéton", 2500, "Stationnement", true },
	{ "Stationnement sur une place handicapée", 4000, "Stationnement", true },
	{ "Stationnement devant la caserne ou le commissariat", 4000, "Stationnement", true },
	{ "Stationnement sur place des secours", 4000, "Stationnement", true },
	{ "Véhicule abandonné sur la chaussée", 5000, "Stationnement", true },
	{ "Excès de vitesse au radar (véhicule)", 6000, "Véhicule", true },
	{ "Véhicule dangereux ou en mauvais état", 2500, "Véhicule", true },
	{ "Conduite sans phares la nuit", 1000, "Véhicule", true },
}


KM.AmendeParNom = {}
for _, a in ipairs(KM.Amendes) do
	KM.AmendeParNom[a[1]] = { nom = a[1], prix = a[2], categorie = a[3], vehicule = a[4] == true }
end


function KM.PrixAmende(nom, enRecidive)
	local a = KM.AmendeParNom[nom]
	if not a then return 0 end
	return enRecidive and math.floor(a.prix * (tonumber(KM.C.RecidiveFacteur) or 2)) or a.prix
end





function KM.LireAmendes(cochees, pourVehicule, recid)
	if not istable(cochees) then return nil end
	if not istable(recid) then recid = nil end
	local noms, vus, total, doubles = {}, {}, 0, {}
	for i = 1, math.min(#cochees, 8) do
		local n = cochees[i]
		local a = isstring(n) and #n <= 120 and KM.AmendeParNom[n] or nil
		if a and not vus[n] and a.vehicule == (pourVehicule == true) then
			vus[n] = true
			noms[#noms + 1] = n
			local double = recid ~= nil and recid[n] == true
			if double then doubles[#doubles + 1] = n end
			total = total + KM.PrixAmende(n, double)
		end
	end
	if #noms == 0 or #noms > KM.C.MaxAmendes then return nil end
	return noms, total, doubles
end







KM.Coffre = {
	{ modele = "models/props_junk/trafficcone001a.mdl", nom = "Cône", fige = false },
	{ modele = "models/props_c17/concrete_barrier001a.mdl", nom = "Béton", fige = true },
	{ modele = "models/props_wasteland/barricade001a.mdl", nom = "Barricade", fige = true },
	{ modele = "models/props_wasteland/barricade002a.mdl", nom = "Barricade", fige = true },
	{ modele = "models/props_c17/fence01a.mdl", nom = "Grillage", fige = true },
	{ modele = "models/props_c17/fence02a.mdl", nom = "Grillage", fige = true },
	{ modele = "models/props_c17/fence03a.mdl", nom = "Grillage", fige = true },
	{ modele = "models/props_c17/fence04a.mdl", nom = "Grillage", fige = true },
	{ modele = "models/als/speed_bump/bump_element_yellow_static.mdl", nom = "Dos-d'âne jaune", fige = true },
	{ modele = "models/als/speed_bump/bump_element_black_static.mdl", nom = "Dos-d'âne noir", fige = true },
	{ modele = "models/als/speed_bump/bump_element_end_yellow_static.mdl", nom = "Bout jaune", fige = true },
	{ modele = "models/als/speed_bump/bump_element_end_black_static.mdl", nom = "Bout noir", fige = true },
}


KM.ClasseHerse = "sv_spikestrip"
KM.ModeleHerse = "models/novacars/spikestrip/spikestrip.mdl"


local herse
function KM.Herse()
	if not scripted_ents.GetStored(KM.ClasseHerse) then return nil end

	herse = herse or { classe = KM.ClasseHerse, modele = KM.ModeleHerse, nom = "Herse", fige = true, herse = true, lacet = 0 }
	return herse
end


function KM.ObjetCoffre(modele)
	if not isstring(modele) then return nil end
	modele = string.lower(modele)
	for _, o in ipairs(KM.Coffre) do
		if o.modele == modele then return o end
	end
	local h = KM.Herse()
	if h and h.modele == modele then return h end
	return nil
end




function KM.EnServiceLocal()
	if SERVER then return false end
	local H = KvnPolice.Hud
	return H ~= nil and isfunction(H.EnService) and H.EnService() == true
end






local SANS_SAUT = bit.bnot(IN_JUMP)
local TIRE = Vector(0, 0, 0)
hook.Add("SetupMove", "KvnPolice_Menottes", function(ply, mv)
	if not KvnPolice.EstMenotte(ply) or ply:InVehicle() then return end
	local C = KM.C
	mv:SetButtons(bit.band(mv:GetButtons(), SANS_SAUT))
	mv:SetMaxClientSpeed(C.VitesseMenotte)
	mv:SetMaxSpeed(C.VitesseMenotte)
	local a = ply:GetNW2Entity("kvn_escorte_par")
	if not IsValid(a) or a:InVehicle() then return end
	local ecart = a:GetPos() - mv:GetOrigin()
	if ecart:LengthSqr() >= C.TraineRayon * C.TraineRayon then return end
	TIRE.x, TIRE.y, TIRE.z = ecart.x * C.TraineForce, ecart.y * C.TraineForce, -100
	mv:SetVelocity(TIRE)
end)


hook.Add("PlayerSwitchWeapon", "KvnPolice_Menottes", function(ply, _, nouvelle)
	if SERVER and IsValid(ply.KvnMenotteGeste) then return true end
	if not KvnPolice.EstMenotte(ply) then return end
	if IsValid(nouvelle) and nouvelle:GetClass() == KM.Armes.menotte then return end
	return true
end)





local function cibleCrochet(ent) return IsValid(ent) and ent:IsPlayer() and KvnPolice.EstMenotte(ent) end

hook.Add("canLockpick", "KvnPolice_Menottes", function(ply, ent, trace)
	if not cibleCrochet(ent) then return end
	if not IsValid(ply) or ply == ent or KvnPolice.EstMenotte(ply) then return false end
	local pos = istable(trace) and trace.HitPos or ent:GetPos()
	if ply:GetShootPos():DistToSqr(pos) > 4000 then return false end
	return true
end)

hook.Add("lockpickTime", "KvnPolice_Menottes", function(_, ent)
	if cibleCrochet(ent) then return KM.C.Crochetage end
end)


hook.Add("onLockpickCompleted", "KvnPolice_Menottes", function(ply, reussi, ent)
	if not (IsValid(ent) and ent:IsPlayer()) then return end
	if not (reussi and KvnPolice.EstMenotte(ent)) then return end
	if SERVER and isfunction(KvnPolice.Demenotter) then
		KvnPolice.Demenotter(ent)
		if isfunction(KvnPolice.Notifier) then
			KvnPolice.Notifier(ent, "info", "Tes menottes ont été crochetées.", { label = "Gendarmerie", duree = 5 })
		end
		if isfunction(KvnPolice.Journal) and IsValid(ply) then
			KvnPolice.Journal("menottes", ply:Nick() .. " crochète les menottes de " .. ent:Nick(), ply:SteamID64() or "")
		end
	end
	return true
end)

