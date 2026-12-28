-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_restaurant_waiter/cl_init.lua
include("shared.lua")

local CFG = Aeris.Restaurant.Config

local CARRY = Vector(13, 9, 43)
local PALM = 3.4
local PLATE_LIFT = 1.4
local CURL = 25
local SIDES = {R = 1, L = -1}

function ENT:GetDishInHand(hand)
	return hand == 1 and self:GetRightDish() or hand == 2 and self:GetLeftDish() or 0
end

function ENT:GetPlatePos(hand)
	local side = SIDES[self.Hands[hand]]
	local pos = self:LocalToWorld(Vector(CARRY.x, -CARRY.y * side, CARRY.z))
	if self:GetPutStart() == 0 or self:GetPutHand() ~= hand then return pos end

	local progress = math.Clamp((CurTime() - self:GetPutStart()) / CFG.PutTime, 0, 1)

	return LerpVector(math.ease.InOutSine(progress), pos, self:GetPutPos())
end

local function poseArms(waiter)
	local IK = Aeris.Healer.IK
	local forward, right = waiter:GetForward(), waiter:GetRight()
	for hand, name in ipairs(waiter.Hands) do
		if waiter:GetDishInHand(hand) == 0 then continue end

		local outward = right * SIDES[name]
		local palm = waiter:GetPlatePos(hand) - vector_up * PLATE_LIFT
		IK:Reach(waiter, name, palm - forward * PALM, 1, outward - vector_up * 1.5)
		IK:OrientHand(waiter, name, forward, vector_up)
		IK:Curl(waiter, name, CURL)
	end
end

function ENT:Draw()
	Aeris.Salon:PrepareWorker(self)
	if not self.callback then self.callback = self:AddCallback("BuildBonePositions", poseArms) end

	local isCarrying = self:GetRightDish() > 0 or self:GetLeftDish() > 0
	if isCarrying then
		self:InvalidateBoneCache()
		self:SetupBones()
	end
	self:DrawModel()

	for hand in ipairs(self.Hands) do
		local index = self:GetDishInHand(hand)
		if index > 0 then Aeris.Restaurant:DrawDish(self:GetPlatePos(hand), self:GetAngles(), index) end
	end
end

