-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/cl_mains.lua
local CONFIG = BsppLance.Config
local OS = "ValveBiped.Bip01_"
local PAUME = 3.2
local rad, tan, sqrt = math.rad, math.tan, math.sqrt

local function ObjetTenu(ply)
	local arme = IsValid(ply) and ply:GetActiveWeapon()
	if IsValid(arme) and arme.EstTuyauBsppLance then return arme.ObjetBsppLance, arme end
end

local MAIN_REPOS = Vector(14.53, -7.66, -7.82)
local VUES = {
	lance = {origine = Vector(18.1, -7, -3.7), gauche = Vector(-1.5, -0.3, 2.8)},
	alimentation = {origine = Vector(23, -6.6, -4), gauche = Vector(0, 0, 0.4)},
}

local function EstOsGauche(nom)
	return string.StartWith(nom, OS .. "L_")
end

local osParModele = {}

function BsppLance.OsDesBras(ent, nombre)
	local modele = ent:GetModel() or ""
	local liste = osParModele[modele]
	if liste and liste.nombre == nombre then return liste end

	liste = {nombre = nombre, gauche = {}, droite = {}}
	osParModele[modele] = liste

	for os = 0, nombre - 1 do
		local nom = ent:GetBoneName(os)

		if EstOsGauche(nom) then
			liste.gauche[#liste.gauche + 1] = os
		elseif string.StartWith(nom, OS .. "R_") then
			liste.droite[#liste.droite + 1] = os
		end
	end

	return liste
end

local function DeplacerBrasGauche(vm, nombre)
	local objet = ObjetTenu(LocalPlayer())
	if not objet or vm ~= LocalPlayer():GetViewModel() then return end

	local d = VUES[objet].gauche
	local ang = vm:GetAngles()
	local decalage = ang:Forward() * d.x - ang:Right() * d.y + ang:Up() * d.z

	for _, os in ipairs(BsppLance.OsDesBras(vm, nombre).gauche) do
		local m = vm:GetBoneMatrix(os)

		if m then
			m:SetTranslation(m:GetTranslation() + decalage)
			vm:SetBoneMatrix(os, m)
		end
	end
end

function BsppLance.SuivreBrasVue(vm)
	if vm.bsppLanceRappelPose then return end

	vm.bsppLanceRappelPose = true
	vm:AddCallback("BuildBonePositions", function(ent, nombre)
		DeplacerBrasGauche(ent, nombre)
		BsppLance.BrasExtincteurVue(ent, nombre)
	end)
end

local function Tremblement(arme)
	local pression = arme.EtatJetBspp and arme:EtatJetBspp() or 0
	if pression < 5 then return vector_origin end

	local force = math.Clamp(pression / 100, 0.2, 2) * 0.07
	local t = CurTime() * 38

	return Vector(math.sin(t * 1.3) * force, math.sin(t) * force, math.cos(t * 0.8) * force)
end

local COEF_VUE = 60

local QUEUE = {Vector(-5, -0.4, -1.2), Vector(-11, -1.6, -5), Vector(-17, -3, -11), Vector(-22, -4, -19)}

function BsppLance.DessinerEnMain(vm, nom)
	local joueur = LocalPlayer()
	local _, arme = ObjetTenu(joueur)
	if not arme then return end

	BsppLance.SuivreBrasVue(vm)

	local os = vm:LookupBone(OS .. "R_Hand")
	local m = os and vm:GetBoneMatrix(os)
	if not m then return end

	local base, ang = vm:GetPos(), vm:GetAngles()
	local main = WorldToLocal(m:GetTranslation(), angle_zero, base, ang)
	local origine = VUES[nom].origine + (main - MAIN_REPOS) + CONFIG.VueLance + Tremblement(arme)
	local pos = LocalToWorld(origine, angle_zero, base, ang)

	BsppLance.DessinerObjet(nom, pos, ang)

	local tuyau = arme:GetTuyau()
	if not IsValid(tuyau) then return end

	local depart = origine + Vector(BsppLance.OBJETS[nom].arriere + BsppLance.Enfoncement(nom == "alimentation"), 0, 0)
	local points = {(LocalToWorld(depart, angle_zero, base, ang))}

	for i, q in ipairs(QUEUE) do
		points[i + 1] = LocalToWorld(depart + q, angle_zero, base, ang)
	end

	BsppLance.DessinerSegment(tuyau, points, -ang:Forward())
end

function BsppLance.BuseEnVue(ply, origine, avant)
	local oeil, ang = ply:EyePos(), ply:EyeAngles()
	local o = origine or VUES.lance.origine + CONFIG.VueLance
	local k = tan(rad(ply:GetFOV() / 2)) / tan(rad(COEF_VUE / 2))
	local x = o.x + (avant or BsppLance.OBJETS.lance.avant)

	return oeil + ang:Forward() * x - ang:Right() * (o.y * k) + ang:Up() * (o.z * k), ang:Forward()
end

function BsppLance.PoseEnMain(ply)
	local ang = ply:EyeAngles()
	local os = ply:LookupBone(OS .. "R_Hand")
	local m = os and ply:GetBoneMatrix(os)
	local paume = m and m:GetTranslation() + m:GetForward() * PAUME or ply:GetShootPos() - ang:Up() * 20
	local objet = ObjetTenu(ply)
	local d = objet == "alimentation" and CONFIG.MainRaccord or CONFIG.MainLance

	return paume + ang:Forward() * d.x + ang:Right() * d.y + ang:Up() * d.z, ang
end

local function Tourner(v, axe, angle)
	local c, s = math.cos(angle), math.sin(angle)

	return v * c + axe:Cross(v) * s + axe * (axe:Dot(v) * (1 - c))
end

local function PivoterOs(ply, liste, pivot, nouveau, ancienne, voulue)
	local axe = ancienne:Cross(voulue)
	local longueur = axe:Length()
	local angle = math.atan2(longueur, ancienne:Dot(voulue))
	axe = longueur > 0.0001 and axe / longueur or Vector(0, 0, 1)

	for _, os in ipairs(liste) do
		local m = ply:GetBoneMatrix(os)

		if m then
			local a = m:GetAngles()
			a:RotateAroundAxis(axe, math.deg(angle))
			m:SetTranslation(nouveau + Tourner(m:GetTranslation() - pivot, axe, angle))
			m:SetAngles(a)
			ply:SetBoneMatrix(os, m)
		end
	end
end

local GROUPES = {
	{"UpperArm", "Bicep", "Shoulder", "Trapezius"},
	{"Forearm", "Ulna", "Wrist", "Elbow"},
	{"Hand", "Finger"},
}

local function ClasserOs(ply)
	if ply.bsppLanceOs and ply.bsppLanceOs.modele == ply:GetModel() then return ply.bsppLanceOs end

	local os = {modele = ply:GetModel(), {}, {}, {}}

	for i = 0, ply:GetBoneCount() - 1 do
		local nom = ply:GetBoneName(i)

		if EstOsGauche(nom) then
			for g, motifs in ipairs(GROUPES) do
				for _, motif in ipairs(motifs) do
					if string.find(nom, motif, 1, true) then
						table.insert(os[g], i)
						break
					end
				end
			end
		end
	end

	os.epaule = ply:LookupBone(OS .. "L_UpperArm")
	os.coude = ply:LookupBone(OS .. "L_Forearm")
	os.main = ply:LookupBone(OS .. "L_Hand")
	ply.bsppLanceOs = os

	return os
end

local POIGNET = {lance = Vector(2.8, 3, -3), alimentation = Vector(1, 4.6, -4.4)}

function BsppLance.PlierBras(ply, cible, suivre)
	local os = ClasserOs(ply)
	if not os.epaule or not os.coude or not os.main then return end

	local ms, me, mh = ply:GetBoneMatrix(os.epaule), ply:GetBoneMatrix(os.coude), ply:GetBoneMatrix(os.main)
	if not ms or not me or not mh then return end

	local s, e, h = ms:GetTranslation(), me:GetTranslation(), mh:GetTranslation()
	local l1, l2 = e:Distance(s), h:Distance(e)
	local direction = cible - s
	local d = math.Clamp(direction:Length(), math.abs(l1 - l2) + 0.1, l1 + l2 - 0.1)
	direction:Normalize()

	local a = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
	local hauteur = sqrt(math.max(0, l1 * l1 - a * a))
	local pole = e - s - Vector(0, 0, 4)
	pole = pole - direction * pole:Dot(direction)
	pole:Normalize()

	local coude = s + direction * a + pole * hauteur
	local poignet = s + direction * d

	PivoterOs(ply, os[1], s, s, (e - s):GetNormalized(), (coude - s):GetNormalized())
	PivoterOs(ply, os[2], e, coude, (h - e):GetNormalized(), (poignet - coude):GetNormalized())

	if suivre then
		PivoterOs(ply, os[3], h, poignet, (h - e):GetNormalized(), (poignet - coude):GetNormalized())
	else
		PivoterOs(ply, os[3], h, poignet, direction, direction)
	end
end

local function PlierBrasGauche(ply)
	local objet = ObjetTenu(ply)

	if not objet then
		BsppLance.BrasExtincteur(ply)

		return
	end

	local pos, ang = BsppLance.PoseEnMain(ply)
	local p = POIGNET[objet]
	BsppLance.PlierBras(ply, pos + ang:Forward() * p.x - ang:Right() * p.y + ang:Up() * p.z)
end

BsppLance.PlierBrasGauche = PlierBrasGauche

hook.Add("PrePlayerDraw", "bspp/lance/tenue", function(ply)
	if ply.bsppLanceBras or not (ObjetTenu(ply) or BsppLance.ExtincteurEnMain(ply)) then return end

	ply.bsppLanceBras = true
	ply:AddCallback("BuildBonePositions", function(ent) BsppLance.PlierBrasGauche(ent) end)
end)

