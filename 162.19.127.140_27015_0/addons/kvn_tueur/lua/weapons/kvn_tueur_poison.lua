-- oink.industries
-- lua source: addons/kvn_tueur/lua/weapons/kvn_tueur_poison.lua








AddCSLuaFile()

SWEP.PrintName = "Seringue"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche tenu près d'une cible : piquer"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 0
SWEP.SlotPos = 7
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.ViewModelFOV = 62
SWEP.UseHands = false
SWEP.WorldModel = "models/weapons/w_bugbait.mdl"
SWEP.HoldType = "normal"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

local C = KvnTueur and KvnTueur.Config or {}
SWEP.Portee = C.PorteePoison
local TENU = 1
local FACE = 0.8

local function cibleVisible(e)
	if not IsValid(e) then return false end
	if e:IsPlayer() then return e:Alive() end
	return e:GetClass() == "kvn_tueur_temoin"
end


local function aPortee(ply, e, portee)
	local o, c = ply:EyePos(), e:WorldSpaceCenter()
	local dx, dy, dz = c.x - o.x, c.y - o.y, c.z - o.z
	local d2 = dx * dx + dy * dy + dz * dz
	if d2 > portee * portee then return false end
	local d = math.sqrt(d2)
	if d < 1 then return true end
	local v = ply:GetAimVector()
	return (v.x * dx + v.y * dy + v.z * dz) / d >= FACE
end
SWEP.APortee = aPortee

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "Debut")
	self:NetworkVar("Entity", 0, "Cible")
end

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:Deploy() self:SetHoldType(self.HoldType) self:SetCible(NULL) return true end
function SWEP:Holster()
	self:SetCible(NULL)
	if CLIENT and KvnTueur and KvnTueur.Prise then KvnTueur.Prise.Rangement(self) end
	return true
end
function SWEP:PrimaryAttack() self:SetNextPrimaryFire(CurTime() + 0.2) end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Fraction()
	if not IsValid(self:GetCible()) then return 0 end
	return math.Clamp((CurTime() - self:GetDebut()) / TENU, 0, 1)
end

if SERVER then
	local function dire(ply, texte)
		if KvnTueur.Notifier then KvnTueur.Notifier(ply, "erreur", texte) end
	end





	function SWEP:Think()
		local ply = self:GetOwner()
		local G = KvnTueur.Gadgets
		if not (IsValid(ply) and G) then return end
		local tenu = ply:KeyDown(IN_ATTACK)
		if not tenu then self.KvnAttendre = nil end
		local c = self:GetCible()
		if not IsValid(c) then
			if not tenu or self.KvnAttendre then return end
			self.KvnAttendre = true
			local ok, msg = G.Peut(ply)
			if not ok then if msg then dire(ply, msg) end return end
			ply:LagCompensation(true)
			local e = G.Regard(ply, self.Portee, true).Entity
			local vise = G.EstCible(e) and aPortee(ply, e, self.Portee + 10)
			local atteint = vise and G.Atteint(ply, e)
			ply:LagCompensation(false)
			if not vise then return end
			if not atteint then dire(ply, "Tu ne l'atteins pas d'ici.") return end
			local st = G.Etats[ply]
			if st and st.poisons <= 0 then dire(ply, "Plus de poison pour cette vie.") return end
			if G.Poisons[e] then dire(ply, "Il est déjà empoisonné.") return end
			ok, msg = G.Visable(ply, e)
			if not ok then if msg then dire(ply, msg) end return end
			self:SetCible(e)
			self:SetDebut(CurTime())
			self.KvnAttendre = nil
			return
		end

		local garde = tenu and G.EstCible(c) and G.Peut(ply)
		if garde then
			ply:LagCompensation(true)
			garde = aPortee(ply, c, self.Portee + 15) and G.Atteint(ply, c)
			ply:LagCompensation(false)
		end
		if not garde then
			self:SetCible(NULL)
			self.KvnAttendre = true
			return
		end
		if CurTime() - self:GetDebut() >= TENU then
			self:SetCible(NULL)
			self.KvnAttendre = true
			local ok, msg = G.Empoisonner(ply, self, c)
			if ok then



				local f = RecipientFilter()
				f:AddPlayer(ply)
				SuppressHostEvents(NULL)
				ply:EmitSound("player/sprayer.wav", 60, 100, 1, CHAN_AUTO, 0, 0, f)
				SuppressHostEvents(ply)
			else
				dire(ply, msg or "La piqûre n'a pas pris.")
			end
		end
	end
	return
end




local function Pr() return KvnTueur and KvnTueur.Prise end
function SWEP:GetViewModelPosition(pos, ang)
	local p = Pr()
	if p then return p.PositionVue(self, pos, ang) end
	return pos, ang
end
function SWEP:PreDrawViewModel(vm) local p = Pr() if p then p.PreVue(self, vm) end end
function SWEP:PostDrawViewModel(vm) local p = Pr() if p then p.PostVue(self, vm) end end
function SWEP:DrawWorldModel() local p = Pr() if p then p.DessinerMonde(self) end end
function SWEP:DrawWorldModelTranslucent() end
function SWEP:OnRemove() local p = Pr() if p then p.Rangement(self) end end

function SWEP:DrawHUD()
	local GC = KvnTueur.GadgetsCl
	if not GC then return end
	if IsValid(self:GetCible()) then
		local f = self:Fraction()
		GC.Barre(f, "Injection", (1 - f) * TENU, true)
		return
	end
	local ply = LocalPlayer()
	local e = ply:GetEyeTrace().Entity
	local doses = GC.Compte("poisons")

	if cibleVisible(e) and aPortee(ply, e, self.Portee) and GC.Atteint(ply, e) then
		GC.Invite("Clic gauche tenu", "Piquer", GC.Pluriel(doses, "dose", "doses"))
	else
		GC.Invite(nil, "Approche-toi d'une cible", GC.Pluriel(doses, "dose", "doses"), true)
	end
end

