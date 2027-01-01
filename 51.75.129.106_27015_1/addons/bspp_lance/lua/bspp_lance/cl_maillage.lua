-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/cl_maillage.lua
local TAILLE_SOMMET = 17
local ECHELLE = BsppLance.Config.EchelleLance

local MODELES = {
	lance = {sommets = 6433, triangles = 7029, etendue = 7.987627 * ECHELLE, morceaux = 5},
	raccord = {sommets = 4022, triangles = 3599, etendue = 3.479247 * ECHELLE, morceaux = 3},
	gros_raccord = {fichier = "raccord", sommets = 4022, triangles = 3599, etendue = 6.958494, morceaux = 3},
}

local AXE_BOUTEILLE, RAYON_BOUTEILLE = -3.2, 2.68
local EPAULE = -1.9
local ALLONGE, ELARGI = 1.38, 0.3

local function FormeEau(pos)
	local fondu = math.Clamp((EPAULE + 1.1 - pos.z) / 1.6, 0, 1)
	fondu = fondu * fondu * (3 - 2 * fondu)

	local x, y = pos.x - AXE_BOUTEILLE, pos.y
	local rayon = math.max(math.sqrt(x * x + y * y), 0.0001)
	local coef = 1 + ELARGI * fondu * math.min(1, RAYON_BOUTEILLE / rayon)

	pos.x, pos.y = AXE_BOUTEILLE + x * coef, y * coef
	if pos.z < EPAULE then pos.z = EPAULE + (pos.z - EPAULE) * ALLONGE end
end

local CORPS = {fichier = "extincteur", sommets = 5808, triangles = 7165, etendue = 16.016994, morceaux = 5}
local TUYAU = {fichier = "extincteur_tuyau", sommets = 692, triangles = 942, etendue = 15.447644, morceaux = 1}

MODELES.extincteur_poudre = table.Merge({matiere = "extincteur"}, CORPS)
MODELES.extincteur_poudre_tuyau = table.Merge({matiere = "extincteur"}, TUYAU)
MODELES.extincteur_eau = table.Merge({matiere = "extincteur_eau", deformer = FormeEau}, CORPS)
MODELES.extincteur_eau_tuyau = table.Merge({matiere = "extincteur_eau", deformer = FormeEau}, TUYAU)
MODELES.extincteur_buse = {
	matiere = "extincteur", sommets = 505, triangles = 590, etendue = 4.465651 * 1.4, morceaux = 1,
}

local OBJETS = {
	lance = {
		arriere = -10.7 * ECHELLE,
		avant = 7.9 * ECHELLE,
		pieces = {
			{modele = "lance", avance = 0},
			{modele = "raccord", avance = -10.7 * ECHELLE},
		},
	},
	alimentation = {
		arriere = -3.5,
		avant = 3.5,
		pieces = {{modele = "gros_raccord", avance = -3.5}},
	},
}

BsppLance.OBJETS = OBJETS
BsppLance.ECHELLE_RACCORD = {[false] = ECHELLE, [true] = 2}
BsppLance.LONGUEUR_RACCORD = 3.48
BsppLance.PORTEE_RACCORD = 3.05
BsppLance.ENCASTREMENT = 2.4

local function Signe(octet)
	return octet / 255 * 2 - 1
end

local function LireSommet(donnees, debut, etendue)
	local xa, xb, ya, yb, za, zb, ua, ub, va, vb, nx, ny, nz, tx, ty, tz, sens =
		string.byte(donnees, debut, debut + TAILLE_SOMMET - 1)

	local function Coordonnee(bas, haut)
		return ((bas + haut * 256) / 65535 * 2 - 1) * etendue
	end

	return {
		pos = Vector(Coordonnee(xa, xb), Coordonnee(ya, yb), Coordonnee(za, zb)),
		normal = Vector(Signe(nx), Signe(ny), Signe(nz)),
		u = (ua + ub * 256) / 65535,
		v = (va + vb * 256) / 65535,
		userdata = {Signe(tx), Signe(ty), Signe(tz), sens == 1 and 1 or -1},
		color = color_white,
	}
end

local function LireTriangles(nom, infos)
	local morceaux = {}

	for i = 1, infos.morceaux do
		morceaux[i] = include("bspp_lance/modeles/" .. (infos.fichier or nom) .. "_" .. i .. ".lua")
	end

	local donnees = util.Base64Decode(table.concat(morceaux))
	local sommets, triangles = {}, {}

	for i = 0, infos.sommets - 1 do
		sommets[i] = LireSommet(donnees, i * TAILLE_SOMMET + 1, infos.etendue)
		if infos.deformer then infos.deformer(sommets[i].pos) end
	end

	local debut = infos.sommets * TAILLE_SOMMET

	for i = 0, infos.triangles * 3 - 1 do
		local bas, haut = string.byte(donnees, debut + i * 2 + 1, debut + i * 2 + 2)
		triangles[i + 1] = sommets[bas + haut * 256]
	end

	return triangles
end

BsppLance.LireTrianglesModele = function(nom) return LireTriangles(nom, MODELES[nom]) end

local charges = {}

local function Charger(nom)
	if charges[nom] then return charges[nom] end

	local matiere = Material("bspp_lance/modele_" .. (MODELES[nom].matiere or MODELES[nom].fichier or nom))
	local maillage = Mesh(matiere)
	maillage:BuildFromTriangles(LireTriangles(nom, MODELES[nom]))
	charges[nom] = {Mesh = maillage, Material = matiere}

	return charges[nom]
end

BsppLance.ChargerModele = Charger

hook.Add("InitPostEntity", "bspp/lance/charger-modeles", function()
	local delai = 2

	for nom in pairs(MODELES) do
		timer.Simple(delai, function() Charger(nom) end)
		delai = delai + 0.6
	end
end)

local porteurs = {}

hook.Add("Think", "bspp/lance/preparer-rendu", function()
	for nom in pairs(MODELES) do
		if charges[nom] and not IsValid(porteurs[nom]) then
			local porteur = ents.CreateClientside("bspp_lance_rendu")
			porteur:SetModele(nom)
			porteur:Spawn()
			porteurs[nom] = porteur
		end
	end
end)

function BsppLance.DessinerModele(nom, pos, ang)
	local porteur = porteurs[nom]

	if not IsValid(porteur) then
		Charger(nom)

		return
	end

	porteur:Placer(pos, ang)
	porteur:DrawModel()
end

function BsppLance.DessinerObjet(nom, pos, ang)
	local avant = ang:Forward()

	for _, piece in ipairs(OBJETS[nom].pieces) do
		BsppLance.DessinerModele(piece.modele, pos + avant * piece.avance, ang)
	end
end

function BsppLance.DessinerRaccord(pos, direction, alimentation)
	BsppLance.DessinerModele(alimentation and "gros_raccord" or "raccord", pos, direction:Angle())
end

function BsppLance.RenduInutile(ciel3d)
	if ciel3d then return true end

	local cible = render.GetRenderTarget()

	return cible ~= nil and string.StartWith(string.lower(cible:GetName()), "_rt_water")
end
local GAMMA = 1 / 2.2
local LUMIERE_MIN = 0.045
local HAUT = Vector(0, 0, 1)

function BsppLance.Eclairage(pos)
	local lumiere = render.GetLightColor(pos) + render.ComputeDynamicLighting(pos, HAUT)

	return math.Clamp(lumiere.x, LUMIERE_MIN, 1) ^ GAMMA,
		math.Clamp(lumiere.y, LUMIERE_MIN, 1) ^ GAMMA,
		math.Clamp(lumiere.z, LUMIERE_MIN, 1) ^ GAMMA
end

