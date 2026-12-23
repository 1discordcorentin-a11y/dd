-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_drone_psig.lua










AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Drone du PSIG"
ENT.Author = "Kaven RP"
ENT.Category = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.AutomaticFrameAdvance = false

local MINS, MAXS = Vector(-22, -22, -9), Vector(22, 22, 6)
ENT.CameraLocale = Vector(9, 0, -8.5)

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Pilote")
	self:NetworkVar("Entity", 1, "Cible")
	self:NetworkVar("Int", 0, "Mode")
	self:NetworkVar("Int", 1, "Liaison")
	self:NetworkVar("Float", 0, "Batterie")
	self:NetworkVar("Float", 1, "Tangage")
	self:NetworkVar("Float", 2, "Vie")
	self:NetworkVar("Bool", 0, "Abattu")
	self:NetworkVar("Bool", 1, "EnVol")
end


function ENT:VueCamera()
	local pos = self:LocalToWorld(self.CameraLocale)
	local ang = Angle(self:GetTangage(), self:GetAngles().y, 0)
	local c = self:GetCible()
	if IsValid(c) then
		local vise = c:WorldSpaceCenter() + Vector(0, 0, 18)
		ang = (vise - pos):Angle()
	end
	return pos, ang
end

if SERVER then

	function ENT:Initialize()
		local D = KvnPolice.Config.Drone
		self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self:PhysicsInitBox(MINS, MAXS)
		self:EnableCustomCollisions(true)
		self:SetCollisionBounds(MINS, MAXS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		self:SetMode(1)
		self:SetLiaison(1)
		self:SetVie(D.vie)
		self:SetEnVol(true)
		self:SetTangage(20)
		self.voulu = Vector(0, 0, 0)
		self.entrees = { av = 0, cote = 0, haut = 0, rapide = false, t = 0 }
		self.cap = self:GetAngles().y
		self.ombre = {
			secondstoarrive = 0.25, pos = self:GetPos(), angle = Angle(0, self.cap, 0),
			maxangular = 400, maxangulardamp = 1200, maxspeed = 2000, maxspeeddamp = 6000,
			dampfactor = 0.85, teleportdistance = 0, deltatime = 0,
		}
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then
			phys:SetMass(12)
			phys:EnableGravity(false)
			phys:SetMaterial("metal")
			phys:Wake()
		end
		self:StartMotionController()
	end

	function ENT:PhysicsSimulate(phys, dt)
		if self:GetAbattu() then return end
		phys:Wake()
		local o = self.ombre
		local pos = phys:GetPos()
		local v = self.voulu
		o.pos = pos + v * o.secondstoarrive

		local r = math.rad(self.cap)
		local avant = (v.x * math.cos(r) + v.y * math.sin(r)) / 760
		local cote = (v.x * math.sin(r) - v.y * math.cos(r)) / 760
		o.angle.p = math.Clamp(avant * 14, -14, 14)
		o.angle.y = self.cap
		o.angle.r = math.Clamp(cote * 14, -14, 14)
		o.deltatime = dt
		phys:ComputeShadowControl(o)
	end

	function ENT:OnTakeDamage(dmg)
		if self:GetAbattu() then return end
		local n = dmg:GetDamage()
		if dmg:IsDamageType(DMG_CRUSH) and n < 40 then return end
		self:SetVie(math.max(0, self:GetVie() - n))
		if self:GetVie() <= 0 and KvnPolice.DroneAbattre then
			KvnPolice.DroneAbattre(self, dmg:GetAttacker())
		end
	end

	function ENT:Use(ply)
		if KvnPolice.DroneRamasser then KvnPolice.DroneRamasser(self, ply) end
	end

	function ENT:PhysicsCollide(donnees)
		if self:GetAbattu() and donnees.Speed > 80 and not self.posee then
			self.posee = true
			local e = EffectData()
			e:SetOrigin(donnees.HitPos)
			e:SetMagnitude(2)
			e:SetScale(1)
			util.Effect("ElectricSpark", e, true, true)
		end
	end

	return
end





local GRIS, NOIR, CARBONE = { 0.36, 0.37, 0.39 }, { 0.06, 0.06, 0.07 }, { 0.14, 0.14, 0.15 }
local MAT = "models/debug/debugwhite"
local PIECES = {

	{ m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(20, 13, 6), p = Vector(0, 0, 0), c = GRIS },
	{ m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(15, 10, 2.2), p = Vector(-1, 0, 3.8), c = CARBONE },
	{ m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(5, 9, 3.5), p = Vector(-11, 0, 0.5), c = NOIR },

	{ m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(3, 3, 3.5), p = Vector(8, 0, -4.2), c = NOIR },
	{ m = "models/hunter/misc/sphere025x025.mdl", t = Vector(6, 6.5, 6), p = Vector(8.5, 0, -8), c = NOIR, nacelle = true },
	{ m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(1.2, 4.2, 2.2), p = Vector(11.6, 0, -8), c = { 0.02, 0.03, 0.05 }, mat = "models/shiny", nacelle = true },

	{ m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(1.4, 1.4, 6), p = Vector(3, 6, -5), c = CARBONE },
	{ m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(1.4, 1.4, 6), p = Vector(3, -6, -5), c = CARBONE },
	{ m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(1.4, 1.4, 6), p = Vector(-5, 6, -5), c = CARBONE },
	{ m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(1.4, 1.4, 6), p = Vector(-5, -6, -5), c = CARBONE },
	{ m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(18, 1.6, 1.2), p = Vector(-1, 6, -8.2), c = CARBONE },
	{ m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(18, 1.6, 1.2), p = Vector(-1, -6, -8.2), c = CARBONE },
}

local BRAS = 19
for i, a in ipairs({ 45, 135, 225, 315 }) do
	local r = math.rad(a)
	local bx, by = math.cos(r) * BRAS, math.sin(r) * BRAS
	PIECES[#PIECES + 1] = { m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(BRAS, 2.2, 1.8),
		p = Vector(bx / 2, by / 2, 1.5), a = Angle(0, a, 0), c = CARBONE }
	PIECES[#PIECES + 1] = { m = "models/hunter/blocks/cube025x025x025.mdl", t = Vector(3.4, 3.4, 3.2),
		p = Vector(bx, by, 2.6), a = Angle(0, a, 0), c = NOIR }
	local rotor = { m = "models/xqm/helicopterrotor.mdl", t = Vector(17, 17, 0.6), p = Vector(bx, by, 4.6),
		a = Angle(0, a, 0), c = NOIR, rotor = i, sens = (i % 2 == 0) and 1 or -1 }
	PIECES[#PIECES + 1] = rotor
end

local FEUX = {
	{ p = Vector(10, 4.5, 0.5), c = Color(255, 40, 40), clignote = false },
	{ p = Vector(10, -4.5, 0.5), c = Color(60, 255, 90), clignote = false },
	{ p = Vector(-13.5, 0, 1.5), c = Color(255, 255, 255), clignote = true },
}
local MAT_FEU = Material("sprites/light_glow02_add")

local function creerPiece(self, d)
	local cs = ClientsideModel(d.m, RENDERGROUP_OPAQUE)
	if not IsValid(cs) then return nil end
	cs:SetNoDraw(true)
	local mn, mx = cs:GetModelBounds()
	local taille = mx - mn
	local ech = Vector(d.t.x / math.max(taille.x, 0.01), d.t.y / math.max(taille.y, 0.01), d.t.z / math.max(taille.z, 0.01))
	local m = Matrix()
	m:Scale(ech)
	cs:EnableMatrix("RenderMultiply", m)

	local centre = (mn + mx) * 0.5
	centre.x, centre.y, centre.z = centre.x * ech.x, centre.y * ech.y, centre.z * ech.z
	local ang = d.a or Angle(0, 0, 0)
	local dec = Vector(centre.x, centre.y, centre.z)
	dec:Rotate(ang)
	cs:SetParent(self)
	cs:SetLocalPos(d.p - dec)
	cs:SetLocalAngles(ang)
	cs:SetMaterial(d.mat or MAT)
	return { cs = cs, d = d, ang = Angle(ang.p, ang.y, ang.r), dec = dec, centre = centre }
end


KvnPolice = KvnPolice or {}
KvnPolice.DronesVus = KvnPolice.DronesVus or {}
local VUS = KvnPolice.DronesVus

function ENT:Initialize()
	self:SetRenderBounds(Vector(-40, -40, -20), Vector(40, 40, 20))
	VUS[self] = true
end

function ENT:Construire()
	self.pieces = {}
	for _, d in ipairs(PIECES) do
		local p = creerPiece(self, d)
		if p then self.pieces[#self.pieces + 1] = p end
	end
end

function ENT:Detruire()
	for _, p in ipairs(self.pieces or {}) do
		if IsValid(p.cs) then p.cs:Remove() end
	end
	self.pieces = nil
end

function ENT:OnRemove(fullUpdate)
	VUS[self] = nil
	self:Detruire()
	if self.son then self.son:Stop() self.son = nil end
	if fullUpdate then return end
end

local tmp = Vector()
function ENT:Draw()
	if not self.pieces or (self.pieces[1] and not IsValid(self.pieces[1].cs)) then self:Construire() end
	local vol = self:GetEnVol() and not self:GetAbattu()
	local tour = vol and (CurTime() * 2300) % 360 or 0
	local nacelle = self:GetTangage()
	for _, p in ipairs(self.pieces) do
		local d = p.d
		if d.rotor then

			p.ang.y = (d.a.y + tour * d.sens) % 360
			tmp:Set(p.centre)
			tmp:Rotate(p.ang)
			p.cs:SetLocalPos(d.p - tmp)
			p.cs:SetLocalAngles(p.ang)
		elseif d.nacelle then
			p.ang.p = nacelle
			tmp:Set(p.centre)
			tmp:Rotate(p.ang)
			p.cs:SetLocalPos(d.p - tmp)
			p.cs:SetLocalAngles(p.ang)
		end
		local c = d.c
		render.SetColorModulation(c[1], c[2], c[3])
		p.cs:DrawModel()
	end
	render.SetColorModulation(1, 1, 1)
end

function ENT:DrawTranslucent()
	self:Draw()
end


hook.Add("PostDrawTranslucentRenderables", "kvn_drone_feux", function(profondeur, ciel)
	if profondeur or ciel then return end
	for e in pairs(VUS) do
		if not IsValid(e) then
			VUS[e] = nil
		elseif e:GetEnVol() and not e:GetAbattu() and not e:IsDormant() then
			render.SetMaterial(MAT_FEU)
			for _, f in ipairs(FEUX) do
				if not f.clignote or (CurTime() % 1.2) < 0.08 then
					render.DrawSprite(e:LocalToWorld(f.p), f.clignote and 22 or 9, f.clignote and 22 or 9, f.c)
				end
			end
		end
	end
end)


function ENT:Think()
	local vol = self:GetEnVol() and not self:GetAbattu()
	if vol and not self.son then
		self.son = CreateSound(self, "npc/manhack/mh_engine_loop1.wav")
		self.son:SetSoundLevel(72)
		self.son:PlayEx(0.55, 70)
	elseif not vol and self.son then
		self.son:FadeOut(0.6)
		self.son = nil
	end
	if self.son then
		local v = self:GetVelocity():Length()
		self.son:ChangePitch(math.Clamp(68 + v / 40, 66, 92), 0.2)
	end
	self:SetNextClientThink(CurTime() + 0.2)
	return true
end

