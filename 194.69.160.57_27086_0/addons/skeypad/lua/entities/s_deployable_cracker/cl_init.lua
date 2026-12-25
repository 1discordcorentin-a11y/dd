-- oink.industries
-- lua source: addons/skeypad/lua/entities/s_deployable_cracker/cl_init.lua
include("shared.lua")

local white, green, red, orange = Color(255,255,255), Color(0,200,0), Color(200,0,0), Color(130, 92, 10)

local lastStr = ""
local lastMade
local function getRandString(length)
	if lastMade and CurTime() - lastMade < .15 then return lastStr end
	local rand = tostring(function() end)
	rand = string.gsub(rand, "function: ", "")
	rand = string.sub(rand, 0, length)
	lastMade = CurTime()
	lastStr = rand
	return rand
end

local function comparePos(pos1, pos2)
	local dropped = false
	if !istable(pos1) or !istable(pos2) then return false end
	for k,v in pairs(pos1) do
		if pos1[k] ~= pos2[k] then dropped = true break end
	end
	return dropped
end

function ENT:Draw()
	self:DrawModel()
	local phys = self:GetPhysicsObject()
	
	if !self.startPos then self.startPos = self:GetPos() end
	if self.dropped or (self.startPos and comparePos(self:GetPos():ToTable(), self.startPos:ToTable())) then self.dropped = true return end

	local pos = self:LocalToWorld(Vector(1.38, 0.68, 4.316))
	local angles = self:LocalToWorldAngles(Angle(0, -90, 0))

	cam.Start3D2D( pos, angles, 0.017 )
		draw.SimpleText(getRandString(5), slib.createFont("Digital dream", 24, 700), 0, 0, green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end
