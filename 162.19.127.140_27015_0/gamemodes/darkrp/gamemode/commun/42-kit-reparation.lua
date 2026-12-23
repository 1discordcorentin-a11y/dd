-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/42-kit-reparation.lua






















KAVEN.KitReparation = KAVEN.KitReparation or {}
local K = KAVEN.KitReparation

K.Classe = "kvn_kit_reparation"
K.Modele = "models/props_c17/tools_wrench01a.mdl"
K.Duree = 6
K.PorteeKit = 150
K.PorteeJoueur = 220
K.VitesseMax = 60

local ENT = {}
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Kit de réparation"
ENT.Spawnable = false


function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
end

if SERVER then
	function ENT:Initialize()
		self:SetModel(K.Modele)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetUseType(SIMPLE_USE)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:Wake() end
	end

	function ENT:Use(ply)
		if not (IsValid(ply) and ply:IsPlayer()) then return end
		if K.Commencer then K.Commencer(ply, self) end
	end

	function ENT:OnRemove()
		if K.Lacher then K.Lacher(self) end
	end
end

scripted_ents.Register(ENT, K.Classe)

