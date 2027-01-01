-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/cl_tuyau.lua
local CONFIG = BsppLance.Config
local MATIERE = Material("bspp_lance/tuyau")

local SEGMENT = 36
local PAS = 1 / 40
local PAS_MAX = 3
local ITERATIONS = 10
local ITERATIONS_LOIN = 4
local DISTANCE_PRECISE = 1200 ^ 2
local GRAVITE = -700 * PAS * PAS
local AMORTI = 0.93
local FRICTION = 0.25
local ADHERENCE = 0.35
local ETIREMENT_MAX = 1.05
local BOUCLE_MAX = 8
local HAUTEUR_REPRISE = 70
local SEUIL_REPOS = 0.06
local PAS_REPOS = 25
local DISTANCE_RENDU = 4500 ^ 2
local RAYON_LANCE = 1.5
local RAYON_ALIMENTATION = 2.6

local NOEUDS_TRONCON = 8
local SUBDIVISIONS = 3
local COTES = 12
local COTES_LOIN = 6
local DISTANCE_DETAIL = 450 ^ 2
local MARGE_DOS = 330
local DUREE_LUMIERE = 0.1
local PAS_FIGER = 2

local etats = {}
local abs, floor, sqrt, max, min = math.abs, math.floor, math.sqrt, math.max, math.min

local trace = {}
local vDebut, vFin = Vector(), Vector()
local donneesTrace = {start = vDebut, endpos = vFin, output = trace, mask = MASK_SOLID_BRUSHONLY}

local function CopierNoeud(e, vers, depuis)
	for _, cle in ipairs(e.champs) do
		e[cle][vers] = e[cle][depuis]
	end
end

local function PlacerNoeud(e, i, x, y, z)
	e.x[i], e.y[i], e.z[i] = x, y, z
	e.px[i], e.py[i], e.pz[i] = x, y, z
	e.sx[i], e.sy[i], e.sz[i] = x, y, z
	e.calme[i] = 0
end

local function CreerEtat(rayon, noeudsMax)
	return {
		x = {}, y = {}, z = {},
		px = {}, py = {}, pz = {},
		sx = {}, sy = {}, sz = {},
		calme = {},
		champs = {"x", "y", "z", "px", "py", "pz", "sx", "sy", "sz", "calme"},
		n = 0, rayon = rayon, noeudsMax = noeudsMax, reste = 0, charge = 0, troncons = {}, lumieres = {},
	}
end

local function Derouler(e, depart, fin)
	local ecart = fin - depart
	local total = min(e.noeudsMax, max(2, floor(ecart:Length() / SEGMENT) + 2))

	for i = 1, total do
		local pos = depart + ecart * ((i - 1) / (total - 1))
		PlacerNoeud(e, i, pos.x, pos.y, pos.z)
	end

	e.n = total
end

local function Ecart(e, i, j)
	local dx, dy, dz = e.x[j] - e.x[i], e.y[j] - e.y[i], e.z[j] - e.z[i]

	return sqrt(dx * dx + dy * dy + dz * dz)
end

local function SousLePorteur(e, i)
	local n = e.n
	local dx, dy = e.x[n] - e.x[i], e.y[n] - e.y[i]
	local proche = dx * dx + dy * dy < (SEGMENT * 0.7) ^ 2

	return proche and abs(e.z[n] - e.z[i]) < HAUTEUR_REPRISE
end

local function AjusterLongueur(e)
	local ajouts = 0

	while e.n < e.noeudsMax and ajouts < 12 and Ecart(e, e.n - 1, e.n) > SEGMENT * ETIREMENT_MAX do
		local n = e.n
		local part = SEGMENT / Ecart(e, n - 1, n)

		CopierNoeud(e, n + 1, n)
		PlacerNoeud(
			e,
			n,
			e.x[n - 1] + (e.x[n + 1] - e.x[n - 1]) * part,
			e.y[n - 1] + (e.y[n + 1] - e.y[n - 1]) * part,
			e.z[n - 1] + (e.z[n + 1] - e.z[n - 1]) * part
		)
		e.n = n + 1
		ajouts = ajouts + 1
	end

	for i = max(2, e.n - BOUCLE_MAX), e.n - 3 do
		if SousLePorteur(e, i) then
			CopierNoeud(e, i + 1, e.n)
			e.n = i + 1

			return
		end
	end
end

local function Integrer(e)
	local x, y, z, px, py, pz = e.x, e.y, e.z, e.px, e.py, e.pz

	for i = 2, e.n - 1 do
		if e.calme[i] < PAS_REPOS then
			local vx, vy, vz = (x[i] - px[i]) * AMORTI, (y[i] - py[i]) * AMORTI, (z[i] - pz[i]) * AMORTI
			px[i], py[i], pz[i] = x[i], y[i], z[i]
			x[i], y[i], z[i] = x[i] + vx, y[i] + vy, z[i] + vz + GRAVITE
		end
	end
end

local function Contraindre(e, i, j, longueur, force, pousser)
	local x, y, z = e.x, e.y, e.z
	local dx, dy, dz = x[j] - x[i], y[j] - y[i], z[j] - z[i]
	local d = sqrt(dx * dx + dy * dy + dz * dz)
	if d < 0.01 or d < longueur ~= pousser then return end

	local fixeI, fixeJ = i == 1, j == e.n
	local k = (d - longueur) / d * force
	if not fixeI and not fixeJ then k = k * 0.5 end

	if not fixeI then x[i], y[i], z[i] = x[i] + dx * k, y[i] + dy * k, z[i] + dz * k end
	if not fixeJ then x[j], y[j], z[j] = x[j] - dx * k, y[j] - dy * k, z[j] - dz * k end
end

local MARGE_REPOS = 6

local function PremierActif(e)
	if e.charge > 0 and e.charge < 1 then return 1 end

	for i = 2, e.n - 1 do
		if e.calme[i] < PAS_REPOS then return max(1, i - MARGE_REPOS) end
	end
end

local function Resoudre(e)
	local premier = PremierActif(e)
	if not premier then return end

	local x, y, z, n = e.x, e.y, e.z, e.n

	for _ = 1, e.loin and ITERATIONS_LOIN or ITERATIONS do
		for i = n - 1, premier, -1 do
			local j = i + 1
			local dx, dy, dz = x[j] - x[i], y[j] - y[i], z[j] - z[i]
			local d2 = dx * dx + dy * dy + dz * dz

			if d2 > SEGMENT * SEGMENT then
				local k = 1 - SEGMENT / sqrt(d2)
				local fixeI, fixeJ = i == 1, j == n
				if not fixeI and not fixeJ then k = k * 0.5 end

				if not fixeI then x[i], y[i], z[i] = x[i] + dx * k, y[i] + dy * k, z[i] + dz * k end
				if not fixeJ then x[j], y[j], z[j] = x[j] - dx * k, y[j] - dy * k, z[j] - dz * k end
			end
		end
	end

	if e.charge < 0.3 then return end

	for i = premier, n - 2 do
		Contraindre(e, i, i + 2, SEGMENT * 1.75, 0.12 * e.charge, true)
	end
end
local function Percuter(e, i)
	local x, y, z, sx, sy, sz = e.x, e.y, e.z, e.sx, e.sy, e.sz

	vDebut:SetUnpacked(sx[i], sy[i], sz[i])
	vFin:SetUnpacked(x[i], y[i], z[i] - e.rayon)
	util.TraceLine(donneesTrace)

	if trace.Hit and not trace.StartSolid then
		local pos, normale = trace.HitPos, trace.HitNormal
		local ox, oy, oz = sx[i], sy[i], sz[i]

		local gx, gy, gz = x[i] - pos.x, y[i] - pos.y, z[i] - pos.z
		local enfonce = gx * normale.x + gy * normale.y + gz * normale.z
		gx, gy, gz = gx - normale.x * enfonce, gy - normale.y * enfonce, gz - normale.z * enfonce

		local lx, ly = x[i] - ox, y[i] - oy
		local colle = normale.z > 0.7 and lx * lx + ly * ly < ADHERENCE * ADHERENCE

		if colle then
			x[i], y[i], z[i] = ox, oy, pos.z + e.rayon
			e.px[i], e.py[i], e.pz[i] = ox, oy, z[i]
			sz[i] = z[i]

			return abs(z[i] - oz) > SEUIL_REPOS and 1 or 0
		end

		x[i] = pos.x + normale.x * e.rayon + gx * FRICTION
		y[i] = pos.y + normale.y * e.rayon + gy * FRICTION
		z[i] = pos.z + normale.z * e.rayon + gz * FRICTION

		e.px[i] = x[i] - (x[i] - ox) * FRICTION
		e.py[i] = y[i] - (y[i] - oy) * FRICTION
		e.pz[i] = z[i] - (z[i] - oz) * FRICTION * 0.2
	end

	local dx, dy, dz = x[i] - sx[i], y[i] - sy[i], z[i] - sz[i]
	local bouge = dx * dx + dy * dy + dz * dz
	sx[i], sy[i], sz[i] = x[i], y[i], z[i]

	return bouge
end

local function Collisions(e)
	local seuil = SEUIL_REPOS * SEUIL_REPOS

	for i = 2, e.n - 1 do
		local dx, dy, dz = e.x[i] - e.sx[i], e.y[i] - e.sy[i], e.z[i] - e.sz[i]
		local tire = dx * dx + dy * dy + dz * dz > seuil

		if e.calme[i] < PAS_REPOS or tire then
			local bouge = Percuter(e, i)
			e.calme[i] = bouge > seuil and 0 or e.calme[i] + 1
		end
	end
end

local function Avancer(e, depart, fin)
	if e.n < 2 then Derouler(e, depart, fin) end

	local n = e.n
	local bouge = Vector(e.x[n], e.y[n], e.z[n]):DistToSqr(fin) > SEUIL_REPOS
	local camionBouge = Vector(e.x[1], e.y[1], e.z[1]):DistToSqr(depart) > SEUIL_REPOS
	PlacerNoeud(e, 1, depart:Unpack())
	PlacerNoeud(e, n, fin:Unpack())
	AjusterLongueur(e)

	if bouge then
		for i = max(2, e.n - 2), e.n - 1 do
			e.calme[i] = 0
		end
	end

	if camionBouge then
		for i = 2, min(3, e.n - 1) do
			e.calme[i] = 0
		end
	end

	Integrer(e)
	Resoudre(e)
	Collisions(e)
end

local AVANT_BORNE = 6.1

local ENFONCEMENT = 1.05

function BsppLance.Enfoncement(alimentation)
	return ENFONCEMENT * BsppLance.ECHELLE_RACCORD[alimentation]
end

local HAUTEUR_HANCHE = 27

local function PosFin(tuyau)
	local alimentation = tuyau:EstAlimentation()
	local objet = BsppLance.OBJETS[alimentation and "alimentation" or "lance"]
	local arriere = objet.arriere + BsppLance.Enfoncement(alimentation)
	local bout = tuyau:GetExtremite()
	if not IsValid(bout) or bout:IsDormant() then return end

	if BsppLance.Bornes[bout] then
		local avance = AVANT_BORNE - BsppLance.Enfoncement(alimentation)

		return BsppLance.PosBorne(bout) + BsppLance.DirBorne(bout) * avance, BsppLance.DirBorne(bout)
	end

	if not bout:IsPlayer() then return bout:GetPos() + bout:GetForward() * arriere, -bout:GetForward() end

	if bout == LocalPlayer() and not bout:ShouldDrawLocalPlayer() then
		local ang = Angle(0, bout:EyeAngles().y, 0)

		return bout:GetShootPos() + ang:Right() * 8 + ang:Forward() * 4 - ang:Up() * HAUTEUR_HANCHE
	end

	local pos, ang = BsppLance.PoseEnMain(bout)

	return pos + ang:Forward() * arriere, -ang:Forward()
end

local function PosRaccord(tuyau)
	local pos, ang = tuyau:PosDepart()
	local points = tuyau:GetPompe():PointsModele()
	local alimentation = tuyau:EstAlimentation()
	local point = points and (alimentation and points.aspiration or points.sorties[tuyau:GetLigne()])
	local longueur = point and point.embout and BsppLance.PORTEE_RACCORD * 2 - BsppLance.ENCASTREMENT
		or BsppLance.LONGUEUR_RACCORD
	longueur = longueur * BsppLance.ECHELLE_RACCORD[alimentation]

	return pos + ang:Forward() * longueur, ang:Forward()
end

local function PosDebut(tuyau)
	local pos, direction = PosRaccord(tuyau)

	return pos - direction * BsppLance.Enfoncement(tuyau:EstAlimentation()), direction
end

local DISTANCE_EMBOUT = 1200 ^ 2

local FOND_RACCORD = Color(12, 13, 15)
local RAYON_FOND = 1.8
local ECHELLE_FOND = 0.05

local disque = {}

for i = 1, 24 do
	local a = math.rad(i * 15)
	disque[i] = {x = math.cos(a) * RAYON_FOND / ECHELLE_FOND, y = math.sin(a) * RAYON_FOND / ECHELLE_FOND}
end

local function DessinerFondRaccord(pos, ang, echelle)
	local plan = Angle(ang)
	plan:RotateAroundAxis(plan:Up(), 90)
	plan:RotateAroundAxis(plan:Forward(), 90)

	cam.Start3D2D(pos + ang:Forward() * 0.2, plan, ECHELLE_FOND * echelle)
		draw.NoTexture()
		surface.SetDrawColor(FOND_RACCORD)
		surface.DrawPoly(disque)
	cam.End3D2D()
end

local function DessinerEmbout(camion, point, alimentation)
	if not point or not point.embout then return end

	local pos, ang = camion:LocalToWorld(point.pos), camion:LocalToWorldAngles(point.ang)
	local echelle = BsppLance.ECHELLE_RACCORD[alimentation]

	DessinerFondRaccord(pos, ang, echelle)
	BsppLance.DessinerRaccord(pos - ang:Forward() * BsppLance.ENCASTREMENT * echelle, ang:Forward(), alimentation)
end

local function DessinerEmbouts(pompe)
	local points, camion = pompe:PointsModele(), pompe:GetParent()
	if not points or camion:IsDormant() or camion:GetPos():DistToSqr(EyePos()) > DISTANCE_EMBOUT then return end

	DessinerEmbout(camion, points.aspiration, true)

	for _, sortie in ipairs(points.sorties) do
		DessinerEmbout(camion, sortie, false)
	end
end

local function Detruire(troncon)
	if troncon.maillage then troncon.maillage:Destroy() end
	troncon.maillage = nil
end

function BsppLance.LibererTuyau(tuyau)
	local e = etats[tuyau]
	if not e then return end

	for _, troncon in pairs(e.troncons) do
		Detruire(troncon)
	end

	etats[tuyau] = nil
end

local function Spline(a, b, c, d, t)
	local t2, t3 = t * t, t * t * t

	return 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (3 * b - a - 3 * c + d) * t3)
end

local function PenteSpline(a, b, c, d, t)
	return 0.5 * ((c - a) + (4 * a - 10 * b + 8 * c - 2 * d) * t + (9 * b - 3 * a - 9 * c + 3 * d) * t * t)
end

local function Hermite(a, ta, b, tb, t)
	local t2, t3 = t * t, t * t * t

	return (2 * t3 - 3 * t2 + 1) * a + (t3 - 2 * t2 + t) * ta + (3 * t2 - 2 * t3) * b + (t3 - t2) * tb
end

local function PointSortie(e, i, j, k, direction, t)
	local portee = Ecart(e, i, j) * 0.9
	local x, y, z = e.x, e.y, e.z

	return Hermite(x[i], direction.x * portee, x[j], (x[k] - x[i]) * 0.5, t),
		Hermite(y[i], direction.y * portee, y[j], (y[k] - y[i]) * 0.5, t),
		Hermite(z[i], direction.z * portee, z[j], (z[k] - z[i]) * 0.5, t)
end

local function PointSpline(e, position)
	local n = e.n
	local i = min(floor(position), n - 1)
	local t = position - i

	if i == 1 and e.dirDebut then return PointSortie(e, 1, 2, min(n, 3), e.dirDebut, t) end
	if i == n - 1 and e.dirFin then return PointSortie(e, n, n - 1, max(1, n - 2), e.dirFin, 1 - t) end

	local a, d = max(1, i - 1), min(e.n, i + 2)

	return Spline(e.x[a], e.x[i], e.x[i + 1], e.x[d], t),
		Spline(e.y[a], e.y[i], e.y[i + 1], e.y[d], t),
		Spline(e.z[a], e.z[i], e.z[i + 1], e.z[d], t)
end

local ECART_TANGENTE = 0.04

local function Tangente(e, position)
	local n = e.n
	local i = min(floor(position), n - 1)

	if i == 1 and e.dirDebut or i == n - 1 and e.dirFin then
		local x1, y1, z1 = PointSpline(e, max(1, position - ECART_TANGENTE))
		local x2, y2, z2 = PointSpline(e, min(n, position + ECART_TANGENTE))

		return x2 - x1, y2 - y1, z2 - z1
	end

	local t = position - i
	local a, d = max(1, i - 1), min(n, i + 2)

	return PenteSpline(e.x[a], e.x[i], e.x[i + 1], e.x[d], t),
		PenteSpline(e.y[a], e.y[i], e.y[i + 1], e.y[d], t),
		PenteSpline(e.z[a], e.z[i], e.z[i + 1], e.z[d], t)
end

local COS, SIN = {}, {}

for _, cotes in ipairs({COTES, COTES_LOIN}) do
	COS[cotes], SIN[cotes] = {}, {}

	for cote = 0, cotes do
		COS[cotes][cote] = math.cos(cote / cotes * math.pi * 2)
		SIN[cotes][cote] = math.sin(cote / cotes * math.pi * 2)
	end
end

local vCentre = Vector()

local function LumiereNoeud(e, i)
	local lumiere = e.lumieres[i]
	local maintenant = CurTime()
	if lumiere and lumiere.fin >= maintenant and lumiere.fin - maintenant < 1 then return lumiere end

	if not lumiere then
		lumiere = {}
		e.lumieres[i] = lumiere
	end

	vCentre:SetUnpacked(e.x[i], e.y[i], e.z[i] + e.rayon * 2)
	lumiere.r, lumiere.g, lumiere.b = BsppLance.Eclairage(vCentre)
	lumiere.fin = maintenant + (e.lumiereVive and 0 or DUREE_LUMIERE)

	return lumiere
end

local ROND_DEBUT, ROND_FIN = 5, 26
local EVASE_DEBUT, EVASE_FIN = 1.6, 7
local RAYON_SERTI = 1.66

local function Adoucir(distance, debut, fin)
	local t = math.Clamp((fin - distance) / (fin - debut), 0, 1)

	return t * t * (3 - 2 * t)
end

local function DistanceRaccord(e, x, y, z)
	local distance = math.huge
	if e.sansRaccord then return distance end

	if e.dirDebut then
		local dx, dy, dz = x - e.x[1], y - e.y[1], z - e.z[1]
		distance = dx * dx + dy * dy + dz * dz
	end

	if e.dirFin then
		local n = e.n
		local dx, dy, dz = x - e.x[n], y - e.y[n], z - e.z[n]
		distance = min(distance, dx * dx + dy * dy + dz * dz)
	end

	return sqrt(distance) / e.echelle
end

local REPRISE_PLAT = 0.4

local function OrienterAnneau(cadre, tx, ty, tz)
	local plat = sqrt(tx * tx + ty * ty)
	local hx, hy = 0, 1
	if plat > 0.001 then hx, hy = ty / plat, -tx / plat end

	local x, y, z = hx, hy, 0

	if cadre.x then
		local d = cadre.x * tx + cadre.y * ty + cadre.z * tz
		x, y, z = cadre.x - tx * d, cadre.y - ty * d, cadre.z - tz * d
		if x * hx + y * hy < 0 then hx, hy = -hx, -hy end

		local part = REPRISE_PLAT * math.Clamp((plat - 0.3) / 0.6, 0, 1)
		x, y, z = x + (hx - x) * part, y + (hy - y) * part, z * (1 - part)
	end

	local l = max(0.001, sqrt(x * x + y * y + z * z))
	cadre.x, cadre.y, cadre.z = x / l, y / l, z / l

	return cadre.x, cadre.y, cadre.z
end

local FRONT_EAU = 2.5
local VITESSE_EAU = 0.4
local LARGEUR_VIDE, HAUTEUR_VIDE = 1.6, 0.3

local function ChargeLocale(e, position)
	if e.uniforme or e.charge <= 0 or e.charge >= 1 then return e.charge end

	local depuis = e.eauParLaFin and e.n - position or position - 1
	local t = math.Clamp((e.charge * (e.n - 1 + FRONT_EAU) - depuis) / FRONT_EAU, 0, 1)

	return t * t * (3 - 2 * t)
end

local function EcrireAnneau(s, k, e, position, cadre, cotes)
	local x, y, z = PointSpline(e, position)
	local tx, ty, tz = Tangente(e, position)
	local l = max(0.001, sqrt(tx * tx + ty * ty + tz * tz))
	tx, ty, tz = tx / l, ty / l, tz / l

	local rx, ry, rz = OrienterAnneau(cadre, tx, ty, tz)

	local ux, uy, uz = ry * tz - rz * ty, rz * tx - rx * tz, rx * ty - ry * tx

	local distance = DistanceRaccord(e, x, y, z)
	local rond = Adoucir(distance, ROND_DEBUT, ROND_FIN)

	local noeud = min(floor(position), e.n - 1)
	z = max(z, min(e.z[noeud], e.z[noeud + 1]))

	local charge = max(ChargeLocale(e, position), rond)
	local rayon = Lerp(Adoucir(distance, EVASE_DEBUT, EVASE_FIN), e.rayon, RAYON_SERTI * e.echelle)
	local largeur = rayon * Lerp(charge, LARGEUR_VIDE, 1)
	local hauteur = rayon * Lerp(charge, HAUTEUR_VIDE, 1)
	local couleur = e.couleur
	z = z - (e.rayon - min(hauteur, e.rayon)) * (1 - rond)

	local la, lc, part = LumiereNoeud(e, noeud), LumiereNoeud(e, noeud + 1), position - noeud
	local rouge = couleur.r * (la.r + (lc.r - la.r) * part)
	local vert = couleur.g * (la.g + (lc.g - la.g) * part)
	local bleu = couleur.b * (la.b + (lc.b - la.b) * part)
	local v = position * SEGMENT / 12
	local cosinus, sinus = COS[cotes], SIN[cotes]

	for cote = 0, cotes do
		local c, si = cosinus[cote], sinus[cote]
		local nx, ny = c * hauteur, si * largeur
		local ombre = 0.72 + 0.28 * uz * ny / max(0.001, sqrt(nx * nx + ny * ny))

		s[k], s[k + 1] = x + rx * c * largeur + ux * si * hauteur, y + ry * c * largeur + uy * si * hauteur
		s[k + 2] = z + rz * c * largeur + uz * si * hauteur
		s[k + 3], s[k + 4] = cote / cotes * 2, v
		s[k + 5], s[k + 6], s[k + 7] = rouge * ombre, vert * ombre, bleu * ombre
		k = k + 8
	end

	return k
end

local PRES_RACCORD = {0.02, 0.05, 0.08, 0.12, 0.17, 0.23, 0.3, 0.4, 0.52, 0.66, 0.82}

local function PositionsAnneaux(e, premier, dernier)
	local positions = {premier}

	for i = premier, dernier - 1 do
		if i == 1 and e.dirDebut then
			for _, t in ipairs(PRES_RACCORD) do
				positions[#positions + 1] = i + t
			end
		elseif i == e.n - 1 and e.dirFin then
			for j = #PRES_RACCORD, 1, -1 do
				positions[#positions + 1] = i + 1 - PRES_RACCORD[j]
			end
		else
			for s = 1, SUBDIVISIONS - 1 do
				positions[#positions + 1] = i + s / SUBDIVISIONS
			end
		end

		positions[#positions + 1] = i + 1
	end

	return positions
end

local function CalculerTroncon(e, troncon, indice, cotes)
	local premier = (indice - 1) * NOEUDS_TRONCON + 1
	local dernier = min(e.n, premier + NOEUDS_TRONCON)
	local positions = PositionsAnneaux(e, premier, dernier)
	local precedent = indice > 1 and e.troncons[indice - 1]
	local cadre = {}
	local k = 1

	if precedent and precedent.cadre then cadre.x, cadre.y, cadre.z = precedent.cadre:Unpack() end

	for _, position in ipairs(positions) do
		k = EcrireAnneau(troncon.sommets, k, e, position, cadre, cotes)
	end

	troncon.cadre = Vector(cadre.x, cadre.y, cadre.z)
	troncon.anneaux = #positions
	troncon.cotes = cotes
end

local vSommet = Vector()
local Position, Coordonnees, Teinte, Suivant = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex

local function Sommet(s, k)
	vSommet:SetUnpacked(s[k], s[k + 1], s[k + 2])
	Position(vSommet)
	Coordonnees(0, s[k + 3], s[k + 4])
	Teinte(s[k + 5], s[k + 6], s[k + 7], 255)
	Suivant()
end

local function Emettre(troncon)
	local s, cotes = troncon.sommets, troncon.cotes
	local ligne = (cotes + 1) * 8
	local dernier = troncon.anneaux - 2

	for anneau = 0, dernier do
		local bas = anneau * ligne + 1
		local haut = bas + ligne

		if anneau > 0 then Sommet(s, haut) end

		for cote = 0, cotes do
			Sommet(s, haut + cote * 8)
			Sommet(s, bas + cote * 8)
		end

		if anneau < dernier then Sommet(s, bas + cotes * 8) end
	end
end

local function NombreTriangles(troncon)
	local bandes = troncon.anneaux - 1

	return bandes * (troncon.cotes + 1) * 2 + (bandes - 1) * 2 - 2
end

local function Tracer(troncon, maillage)
	if maillage then
		mesh.Begin(maillage, MATERIAL_TRIANGLE_STRIP, NombreTriangles(troncon))
	else
		mesh.Begin(MATERIAL_TRIANGLE_STRIP, NombreTriangles(troncon))
	end

	Emettre(troncon)
	mesh.End()
end
local ECART_VISIBLE = 0.12 ^ 2
local MEME_SENS = 0.9998

local function BornesTroncon(e, indice)
	return max(1, (indice - 1) * NOEUDS_TRONCON), min(e.n, indice * NOEUDS_TRONCON + 2)
end

local function AutreSens(avant, apres)
	if avant == nil or apres == nil then return avant ~= apres end

	return avant:Dot(apres) < MEME_SENS
end

local function TronconDeplace(e, troncon, indice)
	local forme = troncon.forme
	if not forme then return true end

	local premier, dernier = BornesTroncon(e, indice)

	for i = premier, dernier do
		local k = (i - premier) * 3
		if not forme[k + 3] then return true end

		local dx, dy, dz = e.x[i] - forme[k + 1], e.y[i] - forme[k + 2], e.z[i] - forme[k + 3]
		if dx * dx + dy * dy + dz * dz > ECART_VISIBLE then return true end
	end

	if premier == 1 and AutreSens(troncon.dirDebut, e.dirDebut) then return true end

	return dernier == e.n and AutreSens(troncon.dirFin, e.dirFin)
end

local function RetenirForme(e, troncon, indice)
	local forme = troncon.forme or {}
	local premier, dernier = BornesTroncon(e, indice)

	for i = premier, dernier do
		local k = (i - premier) * 3
		forme[k + 1], forme[k + 2], forme[k + 3] = e.x[i], e.y[i], e.z[i]
	end

	troncon.forme = forme
	troncon.dirDebut, troncon.dirFin = e.dirDebut, e.dirFin
end
local function SignatureEau(e, premier, dernier)
	local debut, fin = ChargeLocale(e, premier), ChargeLocale(e, dernier)
	if debut == fin and (debut == 0 or debut == 1) then return debut end

	return 2 + floor(e.charge * 400)
end

local vMilieu = Vector()

local function MilieuTroncon(e, indice)
	local i = min(e.n, (indice - 1) * NOEUDS_TRONCON + 5)
	vMilieu:SetUnpacked(e.x[i], e.y[i], e.z[i])

	return vMilieu
end

local function PreparerTroncons(e)
	local nombre = math.ceil((e.n - 1) / NOEUDS_TRONCON)
	local oeil = EyePos()

	for indice = nombre + 1, #e.troncons do
		Detruire(e.troncons[indice])
		e.troncons[indice] = nil
	end

	for indice = 1, nombre do
		local troncon = e.troncons[indice] or {sommets = {}}
		e.troncons[indice] = troncon

		local premier = (indice - 1) * NOEUDS_TRONCON + 1
		local dernier = min(e.n, premier + NOEUDS_TRONCON)
		local signature = SignatureEau(e, premier, dernier) * 1000 + min(e.n, indice * NOEUDS_TRONCON + 2)
		local change = troncon.signature ~= signature or TronconDeplace(e, troncon, indice)

		troncon.stable = change and 0 or troncon.stable + 1
		troncon.fige = troncon.stable >= PAS_FIGER

		local proche = troncon.fige or MilieuTroncon(e, indice):DistToSqr(oeil) < DISTANCE_DETAIL
		local cotes = proche and COTES or COTES_LOIN

		if change or troncon.cotes ~= cotes then
			Detruire(troncon)
			CalculerTroncon(e, troncon, indice, cotes)
			RetenirForme(e, troncon, indice)
			troncon.signature = signature
		end
	end
end
local function DessinerTroncon(troncon)
	if troncon.fige and not troncon.maillage then
		troncon.maillage = Mesh(MATIERE)
		Tracer(troncon, troncon.maillage)
	end

	if troncon.maillage then
		troncon.maillage:Draw()
	else
		Tracer(troncon)
	end
end

local function DessinerTroncons(e)
	local oeil, regard = EyePos(), EyeVector()
	render.SetMaterial(MATIERE)

	for indice, troncon in ipairs(e.troncons) do
		if (MilieuTroncon(e, indice) - oeil):Dot(regard) > -MARGE_DOS then DessinerTroncon(troncon) end
	end
end
local segments = {}

local souples = {}

function BsppLance.DessinerSouple(points, direction, rayon, teinte)
	local e = souples[rayon] or CreerEtat(rayon, #points)
	souples[rayon] = e
	e.echelle, e.sansRaccord, e.lumiereVive = 1, true, true
	e.dirDebut = direction
	e.troncon = e.troncon or {sommets = {}}
	e.n = #points
	e.charge = 1
	e.couleur = teinte

	for i, pos in ipairs(points) do
		e.x[i], e.y[i], e.z[i] = pos.x, pos.y, pos.z
	end

	CalculerTroncon(e, e.troncon, 1, COTES)
	render.SetMaterial(MATIERE)
	Tracer(e.troncon)
end

function BsppLance.DessinerSegment(tuyau, points, direction)
	local alimentation = tuyau:EstAlimentation()
	local e = segments[alimentation] or CreerEtat(alimentation and RAYON_ALIMENTATION or RAYON_LANCE, #points)
	segments[alimentation] = e
	e.echelle = BsppLance.ECHELLE_RACCORD[alimentation]
	e.dirDebut = direction
	e.troncon = e.troncon or {sommets = {}}
	e.n = #points
	e.uniforme, e.lumiereVive = true, true

	local corde = etats[tuyau]
	e.charge = max(0.3, corde and ChargeLocale(corde, corde.n) or tuyau:SousPression() and 1 or 0)
	e.couleur = alimentation and CONFIG.CouleurAlimentation or CONFIG.CouleursLignes[tuyau:GetLigne()]

	for i, pos in ipairs(points) do
		e.x[i], e.y[i], e.z[i] = pos.x, pos.y, pos.z
	end

	CalculerTroncon(e, e.troncon, 1, COTES)
	render.SetMaterial(MATIERE)
	Tracer(e.troncon)
end

local function EtatDe(tuyau)
	local e = etats[tuyau]
	if e then return e end

	local alimentation = tuyau:EstAlimentation()
	local rayon = alimentation and RAYON_ALIMENTATION or RAYON_LANCE
	e = CreerEtat(rayon, floor(tuyau:LongueurMax() / SEGMENT))
	e.couleur = alimentation and CONFIG.CouleurAlimentation or CONFIG.CouleursLignes[tuyau:GetLigne()]
	e.echelle = BsppLance.ECHELLE_RACCORD[alimentation]
	e.eauParLaFin = alimentation
	etats[tuyau] = e

	return e
end

local function Actualiser(tuyau, dt)
	local depart, dirDebut = PosDebut(tuyau)
	local fin, dirFin = PosFin(tuyau)
	if not fin then return end

	local oeil = EyePos()
	local e = EtatDe(tuyau)
	local distance = min(depart:DistToSqr(oeil), fin:DistToSqr(oeil))
	e.visible = distance < DISTANCE_RENDU
	e.loin = distance > DISTANCE_PRECISE
	if not e.visible then return end

	e.charge = math.Approach(e.charge, tuyau:SousPression() and 1 or 0, dt * VITESSE_EAU)
	e.ancre = e.dernierDepart ~= nil and e.dernierDepart:DistToSqr(depart) > 0.01
	e.dernierDepart = depart
	e.dirDebut, e.dirFin = dirDebut, dirFin
	e.reste = min(e.reste + dt, PAS * PAS_MAX)
	if e.reste < PAS then return end

	while e.reste >= PAS do
		Avancer(e, depart, fin)
		e.reste = e.reste - PAS
	end

	PreparerTroncons(e)
end

hook.Add("Think", "bspp/lance/simuler-tuyaux", function()
	local dt = FrameTime()
	if dt <= 0 then return end

	for tuyau in BsppLance.Iterer(BsppLance.Tuyaux) do
		if IsValid(tuyau:GetPompe()) then Actualiser(tuyau, dt) end
	end
end)

hook.Add("PostDrawOpaqueRenderables", "bspp/lance/dessiner-tuyaux", function(_, _, ciel3d)
	if BsppLance.RenduInutile(ciel3d) then return end

	for pompe in BsppLance.Iterer(BsppLance.Pompes) do
		DessinerEmbouts(pompe)
	end

	for tuyau, e in pairs(etats) do
		if not IsValid(tuyau) then
			BsppLance.LibererTuyau(tuyau)
		elseif e.visible and IsValid(tuyau:GetPompe()) then
			DessinerTroncons(e)

			local alimentation = tuyau:EstAlimentation()
			local pos, direction = PosRaccord(tuyau)
			BsppLance.DessinerRaccord(pos, -direction, alimentation)

			local bout = tuyau:GetExtremite()

			if IsValid(bout) and BsppLance.Bornes[bout] then
				local avant = BsppLance.DirBorne(bout)
				BsppLance.DessinerRaccord(BsppLance.PosBorne(bout) + avant * AVANT_BORNE, -avant, alimentation)
			end
		end
	end
end)

