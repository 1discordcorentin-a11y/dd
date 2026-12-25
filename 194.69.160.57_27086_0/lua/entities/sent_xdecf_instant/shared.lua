-- oink.industries
-- lua source: lua/entities/sent_xdecf_instant/shared.lua
local AMOUNT = 5

ENT.PrintName 		= "#xdecf.E10"
ENT.Category 		= "#xdecf.Category"
ENT.Author 			= "LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_TRANSLUCENT
if CLIENT then
	ENT.CLSeen      = false
	ENT.CLLerp      = 0
else
	ENT.SVNext 		= 0
end

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Times")
end
function ENT:PhysicsCollide(dat, phy)
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound(dat.Speed > 300 and "Plastic_Box.ImpactHard" or "Plastic_Box.ImpactSoft")
	end
end
function ENT:Think()
	if CLIENT then
		local ply = LocalPlayer()  if not IsValid(ply) or not ply:Alive() then return end
		local seen = self:BeingLookedAtByLocalPlayer()
		if self.CLSeen ~= seen then
			self.CLSeen = seen  self.CLLerp = SysTime() + 0.3
		end
	else
		self:NextThink(CurTime() + 1)
	end
	return true
end

if SERVER then return end

function ENT:Draw() local st = SysTime()
	self:DrawModel()
	if halo.RenderedEntity() == self then return end
	if self.CLSeen or self.CLLerp > st then
		local ler = math.Clamp((self.CLLerp - st)/0.25, 0, 1)
		if self.CLSeen then ler = 1 - ler end
		local pp = self:WorldSpaceCenter() + self:GetUp()*(8 + ler + math.sin(st*5)/20)
		cam.Start3D2D(pp, Angle(0, (EyePos() - self:GetPos()):Angle().yaw + 90, 90), 0.015)
		cam.IgnoreZ(true)
		draw.SimpleTextOutlined(self.PrintName, "xdecf_Font1", 0, -32*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		surface.SetFont("xdecf_Font1")  local xx, yy = surface.GetTextSize(self.PrintName)
		surface.SetDrawColor(0, 0, 0, ler*192) surface.DrawRect(-(xx*0.5*ler - 4), -19*10, xx*ler, 2*10)
		surface.SetDrawColor(255, 255, 255, ler*255) surface.DrawRect(-xx*0.5*ler, -19.5*10, xx*ler, 2*10)
		surface.SetMaterial(xdecf_mats["coffee"])
		surface.SetDrawColor(0, 0, 0, ler*192) xdecf_Circle(0, 0, 16*10, 12*10)
		surface.SetDrawColor(255, 255, 255, ler*255) xdecf_Circle(0, 0, 15*10, 100, math.Clamp(self:GetTimes()/AMOUNT, 0, 1))
		draw.SimpleTextOutlined("x"..self:GetTimes(), "xdecf_Font2", -4*10, 4*10, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		cam.IgnoreZ(false)
		cam.End3D2D()
	end
end

