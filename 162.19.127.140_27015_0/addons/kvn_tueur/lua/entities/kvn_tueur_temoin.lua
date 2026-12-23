-- oink.industries
-- lua source: addons/kvn_tueur/lua/entities/kvn_tueur_temoin.lua





AddCSLuaFile()

ENT.Base = "base_nextbot"
ENT.Type = "nextbot"
ENT.PrintName = "Témoin"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}


local POSES = { "idle_all_01", "idle_all_02", "idle_passive", "idle_slam", "idle_all_scared" }
local COURSE = "run_all_01"

if SERVER then
	function ENT:Initialize()
		if not self:GetModel() or self:GetModel() == "" then self:SetModel("models/player/group01/male_07.mdl") end
		self:SetHealth(KvnTueur and KvnTueur.Config.PNJ.Vie or 100)
		self:SetMaxHealth(self:Health())
		self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionGroup(COLLISION_GROUP_NPC)
		self.loco:SetDesiredSpeed(90)
		self.loco:SetAcceleration(400)
		self.loco:SetDeceleration(600)
		self.loco:SetStepHeight(18)
		self.loco:SetJumpHeight(0)
		self.peur = 0


		self:SetLagCompensated(true)
	end

	function ENT:JouerPose(nom)
		local seq = self:LookupSequence(nom)
		if seq and seq > 0 then
			self:ResetSequence(seq)
			self:SetCycle(math.Rand(0, 1))
			self:SetPlaybackRate(1)
			return true
		end
		return false
	end

	function ENT:Attendre()
		for _ = 1, #POSES do
			if self:JouerPose(POSES[math.random(#POSES)]) then break end
		end
	end


	function ENT:Fuir(de)
		local dir = (self:GetPos() - de):GetNormalized()
		dir.z = 0
		local but = self:GetPos() + dir * 900
		self.loco:SetDesiredSpeed(260)
		if not self:JouerPose(COURSE) then self:StartActivity(ACT_RUN) end
		if navmesh and navmesh.IsLoaded and navmesh.IsLoaded() then
			local chemin = Path("Follow")
			chemin:SetMinLookAheadDistance(200)
			chemin:SetGoalTolerance(40)
			chemin:Compute(self, but)
			local fin = CurTime() + 6
			while chemin:IsValid() and CurTime() < fin and self:Health() > 0 do
				chemin:Update(self)
				if self.loco:IsStuck() then self:HandleStuck() return end
				coroutine.yield()
			end
		else
			local fin = CurTime() + 4
			while CurTime() < fin and self:Health() > 0 do
				self.loco:FaceTowards(but)
				self.loco:Approach(but, 1)
				if self.loco:IsStuck() then break end
				coroutine.yield()
			end
		end
		self.loco:SetDesiredSpeed(90)
	end

	function ENT:RunBehaviour()
		self:Attendre()
		while true do
			if self.fuirDe then
				local de = self.fuirDe
				self.fuirDe = nil
				self:Fuir(de)
				self:JouerPose("idle_all_scared")
				coroutine.wait(3)
			else

				coroutine.wait(math.Rand(6, 14))
				if math.random() < 0.35 then
					local yaw = self:GetAngles().y + math.Rand(-70, 70)
					self:SetAngles(Angle(0, yaw, 0))
				end
				self:Attendre()
			end
			coroutine.yield()
		end
	end





	function ENT:OnTraceAttack(dmg, _, trace)
		self.teteTick = (istable(trace) and trace.HitGroup == HITGROUP_HEAD) and engine.TickCount() or nil
		if self.teteTick and dmg:IsBulletDamage() then dmg:ScaleDamage(2) end
	end

	function ENT:OnInjured(dmg)
		local a = dmg:GetAttacker()
		if IsValid(a) then self.fuirDe = a:GetPos() end
	end



	function ENT:OnKilled(dmg)
		if KvnTueur and KvnTueur.TemoinMort then

			local tete = self.teteTick == engine.TickCount()
			local ok, err = pcall(KvnTueur.TemoinMort, self, dmg:GetAttacker(), dmg:GetInflictor(), tete)
			if not ok then ErrorNoHalt("[kvn_tueur] témoin : " .. tostring(err) .. "\n") end
		end
		local corps = self:BecomeRagdoll(dmg)
		if IsValid(corps) then
			corps:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
			timer.Simple(30, function() if IsValid(corps) then corps:Remove() end end)
		end
	end


	function ENT:Partir()
		self:SetRenderMode(RENDERMODE_TRANSCOLOR)
		local debut = CurTime()
		local nom = "KvnTueur_Partir_" .. self:EntIndex()
		timer.Create(nom, 0.05, 30, function()
			if not IsValid(self) then timer.Remove(nom) return end
			local a = math.Clamp(1 - (CurTime() - debut) / 1.5, 0, 1)
			self:SetColor(Color(255, 255, 255, a * 255))
			if a <= 0 then self:Remove() end
		end)
	end


	hook.Add("PhysgunPickup", "KvnTueur_Temoin", function(_, e)
		if IsValid(e) and e:GetClass() == "kvn_tueur_temoin" then return false end
	end)
	hook.Add("CanTool", "KvnTueur_Temoin", function(_, tr)
		if tr and IsValid(tr.Entity) and tr.Entity:GetClass() == "kvn_tueur_temoin" then return false end
	end)
else
	function ENT:Draw()
		self:DrawModel()
	end
end

