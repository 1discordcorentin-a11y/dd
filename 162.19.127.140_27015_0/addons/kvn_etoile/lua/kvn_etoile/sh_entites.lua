-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/sh_entites.lua







local E = KvnEtoile
local C = E.Config



for _, r in ipairs(E.Lieux and E.Lieux.rideaux or {}) do
	if r.caisson and r.nom then C.Modeles["caisson_" .. r.nom] = { r.caisson } end
end

local function base(nom, imprimable)
	local ENT = {}
	ENT.Type = "anim"
	ENT.Base = "base_anim"
	ENT.PrintName = imprimable or nom
	ENT.Spawnable = false
	ENT.AdminOnly = true
	ENT.KvnEtoile = true
	ENT.RenderGroup = RENDERGROUP_OPAQUE
	return ENT
end


local function modeler(self, cle, solide)
	local m = E.Modele(cle)
	if not m then return false end
	self:SetModel(m)
	if solide then
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_VPHYSICS)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:EnableMotion(false) end
	else
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_NONE)
	end
	return true
end
E.Modeler = modeler




local DECOR = base("kvn_etoile_decor", "Décor du casse")
function DECOR:SetupDataTables()
	self:NetworkVar("String", 0, "Cle")
end
if SERVER then
	function DECOR:Initialize()
		if not modeler(self, self.KvnCle or self:GetCle(), self.KvnSolide ~= false) then
			self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
			self:SetNoDraw(true)
			self:SetSolid(SOLID_NONE)
		end
		self:SetCle(self.KvnCle or "")
	end
	function DECOR:OnTakeDamage() end
end
scripted_ents.Register(DECOR, "kvn_etoile_decor")





local RIDEAU = base("kvn_etoile_rideau", "Rideau de fer")
RIDEAU.RenderGroup = RENDERGROUP_BOTH
function RIDEAU:SetupDataTables()
	self:NetworkVar("Float", 0, "Debut")
	self:NetworkVar("Float", 1, "Duree")
	self:NetworkVar("Bool", 0, "Saute")
	self:NetworkVar("Vector", 0, "BMin")
	self:NetworkVar("Vector", 1, "BMax")
end

function RIDEAU:Ferme()
	if self:GetSaute() then return 0 end
	local d = self:GetDebut()
	if d <= 0 then return 0 end
	return math.Clamp((CurTime() - d) / math.max(0.1, self:GetDuree()), 0, 1)
end
if SERVER then



	function RIDEAU:UpdateTransmitState() return TRANSMIT_ALWAYS end
	function RIDEAU:Initialize()
		self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self:DrawShadow(false)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_NONE)
		self:SetCollisionGroup(COLLISION_GROUP_NONE)
		self.KvnDernier = -1
	end
	function RIDEAU:Poser(bmin, bmax)
		self:SetBMin(bmin)
		self:SetBMax(bmax)
		local centre = (bmin + bmax) / 2
		centre.z = bmax.z
		self:SetPos(centre)
		self:SetAngles(angle_zero)
	end
	function RIDEAU:Descendre(duree)
		self:SetSaute(false)
		self:SetDuree(duree)
		self:SetDebut(CurTime())
		self:NextThink(CurTime())
	end
	function RIDEAU:Lever()
		self:SetDebut(0)
		self:SetSaute(false)
		self:SetSolid(SOLID_NONE)
		self.KvnDernier = -1
	end
	function RIDEAU:Sauter()
		self:SetSaute(true)
		self:SetSolid(SOLID_NONE)
		self.KvnDernier = -1
	end
	function RIDEAU:Think()
		local f = self:Ferme()
		local f8 = math.floor(f * 40) / 40
		if f8 ~= self.KvnDernier then
			self.KvnDernier = f8
			local bmin, bmax = self:GetBMin(), self:GetBMax()
			local h = (bmax.z - bmin.z) * f8
			if h < 8 then
				self:SetSolid(SOLID_NONE)
			else
				local pos = self:GetPos()
				self:SetSolid(SOLID_BBOX)
				self:SetCollisionBounds(Vector(bmin.x - pos.x, bmin.y - pos.y, -h), Vector(bmax.x - pos.x, bmax.y - pos.y, 0))
			end
		end
		if f > 0 and f < 1 then
			self:NextThink(CurTime() + 0.1)
			return true
		end
	end
	function RIDEAU:OnTakeDamage() end
	function RIDEAU:UpdateTransmitState() return TRANSMIT_ALWAYS end
else

	function RIDEAU:Draw() end
	function RIDEAU:DrawTranslucent() end
end
scripted_ents.Register(RIDEAU, "kvn_etoile_rideau")



local CERVEAU = base("kvn_etoile_cerveau", "Le Cerveau")
CERVEAU.AutomaticFrameAdvance = true
if SERVER then
	function CERVEAU:Initialize()
		self:SetModel(E.Modele("cerveau") or "models/player/kleiner.mdl")
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionBounds(Vector(-14, -14, 0), Vector(14, 14, 72))
		self:SetUseType(SIMPLE_USE)
		local seq = self:LookupSequence("idle_all_01")
		if seq and seq >= 0 then self:ResetSequence(seq) end
	end
	function CERVEAU:Think()
		self:NextThink(CurTime() + 0.1)
		return true
	end
	function CERVEAU:OnTakeDamage() end
end
scripted_ents.Register(CERVEAU, "kvn_etoile_cerveau")






local PORTE = base("kvn_etoile_porte", "Porte du coffre")
PORTE.RenderGroup = RENDERGROUP_BOTH
function PORTE:SetupDataTables()
	self:NetworkVar("Vector", 0, "Charniere")
	self:NetworkVar("Bool", 0, "Ouverte")
end
if SERVER then
	function PORTE:Initialize()
		if not modeler(self, "porte_battant", true) then
			self:SetModel("models/props_lab/blastdoor001c.mdl")
			self:PhysicsInit(SOLID_VPHYSICS)
			self:SetMoveType(MOVETYPE_NONE)
		end
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:EnableMotion(false) end
	end
	function PORTE:Ouvrir()
		self:SetOuverte(true)
		self:SetNotSolid(true)
	end
	function PORTE:Fermer()
		self:SetOuverte(false)
		self:SetNotSolid(false)
	end
	function PORTE:OnTakeDamage() end
	function PORTE:UpdateTransmitState() return TRANSMIT_PVS end
end
scripted_ents.Register(PORTE, "kvn_etoile_porte")



local PIECE = base("kvn_etoile_piece", "Butin")
function PIECE:SetupDataTables()
	self:NetworkVar("Int", 0, "Valeur")
	self:NetworkVar("String", 0, "Genre")
end
if SERVER then
	function PIECE:Initialize()
		local genre = self:GetGenre() ~= "" and self:GetGenre() or "liasse"
		self:SetModel(E.Modele(genre) or "models/props/cs_assault/money.mdl")
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:DrawShadow(false)
	end
	function PIECE:OnTakeDamage() end
end
scripted_ents.Register(PIECE, "kvn_etoile_piece")



local ETOILE = base("kvn_etoile_etoile", "L'Étoile")
ETOILE.RenderGroup = RENDERGROUP_BOTH
function ETOILE:SetupDataTables()
	self:NetworkVar("Int", 0, "Valeur")
	self:NetworkVar("Bool", 0, "AuSol")
end
if SERVER then
	function ETOILE:Initialize()
		self:SetModel(E.Modele("etoile") or "models/props_phx/misc/egg.mdl")
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetCollisionBounds(Vector(-18, -18, 0), Vector(18, 18, 40))
	end
	function ETOILE:OnTakeDamage() end
	function ETOILE:UpdateTransmitState() return TRANSMIT_PVS end
end
scripted_ents.Register(ETOILE, "kvn_etoile_etoile")



local SAC = base("kvn_etoile_sac", "Sac du casse")
function SAC:SetupDataTables()
	self:NetworkVar("Int", 0, "Valeur")
	self:NetworkVar("Int", 1, "Pieces")
end
if SERVER then
	function SAC:Initialize()
		self:SetModel(E.Modele("sac_sol") or "models/props_c17/suitcase001a.mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:Wake() end
		self.KvnFin = CurTime() + C.SacOublie
	end
	function SAC:Think()
		if CurTime() >= (self.KvnFin or math.huge) and not self.KvnPris then
			self.KvnPris = true
			E.RetourCoffre("sacs", self:GetValeur())
			self:Remove()
			return
		end
		self:NextThink(CurTime() + 5)
		return true
	end
	function SAC:OnTakeDamage() end
end
scripted_ents.Register(SAC, "kvn_etoile_sac")



local CHARGE = base("kvn_etoile_charge", "Charge")
function CHARGE:SetupDataTables()
	self:NetworkVar("Float", 0, "Boom")
end
if SERVER then
	function CHARGE:Initialize()
		self:SetModel(E.Modele("charge") or "models/props_junk/cardboard_box004a.mdl")
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_NONE)
		self:SetBoom(CurTime() + C.Meche)
		self.KvnBip = 0
	end
	function CHARGE:Think()
		local reste = self:GetBoom() - CurTime()
		if reste <= 0 then
			if self.KvnSurBoom then pcall(self.KvnSurBoom, self) end
			self:Remove()
			return
		end
		if CurTime() >= self.KvnBip then
			self:EmitSound("buttons/blip1.wav", 80, 90 + (C.Meche - reste) * 25)
			self.KvnBip = CurTime() + math.max(0.15, reste / C.Meche)
		end
		self:NextThink(CurTime() + 0.05)
		return true
	end
end
scripted_ents.Register(CHARGE, "kvn_etoile_charge")





local CAMERA = base("kvn_etoile_camera", "Caméra")
function CAMERA:SetupDataTables()
	self:NetworkVar("String", 0, "Nom")
	self:NetworkVar("Bool", 0, "Cassee")
end
if SERVER then
	function CAMERA:Initialize()
		self:SetModel(E.Modele("camera") or "models/props/cs_assault/camera.mdl")
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionBounds(Vector(-10, -10, -10), Vector(10, 10, 10))
		self.KvnVie = 40
	end
	function CAMERA:OnTakeDamage(dmg)
		if self:GetCassee() or dmg:IsDamageType(DMG_CRUSH) then return end
		self.KvnVie = self.KvnVie - dmg:GetDamage()
		if self.KvnVie <= 0 then
			self:SetCassee(true)
			local fx = EffectData()
			fx:SetOrigin(self:GetPos())
			fx:SetMagnitude(2)
			util.Effect("cball_explode", fx)
			self:EmitSound("physics/glass/glass_impact_bullet" .. math.random(1, 4) .. ".wav", 75)
		end
	end
	function CAMERA:Reparer()
		self.KvnVie = 40
		self:SetCassee(false)
	end
	function CAMERA:UpdateTransmitState() return TRANSMIT_ALWAYS end
end
scripted_ents.Register(CAMERA, "kvn_etoile_camera")




hook.Add("PhysgunPickup", "KvnEtoile_Objets", function(_, ent)
	if IsValid(ent) and ent.KvnEtoile then return false end
end)
hook.Add("CanTool", "KvnEtoile_Objets", function(_, tr)
	if tr and IsValid(tr.Entity) and tr.Entity.KvnEtoile then return false end
end)
hook.Add("CanProperty", "KvnEtoile_Objets", function(_, _, ent)
	if IsValid(ent) and ent.KvnEtoile then return false end
end)

