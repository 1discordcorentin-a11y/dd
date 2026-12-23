-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_prise_tenues.lua















local PR = KvnTueur and KvnTueur.Prise
if not PR then return end



local function reste(cle)
	local g = KvnTueur.Derniere and KvnTueur.Derniere.gadgets
	if not istable(g) then return true end
	return (tonumber(g[cle]) or 0) > 0
end



local GESTE = 0.45
local function geste(w)
	local t = w.KvnGeste
	if not t then return 0 end
	local d = CurTime() - t
	if d < 0 or d > GESTE then return 0 end
	return 1
end







PR.Definir("kvn_tueur_poison", {
	objets = { { modele = "models/kaven/tueur/seringue.mdl" } },
	mains = {
		[1] = {
			objet = 1, pos = Vector(-2.73, 2.24, 3.05), doigts = Vector(-0.003, -0.141, -0.990), dos = Vector(-0.986, 0.168, -0.021),
			plis = { { -60, -80, -40 }, { -70, -85, -45 }, { -80, -90, -50 }, { -88, -90, -50 } },
			pouce = { Angle(0, 15, 30), Angle(0, 25, 0), Angle(0, 20, 0) },
		},
	},
	vue = { [1] = {
		bas = { o = Vector(18, -5.5, -5.5), a = Angle(8, 32, 195) },
		action = { o = Vector(22, -3, -3), a = Angle(-4, 30, 200) },
	} },
	dureeAction = 0.18,
	action = function(w) return (w.GetCible and IsValid(w:GetCible())) and 1 or 0 end,
	visible = function(w) return w:GetOwner() ~= LocalPlayer() or reste("poisons") end,
})





PR.Definir("kvn_tueur_balise", {
	objets = { { modele = "models/kaven/tueur/balise.mdl" } },
	mains = {
		[1] = {
			objet = 1, pos = Vector(-4.58, 0, 3.31), doigts = Vector(0.749, -0.504, -0.430), dos = Vector(0.187, -0.462, 0.867),
			plis = { { -50, -65, -40 }, { -55, -70, -45 }, { -75, -85, -50 }, { -85, -90, -50 } },
			pouce = { Angle(15, 30, 30), Angle(0, 0, 0), Angle(0, 0, 0) },
		},
	},
	vue = { [1] = {
		bas = { o = Vector(18, -5.5, -5), a = Angle(-30, 38, 0) },
		action = { o = Vector(25, -2.5, -8), a = Angle(-5, 15, 0) },
	} },
	dureeAction = 0.15,
	action = geste,
	visible = function(w) return w:GetOwner() ~= LocalPlayer() or reste("balisesRestantes") end,
})




PR.Definir("kvn_tueur_micro", {
	objets = { { modele = "models/kaven/tueur/micro.mdl" } },
	mains = {
		[1] = {
			objet = 1, pos = Vector(-3.61, 0, 3.96), doigts = Vector(0.559, -0.549, -0.621), dos = Vector(0.226, -0.620, 0.751),
			plis = { { -50, -65, -40 }, { -55, -70, -45 }, { -75, -85, -50 }, { -85, -90, -50 } },
			pouce = { Angle(10, 30, 30), Angle(0, 0, 0), Angle(0, 0, 0) },
		},
	},
	vue = { [1] = {
		bas = { o = Vector(21, -6, -6), a = Angle(-35, 40, -25) },
		action = { o = Vector(25, -3, -3.5), a = Angle(-35, 28, -25) },
	} },
	dureeAction = 0.15,
	action = geste,
	visible = function(w) return w:GetOwner() ~= LocalPlayer() or reste("microsRestants") end,
})





local ANNEAU = Vector(0, 0, 0.48)
local function pointAnneau(o)
	local x, y, z = ANNEAU.x, ANNEAU.y, ANNEAU.z
	return o[1] * x + o[2] * y + o[3] * z + o[4], o[5] * x + o[6] * y + o[7] * z + o[8], o[9] * x + o[10] * y + o[11] * z + o[12]
end
local cou = setmetatable({}, { __mode = "k" })

PR.Definir("kvn_tueur_garrot", {
	objets = { { modele = "models/kaven/tueur/garrot.mdl" }, { modele = "models/kaven/tueur/garrot.mdl" } },
	mains = {
		[1] = {


			objet = 1, pos = Vector(0, 3.1, -1.06), doigts = Vector(0, -1, 0), dos = Vector(0, 0, -1),
			plis = { { -92, -105, -20 }, { -92, -100, -40 }, { -96, -75, -70 }, { -88, -80, -10 } },
			pouce = { Angle(0, 0, 0), Angle(0, 40, 0), Angle(0, 32, 0) },
		},
		[2] = { miroir = true, objet = 2 },
	},
	vue = {
		[1] = {
			bas = { o = Vector(18, -4.5, -5.5), a = Angle(70, 10, -90) },
			action = { o = Vector(15, -6.5, -1.5), a = Angle(65, 25, -90) },
		},
		[2] = { miroir = true },
	},
	dureeAction = 0.25,
	action = function(w)
		local ply = w:GetOwner()
		return (IsValid(ply) and IsValid(ply:GetNW2Entity("kvn_tueur_garrot"))) and 1 or 0
	end,
	apres = function(T, objW, k, w, vue)
		local ax, ay, az = pointAnneau(objW[1])
		local bx, by, bz = pointAnneau(objW[2])
		local ply = w:GetOwner()
		local v = (not vue and IsValid(ply)) and ply:GetNW2Entity("kvn_tueur_garrot") or nil
		if IsValid(v) then

			local mdl = v:GetModel()
			local c = cou[v]
			if not c or c.m ~= mdl then c = { m = mdl, os = v:LookupBone("ValveBiped.Bip01_Neck1") } cou[v] = c end
			local p = c.os and v:GetBonePosition(c.os)
			if p then
				PR.Fil(ax, ay, az, p.x, p.y, p.z, 0, 0.12)
				PR.Fil(p.x, p.y, p.z, bx, by, bz, 0, 0.12)
				return
			end
		end

		PR.Fil(ax, ay, az, bx, by, bz, 2.2 * (1 - k), vue and 0.07 or 0.12)
	end,
})

