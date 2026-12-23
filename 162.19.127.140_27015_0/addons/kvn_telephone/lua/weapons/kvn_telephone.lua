-- oink.industries
-- lua source: addons/kvn_telephone/lua/weapons/kvn_telephone.lua












AddCSLuaFile()

SWEP.PrintName = "Téléphone"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : lever · Clic droit : baisser"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 0
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = false
SWEP.WorldModel = "models/weapons/w_bugbait.mdl"
SWEP.HoldType = "normal"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:SetupDataTables()

    self:NetworkVar("Bool", 0, "Leve")
end


local function estLocal(self)
    return CLIENT and IsValid(self:GetOwner()) and self:GetOwner() == LocalPlayer()
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    if estLocal(self) and KvnTel.Deploiement then KvnTel.Deploiement(self) end
    return true
end




function SWEP:Holster(vers)
    local meme = IsValid(vers) and vers == self
    if estLocal(self) and KvnTel.Rangement and not meme then KvnTel.Rangement(self) end
    if SERVER and not meme then self:SetLeve(false) end
    return true
end

function SWEP:OnRemove()
    if CLIENT and KvnTel.Rangement and IsValid(self:GetOwner()) and self:GetOwner() == LocalPlayer() then KvnTel.Rangement(self) end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.3)
    if estLocal(self) and IsFirstTimePredicted() and KvnTel.Lever then KvnTel.Lever(true) end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.3)
    if estLocal(self) and IsFirstTimePredicted() and KvnTel.Lever then KvnTel.Lever(false) end
end

function SWEP:Reload() end

if SERVER then
    util.AddNetworkString("kvn_tel_leve")
    net.Receive("kvn_tel_leve", function(_, ply)
        local arme = ply:GetActiveWeapon()
        if IsValid(arme) and arme:GetClass() == "kvn_telephone" then
            local leve = net.ReadBool()
            arme:SetLeve(leve)
            arme:SetHoldType("normal")
        end
    end)
    return
end



function SWEP:DrawWorldModel()
    if KvnTel.DessinerEnMain then KvnTel.DessinerEnMain(self) end
end

function SWEP:DrawWorldModelTranslucent() end

function SWEP:PreDrawViewModel(vm, arme, ply)
    if KvnTel.PreVue then return KvnTel.PreVue(self, vm) end
end

function SWEP:PostDrawViewModel(vm, arme, ply)
    if KvnTel.PostVue then KvnTel.PostVue(self, vm) end
end

function SWEP:GetViewModelPosition(pos, ang)
    if KvnTel.PositionVue then return KvnTel.PositionVue(self, pos, ang) end
    return pos, ang
end

function SWEP:DrawHUD()
    if KvnTel.AideHUD then KvnTel.AideHUD(self) end
end


