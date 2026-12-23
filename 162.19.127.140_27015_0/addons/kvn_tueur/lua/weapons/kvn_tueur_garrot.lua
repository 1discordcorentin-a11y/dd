-- oink.industries
-- lua source: addons/kvn_tueur/lua/weapons/kvn_tueur_garrot.lua








AddCSLuaFile()

SWEP.PrintName = "Fil d'acier"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Dans son dos, clic gauche : exécuter"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 0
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
SWEP.Portee = C.PorteeGarrot

local rad, cos, sin, sqrt, abs = math.rad, math.cos, math.sin, math.sqrt, math.abs
local DOS = -0.57
local FACE = 0.6



function SWEP.DeDos(tueur, cible, portee)
	if not (IsValid(tueur) and IsValid(cible)) then return false end
	local a, b = tueur:GetPos(), cible:GetPos()
	local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
	local d = sqrt(dx * dx + dy * dy)
	if d > portee or d < 1 or abs(dz) > 40 then return false end
	dx, dy = dx / d, dy / d
	local y = rad(cible:IsPlayer() and cible:EyeAngles().y or cible:GetAngles().y)
	if cos(y) * dx + sin(y) * dy > DOS then return false end
	local v = rad(tueur:EyeAngles().y)
	return cos(v) * -dx + sin(v) * -dy >= FACE
end

local function cibleVisible(e)
	if not IsValid(e) then return false end
	if e:IsPlayer() then return e:Alive() end
	return e:GetClass() == "kvn_tueur_temoin"
end

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:Deploy() self:SetHoldType(self.HoldType) return true end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
	if CLIENT then return end
	local ply = self:GetOwner()
	local G = KvnTueur.Gadgets
	if not (IsValid(ply) and G) then return end


	ply:LagCompensation(true)
	local cible = G.Regard(ply, self.Portee + 30, true).Entity
	ply:LagCompensation(false)
	if not G.EstCible(cible) then return end
	local ok, msg = G.Executer(ply, self, cible)
	if ok then
		self:SetNextPrimaryFire(CurTime() + 4)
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

function SWEP:DrawHUD()
	local GC = KvnTueur.GadgetsCl
	local ply = LocalPlayer()
	if not GC then return end
	if IsValid(ply:GetNW2Entity("kvn_tueur_garrot")) then

		local reste = math.max(0, ply:GetNW2Float("kvn_tueur_garrot_fin", 0) - CurTime())
		GC.Barre(1 - reste / C.DureeEtranglement, "Étranglement", reste, true)
		return
	end

	local e = ply:GetEyeTrace().Entity
	if cibleVisible(e) and self.DeDos(ply, e, self.Portee) and GC.Atteint(ply, e) then
		GC.Invite("Clic gauche", "Exécuter")
	end
end

