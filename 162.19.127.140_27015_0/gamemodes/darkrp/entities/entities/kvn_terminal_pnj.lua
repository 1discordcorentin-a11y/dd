-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/kvn_terminal_pnj.lua




AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "PNJ du Terminal"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

if SERVER then
	function ENT:Initialize()
		local T = KAVEN and KAVEN.Terminal
		local genre = self:GetNW2String("genre")
		if not (T and T.Pnj and T.Pnj[genre]) then
			self:Remove()
			return
		end
		self:SetModel(T.ModelePnj(genre))
		local mn, mx = T.PnjBoite[1], T.PnjBoite[2]
		self:PhysicsInitBox(mn, mx)
		self:SetCollisionBounds(mn, mx)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)

		self:EnableCustomCollisions(true)
		self:SetUseType(SIMPLE_USE)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then
			phys:EnableMotion(false)
			phys:Sleep()
		end
	end

	function ENT:Use(activator)
		local T = KAVEN and KAVEN.Terminal
		if T and IsValid(activator) and activator:IsPlayer() then T.UtiliserPnj(self, activator) end
	end

	function ENT:OnTakeDamage() end
	function ENT:CanTool() return false end
	function ENT:UpdateTransmitState() return TRANSMIT_PVS end
else
	function ENT:Draw()
		local T = KAVEN and KAVEN.Terminal
		if T and T.DessinerPnj then T.DessinerPnj(self) else self:DrawModel() end
	end

	function ENT:OnRemove()
		local T = KAVEN and KAVEN.Terminal
		if T and T.RetirerPnj then T.RetirerPnj(self) end
	end
end

