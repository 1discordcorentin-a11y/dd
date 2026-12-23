-- oink.industries
-- lua source: addons/kvn_tueur/lua/weapons/kvn_tueur_balise.lua






AddCSLuaFile()

SWEP.PrintName = "Balise GPS"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche sur un véhicule : poser la balise"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 6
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
SWEP.Portee = C.PorteeBalise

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
	local ok, msg = G.PoserBalise(ply)
	if ok then
		ply:EmitSound("weapons/slam/mine_mode.wav", 45, 125, 0.35)
		if KvnTueur.Notifier then KvnTueur.Notifier(ply, "succes", "Balise posée : le véhicule est sur ta tablette.") end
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


local function vehicule(e)
	for _ = 1, 3 do
		if not IsValid(e) then return false end
		if e:IsVehicle() or e.IsGlideVehicle or e.IsSimfphyscar then return true end
		e = e:GetParent()
	end
	return false
end

function SWEP:DrawHUD()
	local GC = KvnTueur.GadgetsCl
	if not GC then return end
	local ply = LocalPlayer()
	local tr = ply:GetEyeTrace()
	local reste = GC.Pluriel(GC.Compte("balisesRestantes"), "balise", "balises")
	if vehicule(tr.Entity) and tr.HitPos:DistToSqr(ply:EyePos()) <= self.Portee * self.Portee then
		GC.Invite("Clic gauche", "Poser la balise", reste)
	else
		GC.Invite(nil, "Vise un véhicule de près", reste, true)
	end
end

