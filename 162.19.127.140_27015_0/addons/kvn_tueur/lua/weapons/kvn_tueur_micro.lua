-- oink.industries
-- lua source: addons/kvn_tueur/lua/weapons/kvn_tueur_micro.lua







AddCSLuaFile()

SWEP.PrintName = "Micro espion"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche sur une surface : poser le micro"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 4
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
SWEP.Portee = C.PorteeMicro

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)

	if CLIENT then
		if IsFirstTimePredicted() then self.KvnGeste = CurTime() end
		return
	end
	local ply = self:GetOwner()
	local G = KvnTueur.Gadgets
	if not (IsValid(ply) and G) then return end
	local ok, msg = G.PoserMicro(ply)
	if ok then
		ply:EmitSound("buttons/lightswitch2.wav", 42, 140, 0.25)
		if KvnTueur.Notifier then KvnTueur.Notifier(ply, "succes", "Micro posé : écoute-le depuis ta tablette.") end
	elseif msg and KvnTueur.Notifier then
		KvnTueur.Notifier(ply, "erreur", msg)
	end
end

if SERVER then return end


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
function SWEP:Holster() local p = Pr() if p then p.Rangement(self) end return true end

local function surfaceFixe(tr)
	if not tr.Hit or tr.HitSky then return false end
	local e = tr.Entity
	if not IsValid(e) or e:IsWorld() then return true end
	return not (e:IsPlayer() or e:IsNPC() or e:IsNextBot() or e:IsVehicle() or e:IsWeapon() or e.IsGlideVehicle or e.IsSimfphyscar)
end

function SWEP:DrawHUD()
	local GC = KvnTueur.GadgetsCl
	if not GC then return end
	local ply = LocalPlayer()
	local tr = ply:GetEyeTrace()
	local reste = GC.Pluriel(GC.Compte("microsRestants"), "micro", "micros")
	if surfaceFixe(tr) and tr.HitPos:DistToSqr(ply:EyePos()) <= self.Portee * self.Portee then
		GC.Invite("Clic gauche", "Poser le micro", reste)
	else
		GC.Invite(nil, "Vise une surface de près", reste, true)
	end
end

