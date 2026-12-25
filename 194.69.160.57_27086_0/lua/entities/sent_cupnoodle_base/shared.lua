-- oink.industries
-- lua source: lua/entities/sent_cupnoodle_base/shared.lua
ENT.PrintName 		= "#xdecn.TypeOrange"
ENT.Category 		= "#xdecn.Category"
ENT.Author 			= "wsxfk1918 & LemonCola3424"
ENT.Spawnable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_BOTH
if CLIENT then
	ENT.CLSeen      = false
	ENT.CLLerp      = 0
	ENT.CLFlavor 	= 0
	ENT.CLTemp 		= 0
	ENT.CLWater 	= 0
	ENT.CLAmount 	= 0
	ENT.CLTextur 	= 0

	ENT.CLEmitter 	= nil
	ENT.CLEmit 		= 0
else
	ENT.SVHot		= 0
	ENT.SVHarm 		= 0
	ENT.SVRate 		= 0
	ENT.SVSkin 		= 1
	ENT.SVBase 		= "models/noodles/noodles_normal/noodles_normal.mdl"
	ENT.SVMdl 		= {
		"models/noodles/seasoning/seasoning_sauce.mdl",
		"models/noodles/noodles/noodles.mdl",
		"models/noodles/seasoning/seasoning_vegetable.mdl",
		"models/noodles/noodles_cover/noodles_normal_cover.mdl"
	}
	ENT.SVFlavors 	= {
		0, -- 移速
		0, -- 超量回复
		0, -- 伤害
		0, -- 防御
		0, -- 毒素
	}
end

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "State") -- 状态,0=未开封,1=开封,2=盖上盖子,3=食毕
	self:NetworkVar("Int", 1, "Rating") -- 评级
	self:NetworkVar("Float", 1, "Flavor") -- 味道
	self:NetworkVar("Float", 2, "Textur") -- 口感
	self:NetworkVar("Float", 3, "Temp") -- 温度
	self:NetworkVar("Float", 4, "Water") -- 水分
	self:NetworkVar("Float", 5, "Amount") -- 面量
	self:NetworkVar("Vector", 0, "WColor") -- 水颜色

	if CLIENT then return end
	self:NetworkVarNotify("Flavor", function(_, name, old, new)
		if old == new then return end
		self:AddEFlags(EFL_FORCE_CHECK_TRANSMIT)
		self.SVRate = CurTime() + 0.25
	end)
	self:NetworkVarNotify("Temp", function(_, name, old, new)
		if old == new then return end
		self:AddEFlags(EFL_FORCE_CHECK_TRANSMIT)
		self.SVRate = CurTime() + 0.25
	end)
	self:NetworkVarNotify("Water", function(_, name, old, new)
		if old == new then return end
		self:AddEFlags(EFL_FORCE_CHECK_TRANSMIT)
		if new > old then
			self:SetFlavor(math.max(self:GetFlavor() - math.Rand(0, (new - old)/2), 0))
		elseif new < old then
			local has = false
			for k, v in pairs(self.SVFlavors) do
				if v > 0 then has = true continue end
			end
			if has then
				self:SetFlavor(math.min(self:GetFlavor() + math.Rand(0, (new - old)/2), 600))
			end
		end
		self.SVRate = CurTime() + 0.25
	end)
	self:NetworkVarNotify("Amount", function(_, name, old, new)
		if old == new then return end
		self:AddEFlags(EFL_FORCE_CHECK_TRANSMIT)
		self.SVRate = CurTime() + 0.25
	end)
end

function ENT:PhysicsCollide(dat, phy)
	if dat.Speed >= 60 and dat.DeltaTime > 0.25 then
		self:EmitSound(dat.Speed > 300 and "Cardboard.ImpactHard" or "Cardboard.ImpactSoft")
	end
end

local function Smooth(cur, target, ft)
	if cur == target then return cur end
	local v = math.Round(Lerp(ft, cur, target), 2)
	if v == cur then return target end
	return v
end

function ENT:Think()
	local state = self:GetState()
	if CLIENT then
		local ply = LocalPlayer()  if not IsValid(ply) or not ply:Alive() then return end
		local seen, st = self:BeingLookedAtByLocalPlayer(), SysTime()
		if self.CLSeen ~= seen and state > 0 then
			self.CLSeen = seen
			self.CLLerp = st + 0.2
		end
		if outline and (self.CLSeen or self.CLLerp > st) and state ~= 0 and state ~= 3 then
			local ler = math.Clamp((self.CLLerp - st)/0.2, 0, 1)
			if self.CLSeen then ler = 1 - ler end
			outline.Add(self, Color(255*ler, 255*ler, 255*ler), OUTLINE_MODE_NOTVISIBLE)
		end
		local ft = FrameTime()*10
		self.CLFlavor = Smooth(self.CLFlavor, self:GetFlavor(), ft)
		self.CLTemp = Smooth(self.CLTemp, self:GetTemp(), ft)
		self.CLWater = Smooth(self.CLWater, self:GetWater(), ft)
		self.CLAmount = Smooth(self.CLAmount, self:GetAmount(), ft)
		self.CLTextur = Smooth(self.CLTextur, self:GetTextur(), ft)
		return true
	end
	local now = CurTime()
	self:NextThink(now + 0.1)
	if state == 1 or state == 2 then
		if self.SVRate > 0 and self.SVRate <= now then
			self.SVRate = 0
			self:SetRating(self:CalcRating())
		end
		if self.SVHot <= now then
			self.SVHot = now + 1
			self:SetTemp(math.Clamp(self:GetTemp() - self:WaterLevel() - math.Rand(0, state == 1 and 1 or 0.5), 0, 200))
			if self:GetWater() > 0 then
				if self:GetTemp() >= 50 then
					self:SetWater(math.Clamp(self:GetWater() - math.Rand(0, self:GetTemp()/200*(state == 1 and 1 or 0.25)), 0, 200))
				end
				local amo = (self:GetWater()/200 + self:GetTemp()/200)
				self:SetTextur(math.Clamp(self:GetTextur() + math.Rand(0, amo), 0, 200))
			else
				local amo = self:GetTemp()/200
				self:SetTextur(math.Clamp(self:GetTextur() - math.Rand(0, amo), 0, 200))
			end
		end
	end
	return true
end

if SERVER then return end

local txts = {
	"Temp",
	"Water",
	"Flavor",
	"Textur",
}

local phrases = {}
local function Phrase(k)
	local v = phrases[k]
	if not v then v = language.GetPhrase(k) phrases[k] = v end
	return v
end

local WATER_VEC = Vector(xdecn_seasons[6].r, xdecn_seasons[6].g, xdecn_seasons[6].b)
local CIRCLE = xdecn_UnitCircle(50)

function ENT:Draw()
	self:DrawModel()
	if halo.RenderedEntity() == self or (outline and outline.RenderedEntity() == self) then return end
	local st, state = SysTime(), self:GetState()
	local wsc, up
	if state == 1 or state == 3 then
		local amo = math.max(self.CLAmount/200, 0)*0.95
		local wat = math.max(self.CLWater/200, 0)
		local fla = math.Clamp(self.CLFlavor/100, 0, 6)*0.01
		if amo > 0.01 or wat > 0.01 or fla > 0.01 then
			local wcol, ang = self:GetWColor(), self:GetAngles()
			wsc, up = self:WorldSpaceCenter(), self:GetUp()
			local cld
			if amo > 0.01 or wat > 0.01 then
				local flp = self:GetFlavor()/200
				cld = WATER_VEC*(1 - flp) + wcol*flp
			end
			if amo > 0.01 then
				cam.Start3D2D(wsc + up*(0.2 + 7*amo), ang, 0.056*(91 + amo*21)/100)
					surface.SetMaterial(xdecn_mats["noodle"])
					surface.SetDrawColor(cld.x, cld.y, cld.z, 255)
					surface.DrawPoly(CIRCLE)
				cam.End3D2D()
			end
			if wat > 0.01 and wat > amo then
				cam.Start3D2D(wsc + up*(0.2 + 7*wat), ang, 0.056*(91 + wat*21)/100)
					surface.SetMaterial(xdecn_mats["liquid"])
					surface.SetDrawColor(cld.x, cld.y, cld.z, 128)
					surface.DrawPoly(CIRCLE)
				cam.End3D2D()
			end
			if fla > 0.01 and fla > amo and fla > wat and (state ~= 3 or self:GetAmount() > 0) then
				cam.Start3D2D(wsc + up*(0.2 + 7*fla), ang, 0.056*(91 + fla*21)/100)
					surface.SetMaterial(xdecn_mats["liquid"])
					surface.SetDrawColor(wcol.x, wcol.y, wcol.z, 128 + self.CLFlavor/600*127)
					surface.DrawPoly(CIRCLE)
				cam.End3D2D()
			end
		end
	end

	if (self.CLSeen or self.CLLerp > st) and (state == 1 or state == 2) then
		wsc = wsc or self:WorldSpaceCenter()
		local ler = math.Clamp((self.CLLerp - st)/0.2, 0, 1)
		local sprint = LocalPlayer():KeyDown(IN_SPEED)
		if self.CLSeen then ler = 1 - ler end local pp = (wsc + Vector(0, 0, 8)):ToScreen()
		pp.x, pp.y = math.Round(pp.x - 64), math.Round(pp.y - 96 - 32*ler)

		local ta, tb = xdecn_CalcRate(self.CLTemp, 50)
		local wa, wb = xdecn_CalcRate(self.CLWater, 50)
		local fa, fb = xdecn_CalcRate(self.CLFlavor, 50)
		local xa, xb = xdecn_CalcRate(self.CLTextur, 50)
		local st1 = { xdecn_GetGrade(ta + tb, true), xdecn_GetGrade(wa + wb, true), xdecn_GetGrade(fa + fb, true), xdecn_GetGrade(xa + xb, true) }
		local st2, st3 = { tb, wb, fb, xb }, { ta, wa, fa, xa }
		local st4 = { self.CLTemp, self.CLWater, self.CLFlavor, self.CLTextur }

		cam.Start2D()
			for i=1, #txts do
				draw.SimpleTextOutlined(Phrase("xdecn."..txts[i]), "xdecn_Font1", pp.x, pp.y + 26*(i - 1), Color(255, 255, 255, ler*255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))

				surface.SetDrawColor(0, 0, 0, ler*255)
				surface.DrawOutlinedRect(pp.x + 4, pp.y + 26*(i - 1) - 8, 121, 21, 2)
				surface.SetDrawColor(255, 255, 255, ler*255)
				surface.DrawOutlinedRect(pp.x + 4, pp.y + 26*(i - 1) - 8, 120, 20, 1)

				local rat, per = st3[i], st2[i]
				local rou = math.Round(st4[i])
				local shi = st*10 + i*5
				shi = (shi - math.floor(shi/20)*20)/20

				local col = xdecn_colors[rat + 1]
				surface.SetDrawColor(ler*col.r, ler*col.g, ler*col.b, ler*255)
				surface.DrawRect(pp.x + 6, pp.y + 26*(i - 1) - 6, 116, 16)

				col = xdecn_colors[rat + 2] or color_black
				surface.SetDrawColor(ler*col.r, ler*col.g, ler*col.b, ler*255)
				surface.DrawRect(pp.x + 6, pp.y + 26*(i - 1) - 6, 116*per, 16)

				render.SetScissorRect(pp.x + 6, pp.y + 26*(i - 1) - 6, pp.x + 122, pp.y + 26*(i - 1) + 10, true)

				surface.SetMaterial(xdecn_mats["grad"])
				surface.SetDrawColor(255, 255, 255, ler*32)
				surface.DrawTexturedRect(pp.x + 6 - 116 + 116*2*shi, pp.y + 26*(i - 1) - 6, 122, 16)

				render.SetScissorRect(0, 0, 0, 0, false)

				rat = st1[i]
				if sprint then
					draw.SimpleTextOutlined(rou.."%", "xdecn_Font5", pp.x + 64, pp.y + 26*(i - 1) + 2, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
				else
					local txt = Phrase("xdecn."..(rat == 3 and "Type3" or txts[i]..rat))
					draw.SimpleTextOutlined(txt, "xdecn_Font5", pp.x + 64, pp.y + 26*(i - 1) + 2, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*255))
				end
			end

			local rat = xdecn_rates[self:GetRating()] or xdecn_rates[1]

			draw.SimpleTextOutlined("}", "xdecn_Font2", pp.x + 150, pp.y + 32, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*128))
			draw.SimpleTextOutlined(Phrase("xdecn.Rating"), "xdecn_Font1", pp.x + 200, pp.y + 32 - 16, Color(255, 255, 255, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*128))
			draw.SimpleText(rat[1], "xdecn_Font4", pp.x + 200, pp.y + 32 + 20, Color(rat[2].r, rat[2].g, rat[2].b, ler*192), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleTextOutlined(rat[1], "xdecn_Font3", pp.x + 200, pp.y + 32 + 20, Color(rat[2].r, rat[2].g, rat[2].b, ler*255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, ler*128))
		cam.End2D()
	end

	local tmp = self:GetTemp()
	if tmp >= 50 and self:GetWater() > 0 then
		local now = CurTime()
		wsc = wsc or self:WorldSpaceCenter()
		local alp = math.Clamp((tmp - 50)/50, 0, 1)
		if not self.CLEmitter or not IsValid(self.CLEmitter) then
			self.CLEmitter = ParticleEmitter(wsc)
			self:CallOnRemove("XDEEmitter", function(self) if self.CLEmitter and IsValid(self.CLEmitter) then self.CLEmitter:Finish() self.CLEmitter = nil end end)
		elseif not isnumber(self.CLEmit) or self.CLEmit <= now then
			self.CLEmit = now + 0.02 + 0.1*(1 - alp)
			self.CLEmitter:SetPos(wsc)
			up = up or self:GetUp()
			if state == 2 then
				local pp = wsc + up*4
				local particle = self.CLEmitter:Add("particle/smokestack", pp + up*2 + self:LocalToWorldAngles(Angle(0, math.random(0, 360), 0)):Forward()*5)
				if particle then
					particle:SetVelocity(VectorRand():GetNormalized()*4)
					particle:SetDieTime(math.Rand(1, 2))
					particle:SetStartAlpha(64)
					particle:SetEndAlpha(0)
					local Size = math.Rand(1, 3)/2
					particle:SetStartSize(Size)
					particle:SetEndSize(Size*2)
					particle:SetRoll(math.random(0, 360))
					particle:SetRollDelta(math.Rand(-2, 2))
					particle:SetAirResistance(192*alp)
					particle:SetGravity(Vector(0, 0, 16))
					particle:SetColor(255, 255, 255)
					particle:SetCollide(false)
					particle:SetLighting(false)
				end
			elseif state == 1 then
				local pp = wsc + up*4
				local particle = self.CLEmitter:Add("particle/smokestack", pp + VectorRand():GetNormalized()*math.random(0, 4))
				if particle then
					particle:SetVelocity(VectorRand():GetNormalized()*4)
					particle:SetDieTime(math.Rand(1.5, 3))
					particle:SetStartAlpha(64)
					particle:SetEndAlpha(0)
					local Size = math.Rand(1, 3)/2
					particle:SetStartSize(Size)
					particle:SetEndSize(Size*4)
					particle:SetRoll(math.random(0, 360))
					particle:SetRollDelta(math.Rand(-2, 2))
					particle:SetAirResistance(192*alp)
					particle:SetGravity(Vector(0, 0, 16) + VectorRand():GetNormalized()*8)
					particle:SetColor(255, 255, 255)
					particle:SetCollide(false)
					particle:SetLighting(false)
				end
			end
		end
	end
end

