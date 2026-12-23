-- oink.industries
-- lua source: addons/kvn_gangs/lua/entities/kvn_casse_trappe/cl_init.lua


include("shared.lua")

local function C() return KvnGangs.Scn.Client.planque end

function ENT:Initialize()
	self:Collisions()
	KvnGangs.Scn.Inscrire(self)
end

function ENT:Think()
	local c = C()
	if c then c.PenserTrappe(self) end
end

function ENT:Draw()
	local c = C()
	if c then c.DessinerTrappe(self) end
end

function ENT:InviteCasse(tr, etat)
	local c = C()
	if c then return c.InviteTrappe(self, tr, etat) end
end



function ENT:OnRemove(complete)
	if complete then return end
	KvnGangs.Scn.Desinscrire(self)
	KvnGangs.Scn.Nettoyer(self)
end

