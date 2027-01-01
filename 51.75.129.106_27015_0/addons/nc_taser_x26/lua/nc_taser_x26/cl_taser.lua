-- oink.industries
-- lua source: addons/nc_taser_x26/lua/nc_taser_x26/cl_taser.lua
local CONFIG = NcTaser.Config
local IMPULSIONS_PAR_SECONDE = 19

-- Armes présentes côté client (ajoutées dans SWEP:Initialize)
NcTaser.Armes = NcTaser.Armes or {}

local MAT_FIL = Material("cable/cable2")
local MAT_ARC = Material("cable/blue_elec")
local MAT_LUEUR = Material("sprites/light_glow02_add")
local COULEUR_SONDE = Color(40, 40, 45)
local COULEUR_POINTE = Color(200, 200, 205)
local COULEUR_COEUR_LASER = Color(255, 220, 220)
local COULEUR_COEUR_VERT = Color(220, 255, 220)
local COULEUR_NEUTRALISE = Color(255, 255, 255, 220)
local SEGMENTS_FIL = 16
local AFFAISSEMENT_FIL = 0.04
local LARGEUR_FIL = 0.12
local LONGUEUR_SONDE = 1.1
local LONGUEUR_POINTE = 0.35
local LASER_PORTEE = 4096
local ECART_FILS = 0.25
local BOUCHE_VUE = Vector(23, -14.4, -7.9)
local DISTANCE_RENDU_CARRE = 3000 ^ 2
local DESCENTE_LASER = 0.8
local TAILLE_LUEUR_LAMPE = 10
local SEGMENTS_ARC = 6
local ECART_ARC = 0.35

surface.CreateFont("NcTaser.Ecran", {font = "Courier New", size = 88, weight = 900})
surface.CreateFont("NcTaser.Hud", {font = "Roboto", size = 20, weight = 600})
surface.CreateFont("NcTaser.Neutralise", {font = "Roboto", size = 34, weight = 800})

-- Haut, bas (sorties des sondes) et bouche de l'arme dans le monde
local function pointsArme(arme, ply)
	local vue = arme.NcVue
	local premierePersonne = ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()
	if premierePersonne and vue and FrameNumber() - vue.image <= 2 then return vue.haut, vue.bas, vue.bouche end

	local haut = ply:EyeAngles():Up() * ECART_FILS
	if premierePersonne then
		-- Viewmodel pas encore dessiné : avant du taser tel qu'il apparaît à l'écran
		local bouche = LocalToWorld(BOUCHE_VUE, angle_zero, EyePos(), EyeAngles())
		return bouche + haut, bouche - haut, bouche
	end
	local att = arme:GetAttachment(arme:LookupAttachment("attachment_muzzle"))
	local bouche = att and att.Pos or ply:GetShootPos()

	return bouche + haut, bouche - haut, bouche
end

local function dessinerLaser(ply)
	local oeil = ply:EyePos()
	local tr = util.TraceLine({
		start = oeil,
		endpos = oeil + ply:GetAimVector() * LASER_PORTEE,
		filter = ply,
		mask = MASK_SHOT,
	})
	if not tr.Hit or tr.HitSky then return end
	local pos = tr.HitPos + tr.HitNormal * 0.3
	local taille = CONFIG.Laser.Taille
	render.SetMaterial(MAT_LUEUR)
	render.DrawSprite(pos, taille * 2, taille * 2, CONFIG.Laser.Couleur)
	render.DrawSprite(pos, taille * 0.5, taille * 0.5, COULEUR_COEUR_LASER)
end

-- Même trajet que la sonde du bas au tir ; rien hors de portée de la cartouche
local function dessinerPointSondeBas(ply)
	local ang = ply:EyeAngles()
	ang.p = math.min(ang.p + CONFIG.AngleSondeBas, 89)
	local oeil = ply:EyePos()
	local tr = util.TraceLine({
		start = oeil,
		endpos = oeil + ang:Forward() * CONFIG.Portee,
		filter = ply,
		mask = MASK_SHOT,
	})
	if not tr.Hit or tr.HitSky then return end
	local pos = tr.HitPos + tr.HitNormal * 0.3
	local taille = CONFIG.Laser.Taille
	render.SetMaterial(MAT_LUEUR)
	render.DrawSprite(pos, taille * 1.6, taille * 1.6, CONFIG.Laser.CouleurSondeBas)
	render.DrawSprite(pos, taille * 0.4, taille * 0.4, COULEUR_COEUR_VERT)
end

local function dessinerFil(depart, bout, tendu)
	local distance = depart:Distance(bout)
	local affaissement = distance * AFFAISSEMENT_FIL * tendu
	render.SetMaterial(MAT_FIL)
	render.StartBeam(SEGMENTS_FIL + 1)
	for i = 0, SEGMENTS_FIL do
		local t = i / SEGMENTS_FIL
		local p = LerpVector(t, depart, bout)
		p.z = p.z - affaissement * 4 * t * (1 - t)
		render.AddBeam(p, LARGEUR_FIL, t * distance / 16, CONFIG.CouleurFil)
	end
	render.EndBeam()
end

local function dessinerSonde(pointe, direction)
	local base = pointe - direction * LONGUEUR_POINTE
	render.SetColorMaterial()
	render.DrawBeam(pointe - direction * LONGUEUR_SONDE, base, 0.3, 0, 1, COULEUR_SONDE)
	render.DrawBeam(base, pointe, 0.08, 0, 1, COULEUR_POINTE)
end

local function dessinerFils(arme, departs)
	local sondes = {
		{arme:GetEntHaut(), arme:GetOsHaut(), arme:GetPosHaut()},
		{arme:GetEntBas(), arme:GetOsBas(), arme:GetPosBas()},
	}
	local ecoule = CurTime() - arme:GetTirTemps()
	for i, sonde in ipairs(sondes) do
		local cible = NcTaser.PositionSonde(sonde[1], sonde[2], sonde[3])
		if not cible then continue end
		local depart = departs[i]
		local distance = math.max(depart:Distance(cible), 1)
		local progression = math.min(ecoule * CONFIG.VitesseSonde / distance, 1)
		local bout = LerpVector(progression, depart, cible)
		dessinerFil(depart, bout, progression)
		dessinerSonde(bout, (cible - depart):GetNormalized())
	end
end

function NcTaser.DessinerArc(a, b)
	render.SetMaterial(MAT_ARC)
	render.StartBeam(SEGMENTS_ARC + 1)
	for i = 0, SEGMENTS_ARC do
		local t = i / SEGMENTS_ARC
		local ecart = (i == 0 or i == SEGMENTS_ARC) and 0 or ECART_ARC
		render.AddBeam(LerpVector(t, a, b) + VectorRand() * ecart, 0.15, t, color_white)
	end
	render.EndBeam()
end

local function eclairArc(arme, pos)
	local lumiere = DynamicLight(arme:EntIndex())
	if not lumiere then return end
	lumiere.pos = pos
	lumiere.r, lumiere.g, lumiere.b = 120, 160, 255
	lumiere.brightness = math.Rand(1, 3)
	lumiere.decay = 2000
	lumiere.size = 90
	lumiere.dietime = CurTime() + 0.05
end

local departsFils = {}

-- Arme tenue, hors de portée réseau (dormante) ou trop loin pour être vue : rien à calculer
local function porteurVisible(arme)
	if arme:IsDormant() then return end
	local ply = arme:GetOwner()
	if not IsValid(ply) or ply:GetActiveWeapon() ~= arme or NcTaser.EstNeutralise(ply) then return end
	if ply ~= LocalPlayer() and ply:GetPos():DistToSqr(EyePos()) > DISTANCE_RENDU_CARRE then return end

	return ply
end

local function dessinerArme(arme)
	local ply = porteurVisible(arme)
	if not ply then return end
	local haut, bas, bouche = pointsArme(arme, ply)
	if arme:GetArme() then
		dessinerLaser(ply)
		if ply == LocalPlayer() and not arme:GetFils() then dessinerPointSondeBas(ply) end
		if arme:GetLampe() and ply ~= LocalPlayer() then
			render.SetMaterial(MAT_LUEUR)
			render.DrawSprite(bouche - ply:EyeAngles():Up() * DESCENTE_LASER, TAILLE_LUEUR_LAMPE,
				TAILLE_LUEUR_LAMPE, CONFIG.Lampe.Couleur)
		end
	end
	if arme:GetFils() then
		departsFils[1], departsFils[2] = haut, bas
		dessinerFils(arme, departsFils)
	end
	if arme:GetArcAVide() and arme:EnCycle() then
		-- En 1re personne l'arc est dessiné avec le viewmodel (sinon caché derrière lui)
		if ply ~= LocalPlayer() or ply:ShouldDrawLocalPlayer() then NcTaser.DessinerArc(haut, bas) end
		eclairArc(arme, bouche)
	end
end

hook.Add("PostDrawTranslucentRenderables", "nc/taser-x26/fils-laser", function(_, ciel)
	if ciel then return end
	for arme in pairs(NcTaser.Armes) do
		if IsValid(arme) then dessinerArme(arme) end
	end
end)

local function majLampe(arme)
	local ply = porteurVisible(arme)
	if not ply or not arme:GetArme() or not arme:GetLampe() then
		arme:EteindreLampe()
		return
	end
	local lampe = arme.NcLampe
	if not IsValid(lampe) then
		lampe = ProjectedTexture()
		lampe:SetTexture("effects/flashlight001")
		lampe:SetFarZ(CONFIG.Lampe.Distance)
		lampe:SetFOV(CONFIG.Lampe.Angle)
		lampe:SetBrightness(CONFIG.Lampe.Luminosite)
		lampe:SetColor(CONFIG.Lampe.Couleur)
		-- Ombres (coûteuses) seulement pour sa propre lampe
		lampe:SetEnableShadows(ply == LocalPlayer())
		arme.NcLampe = lampe
	end
	local _, _, bouche = pointsArme(arme, ply)
	lampe:SetPos(bouche - ply:EyeAngles():Up() * DESCENTE_LASER)
	lampe:SetAngles(ply:EyeAngles())
	lampe:Update()
end

hook.Add("PreRender", "nc/taser-x26/lampe-led", function()
	for arme in pairs(NcTaser.Armes) do
		if IsValid(arme) then
			majLampe(arme)
		else
			NcTaser.Armes[arme] = nil
		end
	end
end)

-- Vue du joueur neutralisé : les yeux de son corps au sol
hook.Add("CalcView", "nc/taser-x26/vue-neutralise", function(ply, _, _, fov)
	if not NcTaser.EstNeutralise(ply) then return end
	local ragdoll = ply:GetNWEntity("nc_taser_ragdoll")
	if not IsValid(ragdoll) then return end
	local att = ragdoll:GetAttachment(ragdoll:LookupAttachment("eyes"))
	if not att then return end
	if not ragdoll.NcTeteCachee then
		local tete = ragdoll:LookupBone("ValveBiped.Bip01_Head1")
		if tete then ragdoll:ManipulateBoneScale(tete, vector_origin) end
		ragdoll.NcTeteCachee = true
	end

	return {origin = att.Pos, angles = att.Ang, fov = fov, drawviewer = false}
end)

hook.Add("PreDrawViewModel", "nc/taser-x26/vue-neutralise", function(_, ply)
	if IsValid(ply) and NcTaser.EstNeutralise(ply) then return true end
end)

local modifCouleur = {
	["$pp_colour_addr"] = 0,
	["$pp_colour_addg"] = 0,
	["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0,
	["$pp_colour_contrast"] = 1,
	["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0,
	["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0,
}

hook.Add("RenderScreenspaceEffects", "nc/taser-x26/effets", function()
	local ply = LocalPlayer()
	local maintenant = CurTime()
	local enCycle = NcTaser.EstNeutralise(ply) and maintenant < ply:GetNWFloat("nc_taser_cycle", 0)
	local douleur = ply:GetNWFloat("nc_taser_douleur", 0) > maintenant
	if not enCycle and not douleur and not NcTaser.EstNeutralise(ply) then return end

	local impulsion = (maintenant * IMPULSIONS_PAR_SECONDE) % 1 < 0.35
	local actif = enCycle or douleur
	modifCouleur["$pp_colour_brightness"] = actif and impulsion and 0.12 or 0
	modifCouleur["$pp_colour_addb"] = actif and impulsion and 0.06 or 0
	modifCouleur["$pp_colour_contrast"] = actif and 1.25 or 1.05
	modifCouleur["$pp_colour_colour"] = actif and 0.35 or 0.7
	DrawColorModify(modifCouleur)
	DrawMotionBlur(0.2, actif and 0.9 or 0.5, 0.01)
end)

local prochaineSecousse = 0
hook.Add("Think", "nc/taser-x26/secousses", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local maintenant = CurTime()
	if maintenant < prochaineSecousse then return end
	local enCycle = NcTaser.EstNeutralise(ply) and maintenant < ply:GetNWFloat("nc_taser_cycle", 0)
	if not enCycle and ply:GetNWFloat("nc_taser_douleur", 0) <= maintenant then return end
	prochaineSecousse = maintenant + 0.1
	util.ScreenShake(EyePos(), enCycle and 3 or 1.5, IMPULSIONS_PAR_SECONDE, 0.15, 64)
end)

hook.Add("HUDPaint", "nc/taser-x26/neutralise", function()
	local ply = LocalPlayer()
	if not NcTaser.EstNeutralise(ply) then return end
	local texte = CurTime() < ply:GetNWFloat("nc_taser_cycle", 0) and "NEUTRALISÉ PAR TASER" or "Vous vous relevez..."
	draw.SimpleText(texte, "NcTaser.Neutralise", ScrW() * 0.5, ScrH() * 0.15, COULEUR_NEUTRALISE, TEXT_ALIGN_CENTER)
end)

local function couleurRagdoll(ragdoll)
	local couleur = ragdoll:GetNWVector("nc_taser_couleur", false)
	if couleur then return couleur end
end

hook.Add("OnEntityCreated", "nc/taser-x26/couleur-ragdoll", function(ent)
	if ent:GetClass() == "prop_ragdoll" then ent.GetPlayerColor = couleurRagdoll end
end)

