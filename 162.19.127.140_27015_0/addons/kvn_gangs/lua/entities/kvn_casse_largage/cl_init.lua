-- oink.industries
-- lua source: addons/kvn_gangs/lua/entities/kvn_casse_largage/cl_init.lua


include("shared.lua")

local function C() return KvnGangs.Scn.Client.largage end

function ENT:Initialize()
	KvnGangs.Scn.Inscrire(self)
end

function ENT:Think()


	if not self.kvnCollisions and self:Posee() and CurTime() > self:GetNW2Float("Pose", 0) + 1 then self:Collisions() end
	local c = C()
	if c then c.Penser(self) end
end

function ENT:Draw()
	local c = C()
	if c then c.Dessiner(self) else self:DrawModel() end
end

function ENT:DrawTranslucent()
	local c = C()
	if c then c.DessinerLueurs(self) end
end

function ENT:InviteCasse(tr, etat)
	local c = C()
	if c then return c.Invite(self, tr, etat) end
end



function ENT:OnRemove(complete)
	if complete then return end
	KvnGangs.Scn.Desinscrire(self)
	KvnGangs.Scn.Nettoyer(self)
end

