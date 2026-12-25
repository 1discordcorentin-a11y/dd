-- oink.industries
-- lua source: lua/entities/sent_cupnoodle_stove/shared.lua
ENT.PrintName 		= "#xdecn.Stove"
ENT.Category 		= "#xdecn.Category"
ENT.Author 			= "wsxfk1918 & LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_BOTH
if CLIENT then
	ENT.CLSeen      = false
	ENT.CLLerp      = 0
end

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "Fire") -- 火焰渐变
	self:NetworkVar("Bool", 0, "On") -- 开启炉子
end

function ENT:PhysicsCollide(dat, phy)
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound(dat.Speed > 300 and "SolidMetal.ImpactHard" or "SolidMetal.ImpactSoft")
	end
end

local COL_ON, COL_OFF = Color(0, 255, 0), Color(255, 0, 0)
local FIRE_OFS, FIRE_UP, FIRE_MINS, FIRE_MAXS = Vector(-2, -6, 16), Vector(0, 0, 16), Vector(-8, -8, -8), Vector(8, 8, 8)
local FLAME_POS, GLOW_POS = Vector(-2, -6, 29), Vector(-2, -6, 20)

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
			local col = self:GetOn() and COL_ON or COL_OFF
			outline.Add(self, Color(col.r*ler, col.g*ler, col.b*ler, 255*ler), OUTLINE_MODE_NOTVISIBLE)
		end
	else
		self:NextThink(CurTime() + 0.1)
		if self:GetOn() or self:GetFire() > CurTime() then
			if self:GetOn() and self:WaterLevel() > 2 then
				self:SetFire(CurTime() + 0.25)
				self:SetOn(false)
			end

			local pp = self:LocalToWorld(FIRE_OFS)
			local tr = util.TraceHull({
				start = pp,
				endpos = pp + FIRE_UP,
				filter = self,
				mask = MASK_SHOT,
				mins = FIRE_MINS,
				maxs = FIRE_MAXS
			}) local ent = tr.Entity
			if IsValid(ent) and util.IsValidModel(ent:GetModel()) then
				local dist = math.ceil(math.max(0, 16 - tr.HitPos:Distance(tr.StartPos))/2)
				local dmg = DamageInfo()
				dmg:SetDamage(dist)
				dmg:SetAttacker(self)
				dmg:SetInflictor(self)
				dmg:SetDamageType(DMG_BURN)
				dmg:SetDamageForce(VectorRand():GetNormalized()*128)
				dmg:SetDamagePosition(tr.HitPos)
				if ent:GetClass() == "sent_cupnoodle_kettle" then
					ent:OnTakeDamage(dmg)
				else
					ent:TakeDamageInfo(dmg)
				end
			end
		end
	end
	return true
end

if SERVER then return end

local Mat = CreateMaterial("xdegdfire", "UnlitGeneric", {
	["$basetexture"] 		= "sprites/floorfire4_",
	["$additive"] 		= 1,
	["$translucent"] 		= 1,
	["$vertexcolor"] 		= 1,
	["Proxies"] 			= {
		["AnimatedOffsetTexture"] = {
			["animatedtexturevar"] 			= "$basetexture",
			["animatedtextureframenumvar"] 	= "$frame",
			["animatedtextureframerate"] 		= 25
		}
	}
})
local Ma2 = CreateMaterial("xdegdfire2", "UnlitGeneric", {
	["$basetexture"] 		= "sprites/yellowflare",
	["$additive"] 		= 1,
	["$vertexalpha"] 		= 1,
	["$vertexcolor"] 		= 1,
})
function ENT:Draw()
	self:DrawModel()
	if halo.RenderedEntity() == self or (outline and outline.RenderedEntity() == self) then return end
	local now, st, on, fire = CurTime(), SysTime(), self:GetOn(), self:GetFire()

	if (self.CLSeen or self.CLLerp > st) then
		local ler = math.Clamp((self.CLLerp - st)/0.2, 0, 1)
		if self.CLSeen then ler = 1 - ler end local pp = (self:WorldSpaceCenter() + self:GetUp()*8):ToScreen()
		pp.x, pp.y = math.Round(pp.x), math.Round(pp.y - 32*ler)

		cam.Start2D()
			draw.SimpleTextOutlined(language.GetPhrase(self.PrintName), "xdecn_Font1", pp.x, pp.y, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
		cam.End2D()
	end

	if on or fire > now then
		local ler = math.Clamp((fire - now)/0.25, 0, 1)
		if on then ler = 1 - ler end

		local pp = self:LocalToWorld(FLAME_POS)
		local idx = self:EntIndex()
		local shi = math.sin(now*8 + idx*8)
		local eyaw = EyeAngles().yaw
		render.SetMaterial(Ma2) cam.IgnoreZ(false)
		render.DrawSprite(self:LocalToWorld(GLOW_POS), 48*shi*ler, 48*shi*ler, Color(255*ler, 255*ler, 192*ler, 84*(1 - math.abs(shi))*ler))
		cam.Start3D2D(pp, Angle(0, eyaw - 90, 90), 0.05)
		surface.SetMaterial(Mat)
		surface.SetDrawColor(255*ler, 255*ler, 255*ler, 255*ler)
		surface.DrawTexturedRect(-128*ler, -256*ler, 256*ler, 512)
		cam.End3D2D()
		cam.Start3D2D(pp, Angle(0, eyaw + 90, 90), 0.05)
		surface.SetMaterial(Ma2)
		surface.DrawTexturedRect(-128*ler, -256*ler, 256*ler, 512)
		cam.End3D2D()

		local lit = DynamicLight(idx)
		if lit then
			lit.pos = pp
			lit.r = 255*ler
			lit.g = 255*ler
			lit.b = 192*ler
			lit.brightness = 2
			lit.Decay = 1024
			lit.Size = (96 + shi*8)*ler
			lit.DieTime = now + 1
		end
	end
end

