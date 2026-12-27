-- oink.industries
-- lua source: lua/fireworks_show/sh_estrellita.lua
local F = FUEGOS
local DURA = 45

local SWEP = {Primary = {}, Secondary = {}}
SWEP.Base = "weapon_base"
SWEP.PrintName = "Sparkler"
SWEP.Author = "TEM4S"
SWEP.Category = "Fireworks"
SWEP.Spawnable = true
SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/c_stunstick.mdl"
SWEP.WorldModel = F.RUTA .. "varita.mdl"
SWEP.ViewModelFOV = 58
SWEP.Slot, SWEP.SlotPos = 5, 8
SWEP.DrawAmmo, SWEP.DrawCrosshair = false, false
SWEP.Primary.ClipSize, SWEP.Primary.DefaultClip, SWEP.Primary.Automatic, SWEP.Primary.Ammo = -1, -1, false, "none"
SWEP.Secondary.ClipSize, SWEP.Secondary.DefaultClip, SWEP.Secondary.Automatic, SWEP.Secondary.Ammo = -1, -1, false, "none"

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "Prendida")
end

function SWEP:Initialize()
	self:SetHoldType("melee")
end

function SWEP:Arde()
	local t = self:GetPrendida()
	return t > 0 and CurTime() - t < DURA
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + .55)

	if (!self:Arde()) then
		if (SERVER) then
			self:SetPrendida(CurTime())
			self:EmitSound("fireworks_show/prende.wav", 66, math.random(96, 108))
		end
		return
	end

	self:SendWeaponAnim(ACT_VM_MISSCENTER)
	self:GetOwner():SetAnimation(PLAYER_ATTACK1)
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Holster()
	if (CLIENT) then self:Calla() end
	return true
end

if (SERVER) then
	function SWEP:Think()
		if (self:GetPrendida() > 0 and !self:Arde()) then
			self:SetPrendida(0)
			if (!F.Reusable()) then self:GetOwner():StripWeapon(self:GetClass()) end
		end
	end
else
	local C, T = F.C, F.C.T
	local rand, max, min = math.Rand, math.max, math.min
	local TRAZO = 1.25
	local HALO, NARANJA, CLARO = Material("fireworks_show/halo"), Color(255, 176, 84), Color(255, 246, 224)
	SWEP.WepSelectIcon = surface.GetTextureID("weapons/swep")

	function SWEP:Calla()
		if (self.lazo) then self.lazo:Stop() self.lazo = nil end
	end

	function SWEP:OnRemove() self:Calla() end

	function SWEP:Punta(m)
		local u = self:Arde() and (CurTime() - self:GetPrendida()) / DURA or 0
		return m:GetTranslation() + m:GetUp() * (13.4 - 10 * u)
	end

	local function EnMano(ent, pos, ang)
		local h = ent:LookupBone("ValveBiped.Bip01_R_Hand")
		local m = h and ent:GetBoneMatrix(h)
		if (!m) then return end
		m:Translate(pos)
		m:Rotate(ang)
		return m
	end

	SWEP.VistaPos, SWEP.VistaAng = Vector(3.4, 1.3, -2), Angle(0, 0, 180)
	SWEP.ManoPos, SWEP.ManoAng = Vector(3.2, 1.2, -1), Angle(0, 0, 180)

	function SWEP:PreDrawViewModel(vm)
		render.SetBlend(0)
	end

	function SWEP:PostDrawViewModel(vm)
		render.SetBlend(1)
		local m = EnMano(vm, self.VistaPos, self.VistaAng)
		if (!m) then return end
		C.Pone("varita", m:GetTranslation(), m:GetAngles())

		local p = self:Punta(m)
		local v = render.GetViewSetup()
		local ojo, ang = v.origin, v.angles
		local dir = p - ojo
		local f, r, u = dir:Dot(ang:Forward()), dir:Dot(ang:Right()), dir:Dot(ang:Up())
		local k = math.tan(math.rad(v.fov_unscaled or v.fov) / 2) / math.tan(math.rad(v.fovviewmodel_unscaled or v.fovviewmodel) / 2)
		self.punta = ojo + ang:Forward() * f + ang:Right() * r * k + ang:Up() * u * k
		self.punta_t = CurTime()

		if (self:Arde()) then
			render.SetMaterial(HALO)
			render.DrawSprite(p, 7.5 * rand(.8, 1.15), 7.5 * rand(.8, 1.15), NARANJA)
			render.DrawSprite(p, 2.6, 2.6, CLARO)
		end
	end

	hook.Add("PreDrawPlayerHands", "fireworks_show", function(_, _, _, wep)
		if (IsValid(wep) and wep:GetClass() == "fireworks_sparkler") then render.SetBlend(1) end
	end)

	function SWEP:DrawWorldModel()
		local ply = self:GetOwner()
		if (!IsValid(ply)) then self:DrawModel() return end
		local m = EnMano(ply, self.ManoPos, self.ManoAng)
		if (!m) then return end
		C.Pone("varita", m:GetTranslation(), m:GetAngles())
		self.punta, self.punta_t = self:Punta(m), CurTime()
	end

	function SWEP:Chispea()
		local ahora = CurTime()
		self.trazo = self.trazo or {}
		local L = self.trazo
		while (L[1] and ahora - L[1].t > TRAZO) do table.remove(L, 1) end

		if (!self:Arde() or !self.punta or ahora - self.punta_t > .1) then self:Calla() return end
		if (!self.lazo) then
			self.lazo = CreateSound(self, "fireworks_show/estrellita.wav")
			self.lazo:SetSoundLevel(66)
			self.lazo:PlayEx(.7 * GetConVar("fireworks_volume"):GetFloat(), 100)
		end

		local p = self.punta
		local u = L[#L]
		if (!u or u.p:DistToSqr(p) > .2 or ahora - u.t > .05) then L[#L + 1] = {t = ahora, p = Vector(p)} end

		self.debe = (self.debe or 0) + 420 * min(FrameTime(), .05)
		while (self.debe >= 1) do
			self.debe = self.debe - 1
			local v = VectorRand():GetNormalized() * rand(30, 125)
			C.Chispa(p.x, p.y, p.z, v.x, v.y, v.z, rand(.08, .3), rand(.07, .15), 255, rand(190, 240), 140, 4, 120, .03)
		end
		if (ahora > (self.humo or 0)) then self.humo = ahora + .2 C.Humo(p, 5, 1.6, 255, 224, 190, 16, 14) end

		if (GetConVar("fireworks_lights"):GetBool()) then
			local l = DynamicLight(self:EntIndex())
			if (l) then l.pos, l.r, l.g, l.b, l.brightness, l.size, l.decay, l.dietime = p, 255, 196, 110, 1.6 * rand(.8, 1.1), 230, 900, ahora + .1 end
		end
	end

	hook.Add("Think", "fireworks_sparkler", function()
		for _, w in ipairs(ents.FindByClass("fireworks_sparkler")) do if (w.Chispea) then w:Chispea() end end
	end)

	C.Trazos = function(Raya, Punto, ex, ey, ez)
		local ahora = CurTime()
		for _, w in ipairs(ents.FindByClass("fireworks_sparkler")) do
			local L = w.trazo
			if (L and L[1]) then
				for i = #L, 2, -1 do
					local a, b = L[i], L[i - 1]
					local p, q = a.p, b.p
					local ea, eb = max(1 - (ahora - a.t) / TRAZO, 0) ^ 1.5, max(1 - (ahora - b.t) / TRAZO, 0) ^ 1.5
					local h = p - q
					local s = h:Cross(p - Vector(ex, ey, ez))
					if (a.t - b.t < .2 and s:LengthSqr() > .0001) then
						s:Normalize()
						Raya(p.x, p.y, p.z, .75 * (.4 + .6 * ea), q.x, q.y, q.z, .75 * (.4 + .6 * eb), s.x, s.y, s.z, 255 * ea, 190 * ea, 96 * ea, 255 * eb, 190 * eb, 96 * eb)
					end
				end
				if (w:Arde() and w.punta and ahora - w.punta_t < .1) then
					local p = w.punta
					Punto(p.x, p.y, p.z, rand(4.4, 6.2), 255, 188, 96)
					Punto(p.x, p.y, p.z, rand(1.1, 1.7), 255, 246, 220)
				end
			end
		end
	end

	function SWEP:DrawHUD()
		if (self.visto) then return end
		self.ayuda = self.ayuda or CurTime()
		if (self:Arde() and CurTime() - self:GetPrendida() > 6) then self.visto = true end
		draw.SimpleTextOutlined(T(self:Arde() and "est_dibuja" or "est_prende"), "fireworks_hud2", ScrW() / 2, ScrH() * .86, color_white, 1, 1, 1, color_black)
	end
end

weapons.Register(SWEP, "fireworks_sparkler")

