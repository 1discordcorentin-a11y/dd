-- oink.industries
-- lua source: addons/kvn_mallette/lua/entities/kvn_mallette/shared.lua




ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Mallette"
ENT.Author = "Kaven RP"
ENT.Category = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.KvnMallette = true

local M = KvnMallette

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Classe")
	self:NetworkVar("String", 1, "Nom")
	self:NetworkVar("String", 2, "Format")
	self:NetworkVar("String", 3, "Famille")
	self:NetworkVar("Int", 0, "Etat")
	self:NetworkVar("Float", 0, "Depuis")
end

function ENT:Config()
	return M.Formats[self:GetFormat()] or M.Formats.longue
end


function ENT:Ouverture()
	local e, t = self:GetEtat(), CurTime() - self:GetDepuis()
	local l = M.Lenteur[self:GetFormat()] or 1
	if e == M.OUVERTE then return math.Clamp((t - M.Temps.fermoirs * l) / (M.Temps.ouverture * l), 0, 1) end
	if e == M.VIDE then return 1 end
	if e == M.REFERMEE then return 1 - math.Clamp(t / (M.Temps.fermeture * l), 0, 1) end
	return 0
end


function ENT:Prenable()
	local l = M.Lenteur[self:GetFormat()] or 1
	return self:GetEtat() == M.OUVERTE and CurTime() - self:GetDepuis() >= M.Temps.prenable * l
end


function ENT:Opacite()
	if self:GetEtat() ~= M.REFERMEE then return 1 end
	local reste = (M.Temps.disparition - M.Temps.videAvantFermer) - (CurTime() - self:GetDepuis())
	return math.Clamp(reste / M.Temps.fondu, 0, 1)
end

function ENT:ContientArme()
	return self:GetClasse() ~= "" and self:GetEtat() < M.VIDE
end

