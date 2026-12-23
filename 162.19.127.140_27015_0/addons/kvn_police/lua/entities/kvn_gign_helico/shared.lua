-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_gign_helico/shared.lua




ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Hélicoptère de la gendarmerie"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.Modele = "models/kaven/helico/ec135.mdl"
ENT.ModeleRotor = "models/kaven/helico/ec135_r.mdl"
ENT.ModeleRotorQueue = "models/kaven/helico/ec135_tr.mdl"


ENT.PosRotor = Vector(5.324, 0, 62.62)
ENT.PosDisque = Vector(5.324, 0, 66.6)
ENT.PosRotorQueue = Vector(-248.838, -3.426, 18.946)
ENT.RayonRotor = 225
ENT.PosProjecteur = Vector(95, -38, -42)
ENT.Feux = {
	{ pos = Vector(-195, 54, 16), couleur = Color(255, 40, 30), taille = 26, fixe = true },
	{ pos = Vector(-195, -54, 16), couleur = Color(40, 255, 90), taille = 26, fixe = true },
	{ pos = Vector(-297, 0, 42), couleur = Color(255, 255, 255), taille = 22, fixe = true },
	{ pos = Vector(-288, 2, 90), couleur = Color(255, 30, 20), taille = 70, eclat = 0 },
	{ pos = Vector(-10, 0, -38), couleur = Color(255, 30, 20), taille = 70, eclat = 0.5 },
	{ pos = Vector(-195, 54, 24), couleur = Color(255, 255, 255), taille = 90, eclat = 0.25, flash = true },
	{ pos = Vector(-195, -54, 24), couleur = Color(255, 255, 255), taille = 90, eclat = 0.25, flash = true },
}

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Cible")
	self:NetworkVar("Vector", 0, "Point")
	self:NetworkVar("Bool", 0, "Projecteur")
	self:NetworkVar("Int", 0, "Etat")
	self:NetworkVar("Float", 0, "Naissance")
	self:NetworkVar("Float", 1, "Fin")
end


function ENT:Opacite()
	local t = CurTime()
	local a = math.Clamp((t - (self:GetNaissance() or 0)) / 2, 0, 1)
	local fin = self:GetFin() or 0
	if fin > 0 then a = math.min(a, math.Clamp((fin - t) / 2, 0, 1)) end
	return a
end


function ENT:PositionSuivie()
	local c = self:GetCible()
	if IsValid(c) then return c:GetPos() + Vector(0, 0, 36) end
	local p = self:GetPoint()
	if p and (p.x ~= 0 or p.y ~= 0 or p.z ~= 0) then return p end
end

