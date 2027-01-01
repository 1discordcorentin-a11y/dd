-- oink.industries
-- lua source: lua/entities/drug_ashtray/cl_init.lua
include("shared.lua")
include("smokesystem_config.lua")
local nxtparticle = CurTime()
local smokecol = Color(225,225,225,100)
local smokemat = Material("trails/smoke")
smokemat:SetInt("$nocull",1)
function ENT:Draw()
	if self.HasSmoke then
		self:SetColor(255, 0, 0, 255)
	end
	self:DrawModel()
end
function ENT:Initialize()
	self.ActiveCJoints = {}
	if smokeSystemAshtrays == nil or table.Count(smokeSystemAshtrays) < 1 then
		smokeSystemAshtrays = {self}
	else
		table.insert(smokeSystemAshtrays, self)
	end
end
function ENT:UpdateSmokes(activejoints, ply)
	for k,v in pairs(self.ActiveCJoints) do
		if IsValid(v[2]) then v[2]:Remove() end
	end
	self.ActiveCJoints = {}
	for i=1, table.Count(activejoints) do
		local clientjoint = ents.CreateClientProp(activejoints[i][3][1])
		clientjoint:SetAngles(self:GetJointAngles(activejoints[i][4], clientjoint))
		clientjoint:SetParent(self)
		local pos = self:GetPos() + self:GetUp()
		if self:IsBlunt(clientjoint:GetModel()) then
			pos = pos + clientjoint:GetUp()*1.43 + self:GetUp()*.34
		end
		clientjoint:SetPos(pos)
		clientjoint:Spawn()
		table.insert(self.ActiveCJoints, {ply, clientjoint, {}, activejoints[i][5], activejoints[i][3][2]})
	end
end
function ENT:GetJointAngles(index, joint)
	local ang = self:GetAngles()
	if self:IsBlunt(joint:GetModel()) then
		ang:RotateAroundAxis(self:GetForward(), 79)
	elseif table.HasValue({"models/customhq/cig_w.mdl", "models/customhq/ciglit_w.mdl"}, joint:GetModel()) then
		ang:RotateAroundAxis(self:GetForward(), 76.3)
	else
		ang:RotateAroundAxis(self:GetForward(), 73)
	end
	ang:RotateAroundAxis(self:GetUp(), (360/SmokeCFG.MaxJointsOnAshtray) * index)
	return ang
end
function ENT:IsBlunt(model)
	return table.HasValue({"models/legendofrobbo/cigar/cigar_burn.mdl", "models/legendofrobbo/cigar/cigar.mdl"}, model)
end
local function AddSmokeChunk(jointdata)
	if !IsValid(jointdata[2]) then return end
	local p = {}
	p.position = jointdata[2]:GetPos() + jointdata[2]:GetUp()*4.42
	if string.find(jointdata[2]:GetModel(), "ciglit") then
		p.position = p.position + jointdata[2]:GetUp()*1.3
	end
	p.normal = jointdata[2]:GetAngles():Right()
	p.velocity = p.normal * 0
	p.startlife = CurTime()
	p.lifetime = 1
	p.radius = 2
	table.insert(jointdata[3],#jointdata[3]+1, p)
end
local function ProcessSmoke(jointdata)
	if CurTime() > jointdata[4] then
		AddSmokeChunk(jointdata)
		jointdata[4] = CurTime() + 0.1
	end
	for k,v in ipairs(jointdata[3]) do
		v.position = v.position + v.velocity * FrameTime()
		v.velocity = v.velocity + Vector(math.Rand(-4, 4),math.Rand(-4, 4),10) * 0.005
		if CurTime() > v.startlife + v.lifetime then
			table.remove(jointdata[3], k)
		end
	end
end
function ENT:OnRemove()
	for k,v in pairs(self.ActiveCJoints) do
		if IsValid(v[2]) then v[2]:Remove() end
	end
	table.RemoveByValue(smokeSystemAshtrays, self)
end
hook.Add("PostDrawOpaqueRenderables", "dmod_ashtray_smoke", function()
	if smokeSystemAshtrays == nil or table.Count(smokeSystemAshtrays) < 1 then return end
	local jointstodrawsmoke = {}
	for k,v in pairs(smokeSystemAshtrays) do
		if table.Count(v.ActiveCJoints) > 0 then
			for l,m in pairs(v.ActiveCJoints) do
				if m[5] then
					table.insert(jointstodrawsmoke, #jointstodrawsmoke+1, v.ActiveCJoints[l])
				end
			end
		end
	end
	for k,v in pairs(jointstodrawsmoke) do
		ProcessSmoke(v)
		render.SetMaterial(smokemat)
		render.StartBeam(#v[3])
		for l,m in ipairs(v[3]) do
			local alphac = ColorAlpha(smokecol, (1-(CurTime() - m.startlife)/m.lifetime) * 64)
			render.AddBeam(m.position, m.radius*(1 - l/#v[3]), (l / #v[3]), alphac)
		end
		render.EndBeam()
	end
end)
