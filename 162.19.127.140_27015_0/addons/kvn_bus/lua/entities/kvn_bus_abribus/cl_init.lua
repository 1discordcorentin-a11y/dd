-- oink.industries
-- lua source: addons/kvn_bus/lua/entities/kvn_bus_abribus/cl_init.lua
include("shared.lua")








local C = KvnBus.Config
local CA = C.Abribus
local VERT, VERT_CLAIR = C.Couleurs.vert, C.Couleurs.vertClair
local ENCRE = Color(15, 42, 51, 255)
local ENCRE_PROFOND = Color(7, 17, 27, 255)
local CRAIE = Color(244, 247, 243, 255)
local CRAIE66 = Color(244, 247, 243, 168)

local polices = false
local function preparer()
	if polices then return end
	polices = true
	surface.CreateFont("KvnBus.AbriNom", { font = "Kaven Texte Gras", size = 96, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnBus.AbriPetit", { font = "Kaven Texte Fort", size = 40, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnBus.AbriBus", { font = "Kaven Titre", size = 52, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnBus.BandeauNom", { font = "Kaven Texte Gras", size = 128, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnBus.BandeauBus", { font = "Kaven Titre", size = 104, weight = 400, antialias = true, extended = true })
end


local affiches = {}
local function matiereAffiche(id)
	local m = affiches[id]
	if m ~= nil then return m end
	local img = Material(string.format(CA.affiche, id), "smooth mips")
	if img:IsError() then affiches[id] = false return false end
	m = CreateMaterial("kvn_bus_affiche_" .. id, "UnlitGeneric", { ["$basetexture"] = "models/kaven/bus/teintes/blanc", ["$model"] = "1" })
	m:SetTexture("$basetexture", img:GetTexture("$basetexture"))

	m:SetVector("$color", Vector(0.86, 0.86, 0.86))
	affiches[id] = m
	return m
end

function ENT:Initialize()
	self:SetRenderBounds(Vector(-60, -110, -10), Vector(60, 110, 200))
end

function ENT:NomArret()
	local R = KvnBus.Reseau()
	local a = R and R.arrets[self:GetArret()]
	return a and a.nom or "Arrêt"
end

function ENT:EstMonProchain()
	local cible = KvnBus.CibleCourante and KvnBus.CibleCourante()
	return cible ~= nil and cible.indice == self:GetArret()
end








local DECOUPE = CreateMaterial("kvn_bus_decoupe", "VertexLitGeneric", { ["$basetexture"] = "models/kaven/bus/teintes/verre",
	["$alphatest"] = "1", ["$alphatestreference"] = "0.9", ["$model"] = "1" })
local VERRE = CreateMaterial("kvn_bus_verre_plein", "VertexLitGeneric", { ["$basetexture"] = "models/kaven/bus/teintes/verre",
	["$envmap"] = "env_cubemap", ["$envmaptint"] = "[0.30 0.33 0.35]", ["$nocull"] = "1", ["$model"] = "1" })

function ENT:Indices()
	if self.kvnIndices then return self.kvnIndices end
	local t = {}
	for i, m in ipairs(self:GetMaterials() or {}) do
		if string.find(m, "affiche", 1, true) then t.affiche = i - 1
		elseif string.find(m, "verre", 1, true) then t.verre = i - 1
		else t.corps = t.corps or (i - 1) end
	end
	self.kvnIndices = t
	return t
end

function ENT:Draw()
	if self:GetModel() ~= CA.modele then self:DrawModel() return end
	local I = self:Indices()
	local R = KvnBus.Reseau()
	local a = R and R.arrets[self:GetArret()]
	local mat = I.affiche and a and matiereAffiche(a.id)
	if mat then render.MaterialOverrideByIndex(I.affiche, mat) end
	if I.verre then render.MaterialOverrideByIndex(I.verre, DECOUPE) end
	self:DrawModel()
	render.MaterialOverrideByIndex()
end

function ENT:DessinerVerre()
	local I = self:Indices()
	if not I.verre then return end
	if I.corps then render.MaterialOverrideByIndex(I.corps, DECOUPE) end
	if I.affiche then render.MaterialOverrideByIndex(I.affiche, DECOUPE) end
	render.MaterialOverrideByIndex(I.verre, VERRE)
	render.SetBlend(0.5)
	self:DrawModel()
	render.SetBlend(1)
	render.MaterialOverrideByIndex()
end

local function plaque(nom, w, h, prochain)
	draw.RoundedBox(18, -w / 2, -h / 2, w, h, ENCRE_PROFOND)
	draw.RoundedBox(16, -w / 2 + 4, -h / 2 + 4, w - 8, h - 8, ENCRE)
	draw.RoundedBoxEx(16, -w / 2 + 4, -h / 2 + 4, w - 8, 78, VERT, true, true, false, false)
	draw.SimpleText("BUS", "KvnBus.AbriBus", -w / 2 + 34, -h / 2 + 43, ENCRE_PROFOND, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("Réseau KAVEN", "KvnBus.AbriPetit", w / 2 - 30, -h / 2 + 43, ENCRE_PROFOND, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText(nom, "KvnBus.AbriNom", 0, 30, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(prochain and "Prochain arrêt de ta ligne" or "Arrêt de bus", "KvnBus.AbriPetit", 0, h / 2 - 46,
		prochain and VERT_CLAIR or CRAIE66, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:DrawTranslucent()

	if self:GetModel() == CA.modele then self:DessinerVerre() end
	if EyePos():DistToSqr(self:GetPos()) > CA.distanceDessin * CA.distanceDessin then return end
	preparer()
	local nom = self:NomArret()
	local prochain = self:EstMonProchain()

	render.OverrideDepthEnable(true, false)
	self:DessinerPanneaux(nom, prochain)
	render.OverrideDepthEnable(false, false)
end

function ENT:DessinerPanneaux(nom, prochain)
	if self:GetModel() ~= CA.modele then


		local centre = self:LocalToWorld(Vector(0, 0, 128))
		local a0 = self:LocalToWorldAngles(Angle(0, 90, 90))
		local face0 = (EyePos() - centre):Dot(a0:Up()) > 0
		for _, cote in ipairs(face0 and { 180, 0 } or { 0, 180 }) do
			cam.Start3D2D(centre, self:LocalToWorldAngles(Angle(0, 90 + cote, 90)), 0.06)
			plaque(nom, 760, 340, prochain)
			cam.End3D2D()
		end
		return
	end

	local b = CA.bandeau
	local centre = self:LocalToWorld(b.pos)
	if (EyePos() - centre):Dot(self:GetForward()) <= 0 then return end
	cam.Start3D2D(centre, self:LocalToWorldAngles(b.ang), b.echelle)
	local w, h = b.w, b.h

	surface.SetDrawColor(prochain and VERT_CLAIR or VERT)
	surface.DrawRect(-w / 2, h / 2 - 22, w, 22)

	draw.RoundedBox(26, -w / 2 + 60, -h / 2 + 26, 300, h - 70, VERT)
	draw.SimpleText("BUS", "KvnBus.BandeauBus", -w / 2 + 210, -11, ENCRE_PROFOND, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(nom, "KvnBus.BandeauNom", 160, -10, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

