-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/entities/kvn_ferrailleur_pnj.lua




AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Le Ferrailleur"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

local BOITE = { Vector(-16, -16, 0), Vector(16, 16, 74) }

local function modeleValide(m)
	return isstring(m) and m ~= "" and util.IsValidModel(m) and not string.find(string.lower(m), "error", 1, true)
end

local function premierModele()
	for _, m in ipairs(KvnFerrailleur.Config.ModelesPnj) do
		if modeleValide(m) then return m end
	end
	return "models/player/group03/male_07.mdl"
end

if SERVER then
	function ENT:Initialize()
		self:SetModel(premierModele())
		self:PhysicsInitBox(BOITE[1], BOITE[2])
		self:SetCollisionBounds(BOITE[1], BOITE[2])
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)

		self:EnableCustomCollisions(true)
		self:SetUseType(SIMPLE_USE)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then
			phys:EnableMotion(false)
			phys:Sleep()
		end
	end

	function ENT:Use(ply)
		if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
		if (ply.KvnFerPnjT or 0) > CurTime() then return end
		ply.KvnFerPnjT = CurTime() + 0.6
		if ply:GetPos():DistToSqr(self:GetPos()) > 160 * 160 then return end
		KvnFerrailleur.Ouvrir(ply)
	end

	function ENT:OnTakeDamage() end
	function ENT:PhysgunPickup() return false end
	function ENT:CanTool() return false end
	return
end



local SEQUENCES = { "idle_all_01", "idle_all_02" }
local SECOURS = { "idle_subtle", "idle_passive", "idle" }
local PORTEE_REGARD = 260
local PORTEE_ETIQUETTE, PORTEE_ETIQUETTE_PLEINE = 380, 320

local ENCRE = Color(10, 31, 38, 215)
local CRAIE = Color(244, 247, 243)
local LAGON = Color(127, 232, 220)
local OR = Color(255, 209, 102)
local ALERTE = Color(240, 106, 90)

surface.CreateFont("KvnFer.EtiqNom", { font = "Kaven Titre", size = 50, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnFer.EtiqEtat", { font = "Kaven Texte Fort", size = 38, weight = 400, antialias = true, extended = true })

local function modeleDe(ent)
	local m = ent:GetModel()
	if modeleValide(m) then return m end
	return premierModele()
end

local function perso(ent)
	local m = modeleDe(ent)
	local b = ent.kvnPerso
	if IsValid(b) and ent.kvnPersoModele == m then return b end
	if IsValid(b) then b:Remove() end
	b = ClientsideModel(m, RENDERGROUP_OPAQUE)
	if not IsValid(b) then return nil end
	b:SetNoDraw(true)
	ent.kvnPerso, ent.kvnPersoModele = b, m
	ent.kvnSeq, ent.kvnDebut = 1, CurTime() - math.Rand(0, 3)
	ent.kvnYaw, ent.kvnPitch = 0, 0
	local seqs = {}
	for _, nom in ipairs(SEQUENCES) do
		local s = b:LookupSequence(nom)
		if s and s >= 0 then seqs[#seqs + 1] = s end
	end
	if #seqs == 0 then
		for _, nom in ipairs(SECOURS) do
			local s = b:LookupSequence(nom)
			if s and s >= 0 then seqs[1] = s break end
		end
	end
	ent.kvnSeqs = seqs
	return b
end

local function clientProcheCalcul(ent)
	local meilleur, dm
	local tete = ent:GetPos() + Vector(0, 0, 64)
	for _, p in ipairs(player.GetAll()) do
		if p:Alive() and not p:GetNoDraw() and p:GetMoveType() ~= MOVETYPE_NOCLIP and p:GetColor().a > 0 and not (p.sam_get_nwvar and p:sam_get_nwvar("cloaked") == true) then
			local d = p:EyePos():DistToSqr(tete)
			if d < PORTEE_REGARD * PORTEE_REGARD and (not dm or d < dm)
				and (p:GetPos() - ent:GetPos()):GetNormalized():Dot(ent:GetForward()) > -0.2 then
				meilleur, dm = p, d
			end
		end
	end
	return meilleur
end





local function clientProche(ent)
	local t = RealTime()
	if ent.kvnProcheT and t < ent.kvnProcheT then
		local c = ent.kvnProche
		if c == false then return nil end
		if IsValid(c) then return c end
	end
	ent.kvnProcheT = t + 0.1
	local c = clientProcheCalcul(ent)
	ent.kvnProche = c or false
	return c
end


local function ligne()
	local F = KvnFerrailleur
	local moi = LocalPlayer()
	if not F.EstIllegal(moi) then return "Il ne parle qu'au milieu", ALERTE end
	local e = F.Moi
	if e and e.contrat then return "E · ton contrat en cours", LAGON end
	local reste = e and e.rechargeFin and e.rechargeFin - CurTime() or 0
	if reste > 0 then return "Repasse dans " .. F.Duree(reste), OR end
	return "E · ses contrats", LAGON
end

local function etiquette(ent, b)
	local d = EyePos():Distance(ent:GetPos() + Vector(0, 0, 60))
	local a = math.Clamp((PORTEE_ETIQUETTE - d) / (PORTEE_ETIQUETTE - PORTEE_ETIQUETTE_PLEINE), 0, 1)
	if a <= 0 then return end
	local haut = ent:GetPos() + Vector(0, 0, 84)
	local tete = b:LookupBone("ValveBiped.Bip01_Head1")
	local p = tete and b:GetBonePosition(tete)
	if p then haut.z = p.z + 18 end
	local nom = KvnFerrailleur.Config.NomPnj
	local etat, couleur = ligne()
	surface.SetFont("KvnFer.EtiqNom")
	local ln = surface.GetTextSize(nom)
	surface.SetFont("KvnFer.EtiqEtat")
	local le = surface.GetTextSize(etat)
	local l = math.max(ln, le) + 64
	cam.Start3D2D(haut, Angle(0, EyeAngles().y - 90, 90), 0.05)
		surface.SetAlphaMultiplier(a)
		draw.RoundedBox(26, -l / 2, -58, l, 116, ENCRE)
		draw.SimpleText(nom, "KvnFer.EtiqNom", 0, -20, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(etat, "KvnFer.EtiqEtat", 0, 26, couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	cam.End3D2D()
end

function ENT:Draw()
	local b = perso(self)
	if not IsValid(b) then
		self:DrawModel()
		return
	end
	local seqs = self.kvnSeqs
	local seq = seqs[self.kvnSeq] or seqs[1]
	if seq then
		if b:GetSequence() ~= seq then b:ResetSequence(seq) end
		local duree = math.max(b:SequenceDuration(seq), 1) * 1.35
		local c = (CurTime() - self.kvnDebut) / duree
		if c >= 1 then
			self.kvnDebut = CurTime()
			self.kvnSeq = (self.kvnSeq % math.max(#seqs, 1)) + 1
			c = 0
		end
		b:SetCycle(c % 1)
	end
	b:SetPos(self:GetPos())
	b:SetAngles(self:GetAngles())
	local cible = clientProche(self)
	local ty, tp = 0, 0
	if IsValid(cible) then
		local a = (self:WorldToLocal(cible:EyePos()) - Vector(0, 0, 64)):Angle()
		ty = math.Clamp(math.NormalizeAngle(a.y), -60, 60)
		tp = math.Clamp(math.NormalizeAngle(a.p), -30, 30)
		b:SetEyeTarget(cible:EyePos())
	else
		ty = math.sin(CurTime() * 0.23 + self:EntIndex()) * 12
		b:SetEyeTarget(b:GetPos() + self:GetForward() * 100 + Vector(0, 0, 64))
	end
	local k = math.min(1, FrameTime() * 3)
	self.kvnYaw = self.kvnYaw + (ty - self.kvnYaw) * k
	self.kvnPitch = self.kvnPitch + (tp - self.kvnPitch) * k
	b:SetPoseParameter("head_yaw", self.kvnYaw)
	b:SetPoseParameter("head_pitch", self.kvnPitch)
	b:SetPoseParameter("aim_yaw", self.kvnYaw * 0.25)
	b:InvalidateBoneCache()
	b:SetupBones()
	b:DrawModel()
	if EyePos():DistToSqr(self:GetPos()) < PORTEE_ETIQUETTE * PORTEE_ETIQUETTE then etiquette(self, b) end
	if not self.kvnBornes then
		self.kvnBornes = true
		self:SetRenderBounds(Vector(-24, -24, 0), Vector(24, 24, 96))
	end
end

function ENT:OnRemove()
	if IsValid(self.kvnPerso) then self.kvnPerso:Remove() end
	self.kvnPerso = nil
end

