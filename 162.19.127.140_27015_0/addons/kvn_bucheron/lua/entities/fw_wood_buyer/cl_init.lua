-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_wood_buyer/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.PanelIcon = "ui_coin"
ENT.PanelHeight = 124
ENT.ViewRadius = 120
ENT.ViewHeight = 170

function ENT:PanelContent()
	return FW.L("ent_buyer"), {
		FW.L("panel_buyer_hint"),
		FW.L("panel_contracts", FW.L("rank_" .. select(2, FW.ContractRank(FW.GetLevel(LocalPlayer()))).id)),
	}
end




local function npcModel()
	for _, model in ipairs(FW.Config.BuyerNPC.Models) do
		if FW.IsModelUsable(model) then return model end
	end
end

function ENT:GetNPC()
	local npc = self.FWNPC
	if npc ~= nil then return IsValid(npc) and npc or nil end

	local model = npcModel()
	npc = model and ClientsideModel(model, RENDERGROUP_OPAQUE) or false
	self.FWNPC = npc
	if not npc then return end

	npc:SetNoDraw(true)

	local cfg = FW.Config.BuyerNPC

	if cfg.Outfit and string.lower(model) == string.lower(cfg.OutfitModel or "") then
		self.FWDressed = true

		for index, path in ipairs(npc:GetMaterials() or {}) do
			for suffix, replacement in pairs(cfg.Outfit) do
				if string.EndsWith(string.lower(path), suffix) then npc:SetSubMaterial(index - 1, replacement) end
			end
		end
	end

	local sequence = npc:LookupSequence(FW.Config.BuyerNPC.Sequence)
	if not sequence or sequence < 0 then sequence = npc:LookupSequence("idle_subtle") end
	if sequence and sequence >= 0 then npc:ResetSequence(sequence) end

	return npc
end

function ENT:Draw()
	local visual = self:GetVisual()
	if visual then FW.Visual.Draw(visual, self:GetPos(), self:GetAngles()) end



	FW.Visual.Lamps(self, { Vector(16, -26, 84.5), Vector(16, 26, 84.5) }, Vector(22, 0, 78), 360, 1.9, { Vector(16, -26, 84), Vector(16, 26, 84) })

	if EyePos():DistToSqr(self:GetPos()) > 2500 * 2500 then return end

	local npc = self:GetNPC()
	if not npc then return end


	local pos = self:LocalToWorld(FW.Config.BuyerNPC.Pos)
	local toEye = (EyePos() - pos):Angle().y - self:GetAngles().y
	local wanted = math.Clamp(math.NormalizeAngle(toEye), -70, 70)
	local yaw = self:GetAngles().y + math.Clamp(wanted, -35, 35)

	self.FWNPCYaw = self.FWNPCYaw and math.ApproachAngle(self.FWNPCYaw, yaw, FrameTime() * 90) or yaw

	npc:SetPos(pos)
	npc:SetAngles(Angle(0, self.FWNPCYaw, 0))


	self.FWHeadYaw = Lerp(math.min(1, FrameTime() * 5), self.FWHeadYaw or 0, math.NormalizeAngle(self:GetAngles().y + wanted - self.FWNPCYaw))
	npc:SetPoseParameter("head_yaw", self.FWHeadYaw)
	npc:SetEyeTarget(EyePos())
	npc:InvalidateBoneCache()

	npc:FrameAdvance()
	npc:SetupBones()
	npc:DrawModel()

	if self.FWDressed then self:DrawHat(npc) end
end

function ENT:DrawHat(npc)
	local cfg = FW.Config.BuyerNPC
	local bone = cfg.HatBone and npc:LookupBone(cfg.HatBone)
	local matrix = bone and npc:GetBoneMatrix(bone)
	if not matrix then return end

	local hat = FW.Visual.Shared("LumberjackHat")
	if hat.emergency then return end

	local pos, angles = LocalToWorld(cfg.HatPos, cfg.HatAngle, matrix:GetTranslation(), matrix:GetAngles())

	FW.Visual.Draw(hat, pos, angles, { mul = cfg.HatScale })
end

function ENT:RemovedClient()
	if IsValid(self.FWNPC) then self.FWNPC:Remove() end

	self.FWNPC = nil
end

