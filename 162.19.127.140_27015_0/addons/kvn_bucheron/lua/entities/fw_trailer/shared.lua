-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_trailer/shared.lua






local FW = ForestWorks



hook.Add("ShouldCollide", "ForestWorks.TrailerTow", function(a, b)
	if a.FWTrailer and a.GetTow and a:GetTow() == b then return false end
	if b.FWTrailer and b.GetTow and b:GetTow() == a then return false end
end)

ENT.FWTrailer = true

ENT.Type = "anim"
ENT.Base = "fw_log_cart"
ENT.PrintName = FW.L("ent_trailer")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ModelKey = "Trailer"


ENT.Eye = Vector(168, 0, 18.5)
ENT.DeckHeight = 29.6

function ENT:SetupFWData()

	self:NetworkVar("Entity", 1, "Pusher")
	self:NetworkVar("Bool", 0, "Locked")
	self:NetworkVar("Bool", 1, "Upgraded")
	self:NetworkVar("Int", 0, "LoadCount")
	self:NetworkVar("Int", 1, "LoadWeight")
	self:NetworkVar("Int", 2, "MaxCount")
	self:NetworkVar("Int", 3, "MaxWeight")
	self:NetworkVar("Vector", 0, "AddFrom")
	self:NetworkVar("Float", 0, "AddAt")
	self:NetworkVar("Int", 4, "AddCount")

	self:NetworkVar("Entity", 2, "Tow")
	self:NetworkVar("Bool", 2, "Heavy")
	self:NetworkVar("Bool", 3, "Rolling")
	self:NetworkVar("String", 0, "Load")
end


local function lvsOnWheels(ent)
	local class, base = ent:GetClass(), ent.Base

	return string.find(class, "wheeldrive", 1, true) ~= nil or (isstring(base) and string.find(base, "wheeldrive", 1, true) ~= nil)
end

function FW.IsTowVehicle(ent)
	if not IsValid(ent) or ent:IsPlayer() then return false end
	if ent.LVS then return lvsOnWheels(ent) end
	if ent.IsGlideVehicle or ent.IsSimfphyscar then return true end

	local class = ent:GetClass()
	if string.StartsWith(class, "gmod_sent_vehicle_fphysics") then return true end

	return ent:IsVehicle() and class ~= "prop_vehicle_prisoner_pod"
end






function FW.OwnsVehicle(ply, vehicle)
	if not IsValid(ply) or not IsValid(vehicle) then return false end

	if isfunction(vehicle.GetDriver) and vehicle:GetDriver() == ply then return true end
	if isfunction(vehicle.isKeysOwnedBy) and vehicle:isKeysOwnedBy(ply) then return true end
	if isfunction(vehicle.getDoorOwner) and vehicle:getDoorOwner() == ply then return true end
	if isfunction(vehicle.CPPIGetOwner) and vehicle:CPPIGetOwner() == ply then return true end

	return false
end

function ENT:FindVehicle()
	local eye = self:LocalToWorld(self.Eye)
	local best, bestDistance

	for _, ent in ipairs(ents.FindInSphere(eye, FW.Config.Trailer.HitchRange)) do
		if FW.IsTowVehicle(ent) then
			local distance = eye:DistToSqr(ent:NearestPoint(eye))

			if not bestDistance or distance < bestDistance then best, bestDistance = ent, distance end
		end
	end

	return best
end


function ENT:IsLoose()
	return self:GetLoadCount() > 0 and not self:GetNWBool("FW.Strapped", false)
end





function ENT:NextStep()
	if IsValid(self:GetTow()) then return self:IsLoose() and "strap" or "unhitch" end
	if not self:IsLoose() then return "hitch" end

	local now = CurTime()

	if SERVER or (self.FWNearAt or 0) <= now then
		self.FWNearAt = now + 0.4
		self.FWNear = self:FindVehicle() ~= nil
	end

	return self.FWNear and "hitch" or "strap"
end


function ENT:LogSlot(index)
	local layer = math.floor(index / 12)
	local inLayer = index % 12
	local row = math.floor(inLayer / 6)
	local column = inLayer % 6

	return Vector(row == 0 and 46 or -46, (column - 2.5) * 14.6, self.DeckHeight + layer * 12.4)
end

