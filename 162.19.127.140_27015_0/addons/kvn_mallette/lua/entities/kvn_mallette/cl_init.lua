-- oink.industries
-- lua source: addons/kvn_mallette/lua/entities/kvn_mallette/cl_init.lua
include("shared.lua")

local M = KvnMallette

function ENT:Initialize()
	self.KvnBornes = nil
end

function ENT:Draw(flags)
	if M.DessinerMallette then M.DessinerMallette(self, flags) else self:DrawModel(flags) end
end




function ENT:DrawTranslucent() end

function ENT:OnRemove()
	if M.Liberer then M.Liberer(self) end
end

