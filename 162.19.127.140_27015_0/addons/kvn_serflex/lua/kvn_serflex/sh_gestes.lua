-- oink.industries
-- lua source: addons/kvn_serflex/lua/kvn_serflex/sh_gestes.lua
















local S = KvnSerflex
local TETE = Vector(22, 0, -1.5)
local MAINS = Vector(24.5, 0, -2.5)

S.Gestes = {


	ligoter = { id = 1, duree = 2.0, cible = "mains", contact = MAINS, tangage = 36, dos = true,
		bras = { 0.24, 0.56, 0.40, 0.70 }, passe = 0.90,
		tractions = { { 1.06, 1.24, 0.62 }, { 1.46, 1.60, 0.28 }, { 1.80, 1.88, 0.10 } },
		camera = { { 0.24, Angle(0.5, 0.9, 0.6), 0.09 }, { 0.88, Angle(-0.6, 0, 0) }, { 1.08, Angle(-1.1, -1.3, 1.7), 0.08 }, { 1.47, Angle(-0.9, -1.0, 1.3) }, { 1.80, Angle(-1.5, -0.6, 0.9) } },
		sons = { { 0.10, "palpe", 0.4 }, { 0.26, "empoigne", 0.7 }, { 0.86, "cran", 0.5 }, { 1.06, "zip", 1 }, { 1.45, "zip2", 1 }, { 1.80, "serre", 0.9 } } },
	ligoter_fin = { id = 2, duree = 0.62, cible = "mains", contact = MAINS, tangage = 36, revient = 0.34,
		camera = { { 0.21, Angle(0.7, 0, 0) } }, sons = { { 0.20, "palpe", 0.9 } } },
	ruban = { id = 3, coups = { { 0.72, Angle(-5, 0, 0) }, { 0.92, Angle(0, 2.5, 0) }, { 1.20, Angle(0, -2, 1) } },
		duree = 1.60, effet = 1.18, cible = "tete", contact = TETE, tangage = 5, approche = true, revient = 0.26,
		pose = { 0.78, 1.08 }, camera = { { 0.30, Angle(-0.4, 0, 0.5) }, { 0.76, Angle(0.9, 0, 0) }, { 1.20, Angle(-0.4, -1.1, 0.8) } },
		sons = { { 0.28, "tire", 1 }, { 0.75, "colle", 0.9 }, { 1.19, "arrache", 0.45 }, { 1.26, "tissu", 0.25 } } },
	ruban_retirer = { id = 4, coups = { { 0.43, Angle(-1, -7, 3) } },
		duree = 0.90, effet = 0.50, cible = "tete", contact = TETE, tangage = 5, approche = true, ote = 0.43,
		camera = { { 0.43, Angle(-0.8, -2.0, 1.6) } }, sons = { { 0.30, "palpe", 0.4 }, { 0.41, "arrache", 1 } } },
	foulard = { id = 5, coups = { { 0.72, Angle(-4, 0, 0) }, { 1.16, Angle(-3, 0, 1) }, { 1.38, Angle(-3.5, 0, -1) } },
		duree = 1.80, effet = 1.46, cible = "tete", contact = TETE, tangage = 5, approche = true, revient = 0.28,
		pose = { 0.78, 1.02 }, camera = { { 0.32, Angle(-0.3, 0, 0.4) }, { 0.76, Angle(0.8, 0, 0) }, { 1.16, Angle(-0.9, 0, 0) }, { 1.38, Angle(-1.2, 0, 0) } },
		sons = { { 0.32, "tendu", 0.9 }, { 0.66, "tissu", 0.6 }, { 1.02, "noeud", 0.7 }, { 1.16, "noeud", 0.95 }, { 1.38, "tendu", 0.7 }, { 1.40, "noeud", 1 } } },
	foulard_retirer = { id = 6, coups = { { 0.40, Angle(-4, 0, 0) } },
		duree = 0.95, effet = 0.54, cible = "tete", contact = TETE, tangage = 5, approche = true, ote = 0.38,
		camera = { { 0.40, Angle(-1.0, 0, 0), 0.10 } }, sons = { { 0.26, "palpe", 0.3 }, { 0.36, "tissu", 0.8 } } },
	cutter = { id = 7, coups = { { 0.76, Angle(3, 0, 1) } }, dos = true,
		duree = 1.35, effet = 0.78, coupe = 0.74, cible = "mains", contact = MAINS, tangage = 36, approche = true,
		camera = { { 0.45, Angle(0.4, 0.3, 0) }, { 0.73, Angle(-1.6, -0.6, 1.2) } },
		sons = { { 0.22, "lame", 0.9 }, { 0.45, "empoigne", 0.4 }, { 0.71, "coupe", 1 }, { 1.02, "cran", 0.4 } } },
	saisir = { id = 8, coups = { { 0.32, Angle(3, 4, -1) } },
		duree = 0.80, main = "L", cible = "bras", contact = Vector(24, 3.6, -2.2), tangage = 14, approche = true, revient = 0.34,
		camera = { { 0.27, Angle(0.5, 0.8, 0.5) }, { 0.36, Angle(-0.5, -1.0, -0.8) } }, sons = { { 0.25, "empoigne", 1 } } },
	accrocher = { id = 9, coups = { { 0.44, Angle(2, 2, 0) }, { 0.83, Angle(1.5, -2, 0) } },
		duree = 1.25, effet = 0.44, cible = "mur", contact = Vector(23, 0, -2.5), tangage = 6,
		camera = { { 0.42, Angle(1.3, 0, 0.6) }, { 0.84, Angle(-0.4, 0.8, -0.6) } },
		sons = { { 0.41, "anneau", 1 }, { 0.50, "visse", 0.8 }, { 0.70, "visse", 0.7 }, { 0.82, "tendu", 0.9 } } },
	pousser = { id = 10, coups = { { 0.24, Angle(9, 0, 0) } },
		duree = 0.75, effet = 0.48, cible = "crane", contact = Vector(24, 0, 1.5), tangage = 10, approche = true, revient = 0.24,
		camera = { { 0.23, Angle(1.0, 0, 0) } }, sons = { { 0.21, "empoigne", 0.9 } } },
	palper = { id = 11, duree = 1.25, cible = "torse", contact = Vector(25, 0, -1.5), tangage = 14, approche = true,
		sons = { { 0.25, "palpe", 0.6 }, { 0.40, "palpe", 0.5 }, { 0.56, "palpe", 0.6 }, { 0.82, "tissu", 0.4 } } },

	voler = { id = 14, duree = 1.10, effet = 0.62, cible = "torse", contact = Vector(25, 0, 3.5), tangage = 26, approche = true, revient = 0.30,
		coups = { { 0.60, Angle(1, -2, 0.5) } }, camera = { { 0.22, Angle(0.4, 0.4, 0) }, { 0.60, Angle(-0.7, -1.2, 1.1) } },
		sons = { { 0.20, "palpe", 0.6 }, { 0.42, "tissu", 0.5 }, { 0.58, "empoigne", 0.9 } } },
	defaire = { id = 12, duree = 1.6, boucle = true, cible = "mains", contact = MAINS, tangage = 36, approche = true, dos = true,
		sons = { { 0.36, "cran", 0.6 }, { 0.44, "cran", 0.4 }, { 1.16, "cran", 0.6 }, { 1.24, "cran", 0.4 } } },

	secouer = { id = 13, coups = { { 0.05, Angle(-1.5, 2, 1) }, { 0.20, Angle(1, -2, -1) } },
		duree = 0.60, seul = true },

	sortir = { duree = 0.62 },
	attente = { duree = 3.6, boucle = true },
	manie = { duree = 1.3 },
}
S.GesteParId = {}
for nom, d in pairs(S.Gestes) do
	d.nom = nom
	if d.id then S.GesteParId[d.id] = d end
end


function S.Lisse(x, a, b)
	x = math.Clamp((x - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end


function S.Serrage(t)
	local f = 0
	for _, a in ipairs(S.Gestes.ligoter.tractions) do f = f + a[3] * S.Lisse(t, a[1], a[2]) end
	return math.min(f, 1)
end



function S.GesteDe(p)
	if SERVER then
		local g = p.KvnSerflexFait
		return g and CurTime() < g.fin and g or nil
	end
	local g = S.Fait and S.Fait[p:UserID()]
	return g and not g.arret and CurTime() < g.fin and g or nil
end

function S.GesteSur(o)
	if SERVER then
		local g = o.KvnSerflexSubit
		return g and CurTime() < g.fin and g or nil
	end
	local g = S.Subit and S.Subit[o:UserID()]
	return g and not g.arret and CurTime() < g.fin and g or nil
end


function S.Occupe(p, o)
	for _, g in ipairs({ S.GesteDe(p) or false, IsValid(o) and S.GesteSur(o) or false }) do
		if g then
			local d = S.Gestes[g.nom]
			if d.effet or d.boucle or g.nom == "ligoter" then return g end
		end
	end
	return nil
end


local MAINS = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD)
hook.Add("StartCommand", "KvnSerflex_Geste", function(p, cmd)
	local g = S.GesteDe(p)
	if not g or g.nom == "ligoter" or g.nom == "ligoter_fin" then return end
	local b = cmd:GetButtons()
	if bit.band(b, MAINS) ~= 0 then cmd:SetButtons(bit.band(b, bit.bnot(MAINS))) end
end)

