-- oink.industries
-- lua source: lua/entities/sent_cupnoodle_poison/shared.lua
ENT.PrintName 		= "#xdecn.Poison"
ENT.Category 		= "#xdecn.Category"
ENT.Author 			= "wsxfk1918 & LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_BOTH
if CLIENT then
	ENT.CLSeen      = false
	ENT.CLLerp      = 0
end

function ENT:PhysicsCollide(dat, phy)
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound(dat.Speed > 300 and "Default.ImpactHard" or "Default.ImpactSoft")
	end
end

function ENT:Think()
	if CLIENT then
		local ply = LocalPlayer()  if not IsValid(ply) or not ply:Alive() then return end
		local seen, st = self:BeingLookedAtByLocalPlayer(), SysTime()
		if self.CLSeen ~= seen then
			self.CLSeen = seen
			self.CLLerp = st + 0.2
		end
		if outline and (self.CLSeen or self.CLLerp > st) then
			local ler = math.Clamp((self.CLLerp - st)/0.2, 0, 1)
			if self.CLSeen then ler = 1 - ler end
			outline.Add(self, Color(255*ler, 255*ler, 255*ler, 255*ler), OUTLINE_MODE_NOTVISIBLE)
		end
	else
		self:NextThink(CurTime() + 1)
	end
	return true
end

if SERVER then return end

function ENT:Draw()
	self:DrawModel()

	if (self.CLSeen or self.CLLerp > SysTime()) and (not outline or outline.RenderedEntity() ~= self) then
		local ler = math.Clamp((self.CLLerp - SysTime())/0.2, 0, 1)
		if self.CLSeen then ler = 1 - ler end local pp = (self:WorldSpaceCenter() + self:GetUp()*4):ToScreen()
		pp.x, pp.y = math.Round(pp.x), math.Round(pp.y - 32*ler)

		cam.Start2D()
			draw.SimpleTextOutlined(language.GetPhrase(self.PrintName), "xdecn_Font1", pp.x, pp.y, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		cam.End2D()
	end
end

