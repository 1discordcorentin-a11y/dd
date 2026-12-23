-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_gign_helico/cl_init.lua






include("shared.lua")

local MAT_LUEUR = Material("sprites/light_glow02_add")
local MAT_FLOU = Material("kaven/helico/rotor_flou")
local SON = "kaven/helico/rotor_ec135.wav"
local COUL_FLOU = Color(255, 255, 255, 255)
local TOURS_ROTOR, TOURS_QUEUE = 1300, 2700

function ENT:Initialize()
	self.decalage = math.Rand(0, 1)
end

local function modeleClient(chemin)
	local m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if IsValid(m) then m:SetNoDraw(true) end
	return m
end

function ENT:Preparer()
	if not IsValid(self.rotor) then self.rotor = modeleClient(self.ModeleRotor) end
	if not IsValid(self.rotorQueue) then self.rotorQueue = modeleClient(self.ModeleRotorQueue) end
	if not self.son then
		self.son = CreateSound(self, SON)
		if self.son then
			self.son:SetSoundLevel(100)
			self.son:PlayEx(1, 100)
		end
	end
end

function ENT:Think()
	self:Preparer()

	if self.son and not self.son:IsPlaying() then self.son:PlayEx(1, 100) end
	if self.son then
		local v = self:GetVelocity():Length()
		self.son:ChangePitch(96 + math.min(8, v / 260), 0.5)
		self.son:ChangeVolume(self:Opacite(), 0.2)
	end
end


function ENT:Tours()
	local t = RealTime() + (self.decalage or 0)
	return (t * TOURS_ROTOR) % 360, (t * TOURS_QUEUE) % 360
end

function ENT:Draw()
	self:Preparer()
	local op = self:Opacite()
	if op <= 0.01 then return end
	if op < 1 then render.SetBlend(op) end
	self:DrawModel()
	local _, tq = self:Tours()
	if IsValid(self.rotorQueue) then
		local a = self:GetAngles()
		a:RotateAroundAxis(a:Right(), tq)
		self.rotorQueue:SetPos(self:LocalToWorld(self.PosRotorQueue))
		self.rotorQueue:SetAngles(a)
		self.rotorQueue:SetupBones()
		self.rotorQueue:DrawModel()
	end
	if op < 1 then render.SetBlend(1) end
end

function ENT:DrawTranslucent()
	local op = self:Opacite()
	if op <= 0.01 then return end
	local tour = self:Tours()

	if IsValid(self.rotor) then
		local a = self:GetAngles()
		a:RotateAroundAxis(a:Up(), tour)
		self.rotor:SetPos(self:LocalToWorld(self.PosRotor))
		self.rotor:SetAngles(a)
		self.rotor:SetupBones()
		render.SetBlend(0.5 * op)
		self.rotor:DrawModel()
		render.SetBlend(1)
	end

	local centre = self:LocalToWorld(self.PosDisque)
	local haut = self:GetUp()
	local d = self.RayonRotor * 2
	COUL_FLOU.a = math.floor(255 * op)
	render.SetMaterial(MAT_FLOU)
	render.DrawQuadEasy(centre, haut, d, d, COUL_FLOU, tour)
	render.DrawQuadEasy(centre, -haut, d, d, COUL_FLOU, -tour)

	local t = CurTime()
	render.SetMaterial(MAT_LUEUR)
	if op < 0.5 then return end
	for _, f in ipairs(self.Feux) do
		local allume = true
		if not f.fixe then

			local ph = (t + (f.eclat or 0)) % (f.flash and 1.2 or 1)
			allume = ph < 0.09 or (f.flash == true and ph > 0.2 and ph < 0.27)
		end
		if allume then
			local p = self:LocalToWorld(f.pos)
			render.DrawSprite(p, f.taille, f.taille, f.couleur)
			if not f.fixe then render.DrawSprite(p, f.taille * 0.35, f.taille * 0.35, color_white) end
		end
	end
	if KvnPolice and KvnPolice.HelicoDessinerFaisceau then KvnPolice.HelicoDessinerFaisceau(self) end
end

function ENT:OnRemove()
	if IsValid(self.rotor) then self.rotor:Remove() end
	if IsValid(self.rotorQueue) then self.rotorQueue:Remove() end
	self.rotor, self.rotorQueue = nil, nil
	if self.son then self.son:Stop() self.son = nil end
end

