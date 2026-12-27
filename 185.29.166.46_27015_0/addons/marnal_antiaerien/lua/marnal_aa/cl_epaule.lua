-- oink.industries
-- lua source: addons/marnal_antiaerien/lua/marnal_aa/cl_epaule.lua
-- Tenue de l'Igla vue de l'extérieur : le tube reste posé sur l'épaule. Accroupi, la visée du jeu le fait passer à travers.
-- Les deux mains montent avec le tube et gardent leur prise. Bras calculés par la tenue de l'AT4 et du RPG-26 (marnal_tube_swap.lua).
local CLASSE = "marnal_igla"
-- Tube dans la main droite, mesuré sur igla_w.mdl : un point de l'axe et sa direction vers la bouche.
local POINT, AXE = Vector(-2.03, -0.32, -4.98), Vector(0.976, -0.02, -0.217)
-- Dessus de l'épaule droite dans Spine2, comme pour l'AT4.
local EPAULE = Vector(10.3, 2.4, -7.9)
-- Axe du tube (rayon 1,2 unité) : hauteur au-dessus de l'épaule, écart à droite de la tête, déplacement au plus.
MarnalIgla = MarnalIgla or {}
MarnalIgla.Tenue = {hauteur = 3.2, ecart = 6, maximum = 9}
local reglages = MarnalIgla.Tenue
local COUDES = Vector(0, 0, -1)

-- La radio, les soins ou un salut prennent la main gauche : on la leur laisse.
local function gauchePrise(ply)
	local radio = ParadoxMRP and ParadoxMRP.Radio

	return ply:GetNW2Bool("ParadoxMRP:RadioTx") or radio and radio.InHand and radio.InHand(ply)
end

-- Déplacement qui sort le tube de l'épaule et l'écarte de la tête. Nul debout, arme baissée ou en course.
local function ecart(ply, os, main)
	local buste, tete = ply:GetBoneMatrix(os.spine), ply:GetBoneMatrix(os.head or -1)
	if not buste or not tete then return end
	local axe = main * (POINT + AXE) - main * POINT
	local poids = math.Clamp((axe:Dot(ply:GetAimVector()) - 0.6) * 5, 0, 1)
	if poids <= 0 then return end
	local niveau = axe:Angle()
	local haut, droite = niveau:Up(), niveau:Right()
	local tube, epaule = main * POINT, buste * EPAULE
	local monte = math.max(0, reglages.hauteur - (tube - epaule):Dot(haut))
	if monte <= 0 then return end
	local cote = math.max(0, reglages.ecart - (tube - tete:GetTranslation()):Dot(droite))
	local depl = haut * monte + droite * cote * math.min(1, monte / 2)
	local long = depl:Length()

	return depl * (poids * math.min(1, reglages.maximum / long))
end

local function monter(ply, main, bras, depl)
	return MARNAL_TUBE.Bras.reach(ply, bras, main:GetTranslation() + depl, COUDES, 0, nil, 0, 0, nil, main, 1)
end

local function tenir(ply)
	if ply.iglaCalcul then return end
	local arme = ply:GetActiveWeapon()
	if not IsValid(arme) or arme:GetClass() ~= CLASSE or ply:InVehicle() or not ply:Alive() then return end
	local outils = MARNAL_TUBE and MARNAL_TUBE.Bras
	-- Évite qu'un calcul d'os en relance un autre.
	ply.iglaCalcul = true
	local os = outils and outils.rig(ply)
	local pret = os and outils.ready(ply, os)
	local droite = pret and ply:GetBoneMatrix(os.R.hand)
	local depl = droite and ecart(ply, os, droite)
	if depl then
		local avant = droite:GetTranslation()
		local gauche = ply:GetBoneMatrix(os.L.hand)
		-- Le tube suit la main droite : la gauche fait le même chemin qu'elle.
		local atteint = monter(ply, droite, os.R, depl)
		if atteint and not gauchePrise(ply) then monter(ply, gauche, os.L, atteint - avant) end
	end

	ply.iglaCalcul = nil
end

hook.Add("UpdateAnimation", "MarnalIgla:Epaule", function(ply)
	if ply.iglaEpaule then return end
	local arme = ply:GetActiveWeapon()
	if not IsValid(arme) or arme:GetClass() ~= CLASSE then return end
	ply.iglaEpaule = ply:AddCallback("BuildBonePositions", tenir)
end)

