-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_log_buyer/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.PanelIcon = "ui_tree"
ENT.PanelHeight = 128
ENT.ViewRadius = 130
ENT.ViewHeight = 170

function ENT:PanelContent()
	return FW.L("ent_log_buyer"), {
		FW.L("panel_log_buyer_hint"),
		FW.L("panel_cord_zone"),
	}
end




local function npcModel()
	for _, model in ipairs(FW.Config.LogBuyerNPC.Models) do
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

	local look = FW.Config.BuyerNPC

	if look.Outfit and string.lower(model) == string.lower(look.OutfitModel or "") then
		self.FWDressed = true

		for index, path in ipairs(npc:GetMaterials() or {}) do
			for suffix, replacement in pairs(look.Outfit) do
				if string.EndsWith(string.lower(path), suffix) then npc:SetSubMaterial(index - 1, replacement) end
			end
		end
	end

	local sequence = npc:LookupSequence(FW.Config.LogBuyerNPC.Sequence)
	if not sequence or sequence < 0 then sequence = npc:LookupSequence("idle_subtle") end
	if sequence and sequence >= 0 then npc:ResetSequence(sequence) end

	return npc
end


function ENT:DrawZone()
	local cfg = FW.Config.CordBuyer
	if not cfg or EyePos():DistToSqr(self:GetPos()) > 1800 * 1800 then return end

	local a, b = cfg.ZoneMin, cfg.ZoneMax
	local z = 1.5
	local corners = {
		self:LocalToWorld(Vector(a.x, a.y, z)), self:LocalToWorld(Vector(b.x, a.y, z)),
		self:LocalToWorld(Vector(b.x, b.y, z)), self:LocalToWorld(Vector(a.x, b.y, z)),
	}
	local yellow, dark = FW.UI.Color("Gold"), FW.UI.Color("Background")

	render.SetColorMaterial()

	for index = 1, 4 do
		local from, to = corners[index], corners[index % 4 + 1]
		local length = from:Distance(to)
		local steps = math.max(1, math.floor(length / 24))

		for k = 0, steps - 1 do
			local p, q = LerpVector(k / steps, from, to), LerpVector((k + 1) / steps, from, to)
			render.DrawLine(p, q, k % 2 == 0 and yellow or dark, true)
		end
	end

	local center = self:LocalToWorld(Vector((a.x + b.x) / 2, (a.y + b.y) / 2, z + 0.5))

	local yaw = self:GetAngles().y - 90
	local toEye = EyePos() - center
	if toEye:Dot(Angle(0, yaw, 0):Right()) < 0 then yaw = yaw + 180 end
	local angles = Angle(0, yaw, 0)


	cam.Start3D2D(center, angles, 0.33)
		FW.UI.Text(FW.L("cord_zone"), "FW.3DTitle", 0, -24, yellow, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		FW.UI.Text(FW.L("cord_zone_hint"), "FW.3DBody", 0, 26, FW.UI.Color("Text", 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function ENT:Draw()
	local visual = self:GetVisual()
	if visual then FW.Visual.Draw(visual, self:GetPos(), self:GetAngles()) end

	self:DrawZone()

	if EyePos():DistToSqr(self:GetPos()) > 2500 * 2500 then return end

	local npc = self:GetNPC()
	if not npc then return end

	local pos = self:LocalToWorld(FW.Config.LogBuyerNPC.Pos)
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

