-- oink.industries
-- lua source: addons/kvn_mort/lua/kvn_mort/sh_config.lua


KvnMort = KvnMort or {}
local C = {}
KvnMort.Config = C




C.Duree = 10
C.DureeMedecin = 60





C.Arme = "kvn_defibrillateur"
C.DureeCharge = 3
C.Recharge = 5
C.Portee = 110
C.Vise = 44



C.RayonSol = 72
C.VieRelevee = 35




C.Prime = 2000
C.PrimeDelai = 600
C.Motif = "medecin"
C.MotifTexte = "prime de réanimation d'un médecin, payée par la ville"


C.ReperesMax = 6
C.MetresParUnite = 0.01905
C.RepereFondu = { 140, 160 }
C.RepereProche = { 2.5, 4 }






C.DefibContenus = {



	zozoar = {
		WorkshopId = "1830741675",
		vueModele = "models/medicmod/defib/v_defib.mdl",
		mondeModele = "models/medicmod/defib/w_defib.mdl",
		mains = true,
		vueFOV = 62,
		prise = "slam",
		sequences = { repos = "idle", choc = "shoot" },
		contact = 0,
		attaches = { "defib1", "defib2" },


		materiau = {
			["$basetexture"] = "models/medicmod/defibrillator/defib",
			["$bumpmap"] = "models/flat_normal",

			["$color"] = "[1 1 1]",
			["$color2"] = "[1.7 1.7 1.75]",
			["$phong"] = "1",
			["$phongboost"] = "1.6",
			["$phongexponent"] = "18",
			["$phongfresnelranges"] = "[0.3 0.8 2]",
			["$rimlight"] = "1",
			["$rimlightexponent"] = "4",
			["$rimlightboost"] = "1.2",
			["$envmap"] = "env_cubemap",
			["$envmaptint"] = "[0.05 0.05 0.05]",
			["$halflambert"] = "1",
		},
	},


	customhq = {
		WorkshopId = "453856288",
		vueModele = "models/weapons/custom/v_defib.mdl",
		mondeModele = "models/weapons/custom/w_defib.mdl",
		mains = true,
		vueFOV = 69,
		prise = "slam",
		sequences = { sortir = ACT_VM_DRAW, repos = "idle", charger = ACT_VM_SECONDARYATTACK, choc = "shock" },
		contact = 0,
	},
}

C.Defib = C.DefibContenus.zozoar


C.DefibCharge = {
	lueur = "sprites/light_glow02_add",
	arc = "sprites/lgtning",
	couleur = Color(127, 232, 220),
	vibration = 0.35,
	lumiere = 1.6,
}


C.DefibSons = {
	charge = "items/suitcharge1.wav",
	chocs = { "ambient/energy/zap2.wav", "ambient/energy/zap7.wav" },
	impact = "weapons/stunstick/stunstick_impact1.wav",
	pret = "buttons/button17.wav",
	perdu = "buttons/button10.wav",
}



C.Ambulanciers = {
	["models/player/paramed/m_pmd_1.mdl"] = 1, ["models/player/paramed/m_pmd_2.mdl"] = 0,
	["models/player/paramed/m_pmd_3.mdl"] = 1, ["models/player/paramed/m_pmd_4.mdl"] = 0,
	["models/player/paramed/m_pmd_5.mdl"] = 0, ["models/player/paramed/m_pmd_6.mdl"] = 0,
	["models/player/paramed/m_pmd_7.mdl"] = 0, ["models/player/paramed/m_pmd_8.mdl"] = 0,
	["models/player/paramed/m_pmd_9.mdl"] = 0,
	["models/player/paramed/fem_pmd_1.mdl"] = 0, ["models/player/paramed/fem_pmd_2.mdl"] = 1,
	["models/player/paramed/fem_pmd_3.mdl"] = 0, ["models/player/paramed/fem_pmd_4.mdl"] = 0,
	["models/player/paramed/fem_pmd_6.mdl"] = 1, ["models/player/paramed/fem_pmd_7.mdl"] = 1,
}
C.MancheAmbulancier = "[0.78 0.93 0.16]"


C.RepriseDeconnexion = true


local CH = KAVEN and KAVEN.Charte or {}
C.Couleurs = {
	turquoise = CH.Turquoise or Color(34, 201, 190),
	lagon     = CH.TurquoiseClair or Color(127, 232, 220),
	encre     = CH.Encre or Color(15, 42, 51),
	profond   = CH.EncreProfond or Color(10, 31, 38),
	craie     = CH.Craie or Color(244, 247, 243),
	vert      = Color(155, 225, 93),
	corail    = CH.Alerte or Color(240, 106, 90),
	etincelle = CH.Etincelle or Color(255, 209, 102),
}




function KvnMort.EstMedecin(ply)
	if not IsValid(ply) or not ply.Team or not istable(RPExtraTeams) then return false end
	local job = RPExtraTeams[ply:Team()]
	return istable(job) and job.medic == true
end



function KvnMort.NombreMedecins(sauf)
	local n = 0
	for _, p in player.Iterator() do
		if p ~= sauf and KvnMort.EstMedecin(p) then n = n + 1 end
	end
	return n
end


function KvnMort.PositionCorps(ply)
	return ply:GetNW2Vector("kvn_mort_pos", ply:GetPos())
end




function KvnMort.SecondPointCorps(ply)
	return ply:GetNW2Vector("kvn_mort_pos2", KvnMort.PositionCorps(ply))
end


function KvnMort.EstATerre(v)
	return IsValid(v) and v:IsPlayer() and not v:Alive() and v:GetNW2Float("kvn_mort_t0", 0) > 0
end






function KvnMort.Soigneur(v)
	if not IsValid(v) then return nil end
	local med = v:GetNW2Entity("kvn_mort_med")
	if not IsValid(med) then return nil end
	local rel = v:GetNW2Float("kvn_mort_rel", 0)
	if rel <= 0 or CurTime() - rel > C.DureeCharge + 1 then return nil end
	return med
end
















local HAUSSE = Vector(0, 0, 10)
local function estVoiture(e)

	return e:IsVehicle() or string.find(e:GetClass(), "vehicle", 1, true) ~= nil
end

local function bloqueVue(e) return not (e:IsPlayer() or e:IsRagdoll() or estVoiture(e)) end
local function bloqueSol(e)
	return not (e:IsPlayer() or e:IsRagdoll() or estVoiture(e) or e:GetClass() == "prop_physics")
end
local function voit(a, b, filtre)
	return util.TraceLine({ start = a, endpos = b, mask = MASK_SOLID_BRUSHONLY, filter = filtre }).Fraction > 0.97
end


local function viserPoint(oeil, vise, p)
	p = p + HAUSSE
	local vers = p - oeil
	local t = vers:Dot(vise)
	if t > 0 and vers:LengthSqr() < C.Portee * C.Portee and (oeil + vise * t):Distance(p) < C.Vise
		and voit(oeil, p, bloqueVue) then
		return 1, t
	end

	if vise.z < -0.05 and vers.z < 0 then
		local s = vers.z / vise.z
		if s < C.Portee then
			local q = oeil + vise * s
			local dx, dy = q.x - p.x, q.y - p.y
			local d2 = dx * dx + dy * dy
			if d2 < C.RayonSol * C.RayonSol and voit(oeil, q, bloqueVue) and voit(q, p, bloqueSol) then return 2, d2 end
		end
	end
	return nil
end


local function viser(oeil, vise, v)
	local p1, p2 = KvnMort.PositionCorps(v), KvnMort.SecondPointCorps(v)
	local regle, score = viserPoint(oeil, vise, p1)
	if p2 ~= p1 then
		local r2, s2 = viserPoint(oeil, vise, p2)
		if r2 and (not regle or r2 < regle or (r2 == regle and s2 < score)) then regle, score = r2, s2 end
	end
	return regle, score
end



function KvnMort.Vise(med, v)
	if not IsValid(med) or not med:Alive() or med:InVehicle() then return false end
	if v == med or not KvnMort.EstATerre(v) then return false end
	return viser(med:EyePos(), med:GetAimVector(), v) ~= nil
end

function KvnMort.CibleMedecin(med)
	if not IsValid(med) or not med:Alive() or med:InVehicle() then return nil end
	local oeil, vise = med:EyePos(), med:GetAimVector()
	local meilleur, meilleurRegle, meilleurScore
	for _, v in player.Iterator() do
		if v ~= med and KvnMort.EstATerre(v) then
			local regle, score = viser(oeil, vise, v)
			if regle and (not meilleur or regle < meilleurRegle or (regle == meilleurRegle and score < meilleurScore)) then
				meilleur, meilleurRegle, meilleurScore = v, regle, score
			end
		end
	end
	return meilleur
end

