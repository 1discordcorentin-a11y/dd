-- oink.industries
-- lua source: addons/kvn_urssaf/lua/weapons/kvn_urssaf_bloc.lua











AddCSLuaFile()

local Mo = (KvnUrssaf and KvnUrssaf.Modeles) or {}

SWEP.PrintName = "Porte-bloc URSSAF"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : contrôler un joueur. Clic droit : mettre une machine sous scellés."
SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = Mo.Vue or "models/weapons/c_bugbait.mdl"
SWEP.WorldModel = Mo.Monde or "models/weapons/w_bugbait.mdl"
SWEP.ViewModelFOV = Mo.VueFOV or 54
SWEP.UseHands = Mo.UseHands == true
SWEP.HoldType = Mo.HoldType or "slam"

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local function priseLevee() return Mo.HoldTypeLeve or "camera" end
local function priseBaissee() return Mo.HoldType or "slam" end

function SWEP:Initialize()
	self:SetHoldType(priseBaissee())
end



function SWEP:Think()
	local ply = self:GetOwner()
	if not IsValid(ply) then return end
	local leve = ply:GetNW2Bool("kvn_urssaf_leve", false)
	if leve ~= self.KvnLeve then
		self.KvnLeve = leve
		self:SetHoldType(leve and priseLevee() or priseBaissee())
	end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.6)
	if SERVER or not IsFirstTimePredicted() then return end
	local E = KvnUrssaf and KvnUrssaf.Etat

	if E and E.controle then return end
	if vgui.CursorVisible() then return end
	local ply = self:GetOwner()
	local ent = IsValid(ply) and ply:GetEyeTrace().Entity
	if IsValid(ent) and ent:IsPlayer() then
		KvnUrssaf.Envoyer(KvnUrssaf.OP.CONTROLER, { ent = ent:EntIndex() })
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.6)
	if SERVER or not IsFirstTimePredicted() then return end
	local E = KvnUrssaf and KvnUrssaf.Etat
	if E and E.controle and E.controle.phase == "releve" then return end
	if vgui.CursorVisible() then return end
	local ply = self:GetOwner()
	local ent = IsValid(ply) and ply:GetEyeTrace().Entity
	if IsValid(ent) and not ent:IsPlayer() then
		KvnUrssaf.Envoyer(KvnUrssaf.OP.SCELLER, { ent = ent:EntIndex() })
	end
end


function SWEP:Reload() end



local function feuille(nom)
	local F = KvnUrssaf and KvnUrssaf.Feuille
	return F and F[nom]
end

local function bloc(nom)
	local B = KvnUrssaf and KvnUrssaf.Bloc
	return B and B[nom]
end

local function prevenir(nom, arme)
	local f = feuille(nom)
	if not f then return end
	local ok, err = pcall(f, arme)
	if not ok then ErrorNoHalt("[Kaven URSSAF] Feuille." .. nom .. " : " .. tostring(err) .. "\n") end
end

function SWEP:Deploy()
	self.KvnLeve = nil
	if CLIENT then prevenir("Deploiement", self) end
	return true
end

local function rangerBloc(arme)
	local f = bloc("Rangement")
	if f then pcall(f, arme) end
end

function SWEP:Holster()
	if CLIENT then prevenir("Rangement", self) rangerBloc(self) end
	return true
end

function SWEP:OnRemove()
	if CLIENT then prevenir("Rangement", self) rangerBloc(self) end
end

if SERVER then return end

function SWEP:GetViewModelPosition(pos, ang)
	local f = bloc("PositionVue")
	if f then return f(self, pos, ang) end
	return pos, ang
end

function SWEP:PreDrawViewModel(vm, arme, ply)
	local f = bloc("PreVue")
	if f then return f(self, vm) end
	return true
end

function SWEP:PostDrawViewModel(vm, arme, ply)
	local f = bloc("PostVue")
	if f then return f(self, vm) end
end

function SWEP:DrawWorldModel(flags)
	local f = bloc("DessinerMonde")
	if f then return f(self, self:GetOwner()) end
	self:DrawModel(flags)
end

function SWEP:DrawHUD()
	local f = feuille("DrawHUD")
	if f then return f(self) end
	if KvnUrssaf and KvnUrssaf.Feuille then return end
	draw.SimpleTextOutlined("Clic gauche : contrôler   ·   Clic droit : sceller une machine", "Trebuchet24",
		ScrW() / 2, ScrH() - 74, Color(244, 247, 243, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(7, 17, 21, 170))
end

