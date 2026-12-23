-- oink.industries
-- lua source: addons/kvn_tueur/lua/weapons/kvn_tueur_jumelles.lua












AddCSLuaFile()


KAVEN = KAVEN or {}
KAVEN.ColumnsWeapons = KAVEN.ColumnsWeapons or {}
KAVEN.ColumnsWeapons.kvn_tueur_jumelles = { "Jumelles", "JUM", "util" }

SWEP.PrintName = "Jumelles"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic droit : viser · Molette : zoom · Maj : retenir son souffle · R : vision de nuit · Clic gauche : photo"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 7
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.ViewModelFOV = 62
SWEP.UseHands = false
SWEP.WorldModel = "models/weapons/w_bugbait.mdl"
SWEP.HoldType = "normal"
SWEP.BobScale = 0
SWEP.SwayScale = 0.5
SWEP.m_bPlayPickupSound = false
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local APPUI_BREF = 0.22

local function J() return KvnTueur and KvnTueur.Jumelles end
local function M() return KvnTueur and KvnTueur.JumellesMains end

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Vise")
	self:NetworkVar("Bool", 1, "Bascule")
	self:NetworkVar("Float", 0, "ViseT")
end


function SWEP:MajTenue()
	local h = self:GetVise() and "camera" or "normal"
	if self.kvnTenue ~= h then
		self.kvnTenue = h
		self:SetHoldType(h)
	end
end

function SWEP:Viser(oui)
	if self:GetVise() == oui and not oui then return end
	self:SetVise(oui)
	self:SetBascule(false)
	self:SetViseT(CurTime())
	self:MajTenue()
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self.kvnTenue = self.HoldType
	if CLIENT then
		self:DrawShadow(false)

		self:SetRenderBounds(Vector(-30, -30, -10), Vector(30, 30, 80))


		local j = J()
		if j and j.Preparation then j.Preparation() end
	end
end

function SWEP:Deploy()
	self:Viser(false)
	if CLIENT and IsFirstTimePredicted() and self:GetOwner() == LocalPlayer() then
		local m = M()
		if m and m.Deploiement then m.Deploiement(self) end
	end
	return true
end

local function rangerChezMoi(self)
	if not CLIENT then return end
	local ply = self:GetOwner()
	if not (IsValid(ply) and ply == LocalPlayer()) then return end
	local m, j = M(), J()
	if m and m.Rangement then m.Rangement(self) end
	if j and j.Rangement then j.Rangement(self) end
end

function SWEP:Holster()
	self:Viser(false)
	rangerChezMoi(self)
	return true
end

function SWEP:OnRemove()
	rangerChezMoi(self)
end

function SWEP:OwnerChanged()
	self:Viser(false)
end


function SWEP:Think()
	local ply = self:GetOwner()
	if not (IsValid(ply) and ply:IsPlayer()) then return end
	if ply:KeyPressed(IN_ATTACK2) then
		if self:GetVise() then
			self:Viser(false)
		else
			self:Viser(true)
		end
	elseif ply:KeyReleased(IN_ATTACK2) and self:GetVise() and not self:GetBascule() then
		if CurTime() - self:GetViseT() < APPUI_BREF then
			self:SetBascule(true)
		else
			self:Viser(false)
		end
	end

	if self:GetVise() and (ply:WaterLevel() >= 3 or ply:InVehicle()) then self:Viser(false) end
	self:MajTenue()
end


function SWEP:TranslateActivity(act)
	self:MajTenue()
	local t = self.ActivityTranslate
	if t and t[act] ~= nil then return t[act] end
	return -1
end


function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.3)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.1)
end

function SWEP:Reload() end


function SWEP:VeutMolette()
	return self:GetVise()
end

if SERVER then

	local function brancherDarkRP()
		local gc = GAMEMODE and GAMEMODE.Config
		if gc then
			gc.DisallowDrop = gc.DisallowDrop or {}
			gc.DisallowDrop.kvn_tueur_jumelles = true
		end
		if KvnInv and KvnInv.Config and KvnInv.Config.ArmesInterdites then KvnInv.Config.ArmesInterdites.kvn_tueur_jumelles = true end
	end
	hook.Add("loadCustomDarkRPItems", "KvnTueur_JumellesNonJetables", function() brancherDarkRP() end)
	hook.Add("InitPostEntity", "KvnTueur_JumellesNonJetables", function() brancherDarkRP() end)
	if GAMEMODE then brancherDarkRP() end
	return
end




function SWEP:TranslateFOV(fov)
	local j = J()
	if j and j.FOV then return j.FOV(self, fov) end
	return fov
end

function SWEP:AdjustMouseSensitivity()
	local j = J()
	if j and j.Sensibilite then return j.Sensibilite(self) end
end

function SWEP:CalcView(ply, pos, ang, fov)
	local j = J()
	if j and j.CalcView then return j.CalcView(self, ply, pos, ang, fov) end
	return pos, ang, fov
end

function SWEP:GetViewModelPosition(pos, ang)
	local m = M()
	if m and m.PositionVue then return m.PositionVue(self, pos, ang) end
	return pos, ang
end

function SWEP:PreDrawViewModel(vm, arme, ply)
	local m = M()
	if m and m.PreVue then return m.PreVue(self, vm) end
	return true
end

function SWEP:PostDrawViewModel(vm, arme, ply)
	local m = M()
	if m and m.PostVue then m.PostVue(self, vm) end
end

function SWEP:DrawWorldModel()
	local m = M()
	if m and m.DessinerMonde then m.DessinerMonde(self) end
end

function SWEP:DrawWorldModelTranslucent() end

function SWEP:DrawHUD() end

