-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/entities/lbdh_bouclier_mg.lua
-- Bouclier de MG pare-balles (13/12), pose par autorun/lbdh_mg_vehicules.lua sur les vehicules de LBDH_MG.Boucliers.
--
-- Entite invisible, enfant du vehicule, posee au pivot de l'affut, sans physique : elle ne pese rien et ne touche
-- ni le vehicule ni le sol. Sa collision est calculee en Lua (EnableCustomCollisions + TestCollision) : une boite
-- orientee par aile du bouclier, tournee du lacet de la MG. (SOLID_OBB n'est pas fini dans le moteur : au banc,
-- ses boites inclinees arretaient les traces jusqu'a 15 u a cote des ailes.)
-- Groupe COLLISION_GROUP_DEBRIS : seules les traces qui demandent CONTENTS_DEBRIS la voient, c'est-a-dire les balles
-- (MASK_SHOT, MASK_SHOT_HULL : armes des joueurs, MG Gredwitch). Les deplacements des joueurs (MASK_PLAYERSOLID),
-- la vue, l'usage (E) et la physique passent au travers.
-- Les MG du vehicule qui la porte l'ignorent (ajoutee a son FILTER Gredwitch).

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bouclier de MG"
ENT.Author = "LBDH"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

local RAYON = 26 -- boite englobante (repere du monde) autour du pivot : ailes a moins de 24 u du pivot

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Cle")   -- classe du vehicule (LBDH_MG.Boucliers)
	self:NetworkVar("Float", 0, "Lacet")  -- lacet de la MG, degres
end

function ENT:Initialize()
	self:SetSolid(SOLID_BBOX)
	self:SetMoveType(MOVETYPE_NONE)
	self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	self:SetCollisionBounds(Vector(-RAYON, -RAYON, -RAYON), Vector(RAYON, RAYON, RAYON))
	self:EnableCustomCollisions(true)
	self:DrawShadow(false)
	if SERVER then
		self:SetNoDraw(true)
		self:SetUseType(SIMPLE_USE)
	end
end

----------------------------------------------------------------------------
-- Collision : rayon (ou boite de balle) contre les ailes, dans le repere du vehicule
----------------------------------------------------------------------------
local cache = {} -- [cle][lacet] = ailes tournees { centre, axes, demi }

local function Ailes(cle, lacet)
	local cfg = LBDH_MG and LBDH_MG.Boucliers and LBDH_MG.Boucliers[cle]
	if not cfg then return end
	local parCle = cache[cle]
	if not parCle then parCle = {} cache[cle] = parCle end
	local q = math.Round(lacet, 1)
	local t = parCle[q]
	if t then return t end
	t = {}
	local rot = Angle(0, q, 0)
	for i, aile in ipairs(cfg.ailes) do
		local c, f, u = Vector(aile.c), Vector(aile.f), Vector(aile.u)
		c:Rotate(rot)
		f:Rotate(rot)
		u:Rotate(rot)
		t[i] = { centre = cfg.pivot + c, axes = { f, u:Cross(f), u }, demi = { aile.d.x, aile.d.y, aile.d.z } }
	end
	if table.Count(parCle) > 400 then parCle = {} cache[cle] = parCle end
	parCle[q] = t
	return t
end

-- intersection segment o -> o + d (d non normalise) / boite orientee ; rend t (0..1) et la normale d'entree
local function SegmentBoite(o, d, b, gonfle)
	local tmin, tmax, normale = 0, 1, nil
	local p = b.centre - o
	for i = 1, 3 do
		local a = b.axes[i]
		local h = b.demi[i] + (gonfle and (math.abs(a.x) * gonfle.x + math.abs(a.y) * gonfle.y + math.abs(a.z) * gonfle.z) or 0)
		local e = a:Dot(p)
		local f = a:Dot(d)
		if math.abs(f) < 1e-9 then
			if math.abs(e) > h then return end
		else
			local t1, t2 = (e - h) / f, (e + h) / f
			if t1 > t2 then t1, t2 = t2, t1 end
			if t1 > tmin then
				tmin = t1
				normale = f > 0 and -a or a
			end
			if t2 < tmax then tmax = t2 end
			if tmin > tmax then return end
		end
	end
	return tmin, normale
end

function ENT:TestCollision(debut, delta, isbox, extents, mask)
	if mask and bit.band(mask, CONTENTS_DEBRIS) == 0 then return end
	local veh = self:GetParent()
	if not IsValid(veh) then return end
	local ailes = Ailes(self:GetCle(), self:GetLacet())
	if not ailes then return end

	local o = veh:WorldToLocal(debut)
	local d = veh:WorldToLocal(debut + delta) - o
	local meilleur, nMeilleur
	for _, b in ipairs(ailes) do
		local t, n = SegmentBoite(o, d, b, isbox and extents or nil)
		if t and (not meilleur or t < meilleur) then meilleur, nMeilleur = t, n end
	end
	if not meilleur then return end

	local normale
	if nMeilleur then
		normale = Vector(nMeilleur)
		normale:Rotate(veh:GetAngles())
	else
		normale = -delta:GetNormalized()
	end
	return { HitPos = debut + delta * meilleur, Fraction = meilleur, Normal = normale }
end

if SERVER then
	local function Ajouter(t, e)
		if not istable(t) then return false end
		for _, v in ipairs(t) do
			if v == e then return true end
		end
		t[#t + 1] = e
		return true
	end

	function ENT:Think()
		local veh = self:GetParent()
		if not IsValid(veh) then
			self:Remove()
			return
		end

		local lacet = veh:GetPoseParameter(self.Pose or "w0_yaw") or 0 -- serveur : en degres
		if lacet ~= self:GetLacet() then self:SetLacet(lacet) end

		-- FILTER Gredwitch : construit a l'init du vehicule, apres nous ; on s'y ajoute des qu'il existe
		if not self.filtre and CurTime() >= (self.prochainFiltre or 0) then
			self.prochainFiltre = CurTime() + 1
			if Ajouter(veh.FILTER, self) then
				Ajouter(veh.filterEntities, self)
				self.filtre = true
			end
		end

		self:NextThink(CurTime())
		return true
	end

	-- une balle sur le bouclier s'arrete la : etincelle et ricochet, rien ne passe au tireur ni au vehicule
	function ENT:OnTakeDamage(dmg)
		if not (dmg:IsBulletDamage() or dmg:IsDamageType(DMG_BUCKSHOT)) then return end
		if (self.prochainEffet or 0) > CurTime() then return end
		self.prochainEffet = CurTime() + 0.05
		local pos = dmg:GetDamagePosition()
		local force = dmg:GetDamageForce()
		local e = EffectData()
		e:SetOrigin(pos)
		e:SetNormal(force:IsZero() and self:GetForward() or -force:GetNormalized())
		e:SetMagnitude(1)
		e:SetScale(1)
		e:SetRadius(2)
		util.Effect("MetalSpark", e, true, true)
		sound.Play("physics/metal/metal_solid_impact_bullet" .. math.random(1, 4) .. ".wav", pos, 75, math.random(95, 105), 0.8)
	end

	-- E sur le bouclier = E sur le vehicule (si une trace d'usage le prend)
	function ENT:Use(activator, caller, useType, value)
		local veh = self:GetParent()
		if IsValid(veh) and isfunction(veh.Use) then
			veh:Use(activator, caller, useType, value)
		end
	end

	function ENT:UpdateTransmitState()
		return TRANSMIT_PVS
	end
else
	function ENT:Draw() end
	function ENT:DrawTranslucent() end

	-- cote client : s'ajouter aussi au FILTER du vehicule (viseur et balles predites de son tireur)
	function ENT:Think()
		if self.filtre or CurTime() < (self.prochainFiltre or 0) then return end
		self.prochainFiltre = CurTime() + 1
		local veh = self:GetParent()
		if not (IsValid(veh) and istable(veh.FILTER)) then return end
		for _, v in ipairs(veh.FILTER) do
			if v == self then self.filtre = true return end
		end
		veh.FILTER[#veh.FILTER + 1] = self
		if istable(veh.filterEntities) then veh.filterEntities[#veh.filterEntities + 1] = self end
		self.filtre = true
	end
end

