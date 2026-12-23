-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_drillpipe_holder/cl_init.lua
include("shared.lua")

function ENT:Draw()
	self:DrawModel()
end
function ENT:DrawTranslucent()
	self:Draw()
end

net.Receive("zrush_DrillHolder_RebuildPipes_net",function(len,ply)
    local entIndex = net.ReadFloat()
	local ent = Entity(entIndex)
	if(IsValid(ent))then
		ent:Rebuild_ClientPipes()
	end
end)


function ENT:Initialize()
	self.ReadyForClientUpdates = false
	timer.Simple(0.25,function()
		if(IsValid(self))then
			self.ReadyForClientUpdates = true
		end
	end)
end



// This spawns the visual pipes in the holder
function ENT:Rebuild_ClientPipes()

	if (self.Pipes ~= nil )then
		for i = 1, table.Count(self.Pipes) do
			local pipe = self.Pipes[i]
			if IsValid(pipe) then pipe:Remove() end
		end
	end

	self.Pipes = {}

	for i = 1, self:GetPipeCount()do
		local pipe = ClientsideModel("models/zerochain/props_oilrush/zor_drillpipe.mdl" ,RENDERMODE_NORMAL )

		local attach = self:GetAttachment(i)
		pipe:SetPos(attach.Pos)

		local ang = attach.Ang
		ang:RotateAroundAxis(self:GetForward(),90)
		ang:RotateAroundAxis(self:GetRight(),90)
		pipe:SetAngles(ang)

		pipe:Spawn()
		pipe:Activate()
		pipe:SetParent(self)

		table.insert(self.Pipes,pipe)
	end
end

function ENT:OnRemove()
	if (self.Pipes ~= nil )then
		for i = 1, table.Count(self.Pipes) do
			local pipe = self.Pipes[i]
			if IsValid(pipe) then pipe:Remove() end
		end
	end
end

