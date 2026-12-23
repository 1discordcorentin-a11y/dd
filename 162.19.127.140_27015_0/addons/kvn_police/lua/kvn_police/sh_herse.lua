-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_herse.lua














KvnPolice = KvnPolice or {}
local HS = KvnPolice.Herse or {}
KvnPolice.Herse = HS

HS.Outil = "kvn_police_herse"
HS.Classe = "kvn_police_stinger"
HS.ClassePlot = "kvn_police_plot"

HS.BRAS = 14
HS.ANGLE_DEPLIE = 15
HS.ANGLE_PLIE = 88
HS.PAS = HS.BRAS * math.cos(math.rad(HS.ANGLE_DEPLIE))
HS.BOITIER = Vector(18, 16, 6)
HS.MARCHE = 9
HS.ENTREE = 30


HS.VOL = 0.35
HS.DEPLIAGE = 0.95
HS.REPLIAGE = 0.75
HS.ACTIVE = HS.VOL + HS.DEPLIAGE * 0.8

local MASQUE = MASK_SOLID_BRUSHONLY
local HAUT = Vector(0, 0, 1)


function HS.CellulesMax(longueur)
	return math.max(0, math.floor((longueur - HS.BOITIER.x / 2) / HS.PAS))
end


function HS.X(i, pas)
	return HS.BOITIER.x / 2 + (i - 0.5) * (pas or HS.PAS)
end




function HS.Profil(depart, lacet, nMax)
	local dir = Angle(0, lacet, 0):Forward()
	local pts = {}
	local prec = depart
	local leve = (HS.MARCHE + 1) * HAUT
	for i = 1, nMax do
		local p = depart + dir * HS.X(i)
		p.z = prec.z
		local mur = util.TraceLine({ start = prec + leve, endpos = p + leve, mask = MASQUE })
		if mur.Hit then break end
		local sol = util.TraceLine({ start = p + leve, endpos = p - leve, mask = MASQUE })
		if not sol.Hit or sol.StartSolid or sol.HitNormal.z < 0.75 then break end
		if math.abs(sol.HitPos.z - prec.z) > HS.MARCHE then break end
		pts[i] = sol.HitPos
		prec = sol.HitPos
	end
	return pts, #pts
end



function HS.Dehors(pos)
	local tr = util.TraceLine({ start = pos + HAUT * 16, endpos = pos + HAUT * 6000, mask = MASQUE })
	return tr.HitSky == true or not tr.Hit
end



function HS.Calcul(ply)
	local C = KvnPolice.Config
	local R = C and C.PSIG and C.PSIG.herse
	if not R then return nil, "Herse indisponible." end
	local lacet = ply:EyeAngles().y
	local dir = Angle(0, lacet, 0):Forward()
	local pieds = ply:GetPos()
	local p = pieds + dir * HS.ENTREE
	local tr = util.TraceLine({ start = p + HAUT * 24, endpos = p - HAUT * 40, mask = MASQUE })
	if not tr.Hit or tr.StartSolid or tr.HitNormal.z < 0.75 then return nil, "Vise la route, juste devant toi." end

	local vue = util.TraceLine({ start = pieds + HAUT * 20, endpos = tr.HitPos + HAUT * 12, mask = MASQUE })
	if vue.Hit then return nil, "Vise la route, juste devant toi." end
	local depart = tr.HitPos
	local pts, n = HS.Profil(depart, lacet, HS.CellulesMax(R.longueurMax))
	if HS.X(n) + HS.PAS / 2 < R.longueurMin then return nil, "Pas assez de place pour la déplier.", depart, lacet, pts, n end
	if not (HS.Dehors(depart) or HS.Dehors(pts[n])) then
		return nil, "La herse se pose dehors, sur la route.", depart, lacet, pts, n
	end
	return depart, lacet, pts, n
end


function HS.CalculPlots(ply)
	local C = KvnPolice.Config
	local R = C and C.PSIG and C.PSIG.plots
	if not R then return {} end
	local dir = Angle(0, ply:EyeAngles().y, 0):Forward()
	local pieds = ply:GetPos()
	local l = {}
	local prec = pieds
	for i = 1, R.nombre do
		local p = pieds + dir * (40 + (i - 1) * R.ecart)
		p.z = prec.z
		local mur = util.TraceLine({ start = prec + HAUT * 30, endpos = p + HAUT * 30, mask = MASQUE })
		if mur.Hit then break end
		local sol = util.TraceLine({ start = p + HAUT * 30, endpos = p - HAUT * 40, mask = MASQUE })
		if not sol.Hit or sol.StartSolid or sol.HitNormal.z < 0.7 then break end
		l[i] = sol.HitPos
		prec = sol.HitPos
	end
	return l
end


function HS.SortieRessort(t)
	local c1, c3 = 1.4, 2.4
	t = t - 1
	return 1 + c3 * t * t * t + c1 * t * t
end

function HS.Doux(t)
	return t * t * (3 - 2 * t)
end

