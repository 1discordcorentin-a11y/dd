-- oink.industries
-- lua source: addons/slawer_elections/lua/entities/slawer_elections_television/cl_init.lua
include( "shared.lua" )

function ENT:Initialize()
end

function ENT:CreatePanel()
	if IsValid(self.Panel) then return end

	local sHook = "TV:" .. self:EntIndex()

	if hook.GetTable()["Slawer.Elections:CandidatesUpdated"] then
		if hook.GetTable()["Slawer.Elections:CandidatesUpdated"][sHook] then
			hook.Remove("Slawer.Elections:CandidatesUpdated", sHook)
		end
	end

	hook.Add("Slawer.Elections:CandidatesUpdated", sHook, function()
		if IsValid(self) and IsValid(self.Panel) then
			self.Panel:Remove()
		end
	end)

	self.Panel = vgui.Create("Slawer.Elections:TV")
end

function ENT:OnRemove()
	self:Reset()
end

function ENT:Reset()
	if IsValid(self.Panel) then self.Panel:Remove() end
	
	local sHook = "TV:" .. self:EntIndex()

	if hook.GetTable()["Slawer.Elections:CandidatesUpdated"] then
		if hook.GetTable()["Slawer.Elections:CandidatesUpdated"][sHook] then
			hook.Remove("Slawer.Elections:CandidatesUpdated", sHook)
		end
	end
end

function ENT:Draw()
	self:DrawModel()

	if self:IsDormant() then
		return self:Reset()
	end

	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 250000 then
		return self:Reset()
	end

	if not IsValid(self.Panel) then
		self:CreatePanel()
	end

	local Pos = self:GetPos()

	Pos = Pos + self:GetUp() * 35.4 + self:GetForward() * 6.1 + self:GetRight() * 27.9

	local Ang = self:GetAngles()
	Ang:RotateAroundAxis(Ang:Up(), 90)
	Ang:RotateAroundAxis(Ang:Forward(), 90)

	cam.Start3D2D(Pos, Ang, 0.1)
		self.Panel:PaintManual()
	cam.End3D2D()
end

