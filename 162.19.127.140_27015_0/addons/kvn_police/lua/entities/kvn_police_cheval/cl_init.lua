-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_police_cheval/cl_init.lua



include("shared.lua")

local CH = KvnPolice.Cheval
local C = CH.Config
local PROCHE = 1500 * 1500

function ENT:Initialize()
	self.kvnPas = 0
	self.kvnPied = 1
	self.kvnRepos = CurTime() + math.Rand(8, 20)
end

function ENT:Draw()
	self:DrawModel()
end

function ENT:Think()
	local ply = LocalPlayer()
	if not IsValid(ply) or ply:GetPos():DistToSqr(self:GetPos()) > PROCHE then return end
	local maintenant = CurTime()
	local allure = self:GetAllure()
	local v = math.abs(self:GetVitesse())

	if allure == 0 or v < 5 then
		if maintenant > (self.kvnRepos or 0) then
			self.kvnRepos = maintenant + math.Rand(12, 30)
			self:EmitSound(C.Sons.repos[math.random(#C.Sons.repos)], 62, math.random(95, 105), 0.6)
		end
		return
	end

	if maintenant < (self.kvnPas or 0) then return end
	local a = C.Allures[math.Clamp(allure, 1, #C.Allures)]
	local cadence = C.Sons.cadence[a.id] * math.Clamp(a.vitesse / math.max(v, 1), 0.6, 2)
	self.kvnPas = maintenant + cadence
	local liste = a.id == "pas" and C.Sons.pas or C.Sons.course
	self.kvnPied = self.kvnPied % #liste + 1
	self:EmitSound(liste[self.kvnPied], a.id == "galop" and 75 or 68, math.random(96, 104), a.id == "pas" and 0.7 or 0.9)
end

