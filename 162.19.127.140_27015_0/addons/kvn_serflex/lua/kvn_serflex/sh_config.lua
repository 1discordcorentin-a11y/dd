-- oink.industries
-- lua source: addons/kvn_serflex/lua/kvn_serflex/sh_config.lua


local S = KvnSerflex

S.Arme = "kvn_serflex"
S.ArmeLie = "kvn_serflex_lie"

S.C = {
	PorteeLier = 95,
	DureeLier = 2,
	PorteeActe = 105,
	PorteeMur = 135,
	PorteeVehicule = 160,

	DureeAmi = 6,
	DureePolice = 2,



	Duree = 1e9,
	Nouveau = 600,

	Vitesse = 105,
	TireDistance = 44,
	GesteDistance = 36,
	TireGain = 7,
	TireMax = 250,
	TireRayon = 260,
	Corde = 62,


	DebattreApres = 20,
	DebattreReussites = 6,
	DebattreTour = 1.5,
	DebattrePause = 1.1,
}





S.Message = "kvn_serflex"
S.M = { ETAT = 1, MESURE = 2, MOT = 3, FICHE = 4, GESTE = 5, VU = 6 }
S.A = { MENER = 1, BAILLON = 2, YEUX = 3, LIBRE = 4, INSPECTER = 5, ACCROCHER = 6, AMI = 7, AMI_FIN = 8, DEBATTRE = 9, VEHICULE = 10, VOLER = 11 }

S.Son = {
	cran = { "kaven/serflex/cran1.wav", "kaven/serflex/cran2.wav", "kaven/serflex/cran3.wav" },
	serre = "kaven/serflex/serre.wav", ruban = "kaven/serflex/ruban.wav", tissu = "kaven/serflex/tissu.wav",
	lache = "kaven/serflex/lache.wav", anneau = "kaven/serflex/anneau.wav",
	tire = "kaven/serflex/tire.wav", colle = "kaven/serflex/colle.wav", arrache = "kaven/serflex/arrache.wav",
	tendu = "kaven/serflex/tendu.wav", noeud = "kaven/serflex/noeud.wav", lame = "kaven/serflex/lame.wav",
	coupe = "kaven/serflex/coupe.wav", empoigne = "kaven/serflex/empoigne.wav", visse = "kaven/serflex/visse.wav",
	palpe = "kaven/serflex/palpe.wav",
	zip = "kaven/serflex/zip.wav", zip2 = "kaven/serflex/zip2.wav",
	ouvre = "kaven/serflex/ouvre.wav", ferme = "kaven/serflex/ferme.wav",
	survol = "kaven/serflex/survol.wav", clic = "kaven/serflex/clic.wav",
}



local function categorie(p)
	local m = RPExtraTeams and RPExtraTeams[p:Team()]
	return m and m.category
end


function S.PeutLier(p)
	if not (IsValid(p) and p:IsPlayer()) then return false end
	if S.PourTous then return true end
	if TEAM_STAFF and p:Team() == TEAM_STAFF then return true end
	local R = KAVEN and KAVEN.Racket
	local l = R and R.Illegaux or { ["Criminels"] = true, ["Farm illégal"] = true, ["Famille"] = true }
	return l[categorie(p)] == true
end


function S.Gere(p, otage)
	local e = S.De(otage)
	if not e or p == otage or not IsValid(p) then return false end
	if S.De(p) then return false end
	if e.par == p then return true end
	if not IsValid(e.par) or not S.PeutLier(p) then return false end
	local R = KAVEN and KAVEN.Racket
	if R and isfunction(R.Clan) then return R.Clan(p) == R.Clan(e.par) end
	return p:Team() == e.par:Team()
end


function S.Agent(p)
	if SERVER then return p.KvnPolService ~= nil end
	local KM = KvnPolice and KvnPolice.Menottes
	return p == LocalPlayer() and KM ~= nil and isfunction(KM.EnServiceLocal) and KM.EnServiceLocal() == true
end


local BAS, HAUT = Vector(-5, -5, -5), Vector(5, 5, 5)
function S.Vise(p, portee, sauf)
	local o = p:EyePos()
	local tr = util.TraceHull({ start = o, endpos = o + p:GetAimVector() * portee, filter = sauf and { p, sauf } or p, mins = BAS, maxs = HAUT, mask = MASK_SHOT_HULL })
	return IsValid(tr.Entity) and tr.Entity or nil
end


function S.VehiculeVise(p, otage)
	local e = S.Vise(p, S.C.PorteeVehicule, otage)
	if e and e:IsPlayer() then e = e:InVehicle() and e:GetVehicle() or nil end
	if not IsValid(e) then return nil end
	local parent = e:GetParent()
	if e:IsVehicle() and e:GetClass() == "prop_vehicle_prisoner_pod" and IsValid(parent) then return parent end
	if e:IsVehicle() or e.IsGlideVehicle or e.IsSimfphyscar or e:GetClass() == "gmod_sent_vehicle_fphysics_base" then return e end
	if IsValid(parent) and (parent:IsVehicle() or parent.IsGlideVehicle) then return parent end
	return nil
end


function S.MurVise(p, otage)
	local o = p:EyePos()
	local tr = util.TraceLine({ start = o, endpos = o + p:GetAimVector() * S.C.PorteeMur, filter = { p, otage }, mask = MASK_SOLID })
	if not tr.Hit or tr.HitSky or math.abs(tr.HitNormal.z) > 0.5 then return nil end
	if tr.HitWorld then return tr end

	local e = tr.Entity
	if not IsValid(e) or e:IsPlayer() or e:IsNPC() or e:IsVehicle() then return nil end
	local c = e:GetClass()
	if c == "prop_dynamic" or c == "prop_physics" or c == "func_brush" then
		if SERVER and c == "prop_physics" then
			local ph = e:GetPhysicsObject()
			if not IsValid(ph) or ph:IsMotionEnabled() then return nil end
		end
		return tr
	end
	return nil
end

