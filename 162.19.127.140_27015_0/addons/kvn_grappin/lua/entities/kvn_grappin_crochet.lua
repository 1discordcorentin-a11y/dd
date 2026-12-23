-- oink.industries
-- lua source: addons/kvn_grappin/lua/entities/kvn_grappin_crochet.lua




AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Crochet du grappin"
ENT.Author = "KAVEN"
ENT.Spawnable = false
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

local G = KvnGrappin

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Tireur")
	self:NetworkVar("Entity", 1, "Arme")
	self:NetworkVar("Bool", 0, "Plante")
	self:NetworkVar("Int", 0, "Sens")
end

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/Items/combine_rifle_ammo01.mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)

		self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
		self:DrawShadow(false)
		self.Ne = CurTime()
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then
			phys:SetMass(50)
			phys:Wake()
		end
	end


	function ENT:Relacher()
		self.Relache = true
	end

	function ENT:PhysicsCollide(data)
		if self.APlanter or self:GetPlante() then return end

		if data.HitEntity ~= game.GetWorld() then return end

		local dir = data.OurOldVelocity:GetNormalized()
		local tr = util.TraceLine({ start = data.HitPos - dir * 16, endpos = data.HitPos + dir * 16, mask = MASK_SOLID_BRUSHONLY })
		if tr.HitSky then
			self.Retirer = true
			return
		end

		self.APlanter = { pos = data.HitPos, ang = data.HitNormal:Angle() + Angle(-90, 0, 0) }
	end

	function ENT:Think()
		local ply, arme = self:GetTireur(), self:GetArme()

		if self.Retirer or not (IsValid(ply) and ply:Alive() and IsValid(arme) and ply:GetActiveWeapon() == arme) then
			self:Remove()
			return
		end

		if self.APlanter then
			local p = self.APlanter
			self.APlanter = nil
			self:SetPos(p.pos)
			self:SetAngles(p.ang)
			local phys = self:GetPhysicsObject()
			if IsValid(phys) then phys:EnableMotion(false) end
			self:SetPlante(true)
			self:EmitSound("kvn_grappin.plante")
		end

		local pos = self:GetPos()
		local dist = ply:GetPos():Distance(pos)
		if not self:GetPlante() then
			if CurTime() - self.Ne > G.VolMax or dist > G.PorteeMax then self:Remove() return end
		elseif self.Relache then
			if not self.Cible then
				self.Cible = math.Clamp(dist, 1, G.PorteeMax)
				self.Derniere = dist
			end


			local signe = dist > self.Derniere and 1 or (dist < self.Derniere and -1 or 0)
			self.Derniere = dist
			local comp = math.min(ply:GetVelocity():Length(), G.Amorti) * signe
			local f = math.max(dist - self.Cible + comp, 0)
			if f > 0 then ply:SetVelocity((pos - ply:GetPos()):GetNormalized() * G.Traction * f) end
		end

		self:NextThink(CurTime())
		return true
	end


	function ENT:Treuil(sens)
		if self:GetSens() ~= sens then self:SetSens(sens) end
		if sens == 0 or not self.Cible then return end
		self.Cible = math.Clamp(self.Cible - G.VitesseTreuil * sens, 1, G.PorteeMax)
	end
end

if CLIENT then
	local CORDE = Material("cable/cable2")
	local BLANC = Color(255, 255, 255)
	local echelle = function(s) local m = Matrix() m:Scale(Vector(s, s, s)) return m end


	function ENT:CreerModeles()
		self.Crochets = ClientsideModel("models/props_junk/meathook001a.mdl", RENDERGROUP_OPAQUE)
		self.Crochets:EnableMatrix("RenderMultiply", echelle(0.3))
		self.Crochets:SetNoDraw(true)
		self.Culot = ClientsideModel("models/Items/combine_rifle_ammo01.mdl", RENDERGROUP_OPAQUE)
		self.Culot:EnableMatrix("RenderMultiply", echelle(0.5))
		self.Culot:SetNoDraw(true)
	end


	local function depart(ply, arme)
		if IsValid(arme) and ply:GetActiveWeapon() == arme then
			local a
			if arme:IsCarriedByLocalPlayer() and ply:GetViewEntity() == ply and not ply:ShouldDrawLocalPlayer() then
				local vm = ply:GetViewModel()
				a = IsValid(vm) and vm:GetAttachment(1)
			else
				a = arme:GetAttachment(1)
			end
			if a then return a.Pos end
		end
		return ply:GetShootPos()
	end

	function ENT:Draw()
		if not (IsValid(self.Culot) and IsValid(self.Crochets)) then self:CreerModeles() end
		self.Culot:SetRenderOrigin(self:LocalToWorld(Vector(0, 0, 3)))
		self.Culot:SetRenderAngles(self:GetAngles())
		self.Culot:DrawModel()
		local pos, ang = Vector(0, -1.75, 6), Angle(180, 0, 0)
		for _ = 1, 3 do
			self.Crochets:SetRenderOrigin(self:LocalToWorld(pos))
			self.Crochets:SetRenderAngles(self:LocalToWorldAngles(ang))
			self.Crochets:SetupBones()
			self.Crochets:DrawModel()
			ang:RotateAroundAxis(Vector(0, 0, 1), 120)
			pos:Rotate(Angle(0, 120, 0))
		end

		local ply = self:GetTireur()
		if not IsValid(ply) then return end
		local de = depart(ply, self:GetArme())
		self:SetRenderBoundsWS(self:GetPos(), de, Vector(8, 8, 8))
		render.SetMaterial(CORDE)
		render.DrawBeam(self:GetPos(), de, 1, 1, 1, BLANC)
	end



	function ENT:Think()
		local sens = self:GetSens()
		if sens ~= 0 then
			local ply = self:GetTireur()
			if not self.Treuil and IsValid(ply) then
				self.Treuil = CreateSound(ply, "ambient/tones/fan2_loop.wav")
				self.Treuil:SetSoundLevel(70)
			end
			if self.Treuil and not self.Treuil:IsPlaying() then self.Treuil:Play() end
		elseif self.Treuil and self.Treuil:IsPlaying() then
			self.Treuil:Stop()
		end
	end

	function ENT:OnRemove()
		if self.Treuil then self.Treuil:Stop() self.Treuil = nil end
		if IsValid(self.Culot) then self.Culot:Remove() end
		if IsValid(self.Crochets) then self.Crochets:Remove() end
	end
end

