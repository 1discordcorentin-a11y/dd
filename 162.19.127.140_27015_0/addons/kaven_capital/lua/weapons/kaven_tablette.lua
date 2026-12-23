-- oink.industries
-- lua source: addons/kaven_capital/lua/weapons/kaven_tablette.lua









AddCSLuaFile()


KAVEN = KAVEN or {}
KAVEN.ColumnsWeapons = KAVEN.ColumnsWeapons or {}
KAVEN.ColumnsWeapons.kaven_tablette = { "Tablette", "TAB", "util" }

SWEP.PrintName = "Tablette"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : ouvrir Kaven Capital · Clic droit : les dossiers"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 5
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.ViewModelFOV = 62
SWEP.UseHands = false
SWEP.WorldModel = "models/weapons/w_bugbait.mdl"
SWEP.HoldType = "normal"
SWEP.BobScale = 0
SWEP.SwayScale = 0.6
SWEP.m_bPlayPickupSound = false
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local function T3() return KavenCapital and KavenCapital.Tablette3D end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)

    if CLIENT then self:SetRenderBounds(Vector(-40, -40, -10), Vector(40, 40, 80)) end
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    if CLIENT and IsFirstTimePredicted() then
        local t = T3()
        if t and t.Deploiement and self:GetOwner() == LocalPlayer() then t.Deploiement(self) end
    end
    return true
end

function SWEP:Holster()

    if CLIENT and IsValid(self:GetOwner()) and self:GetOwner() == LocalPlayer() then
        local t = T3()
        if t and t.Rangement and self:GetOwner() == LocalPlayer() then
            t.Rangement(self)
        elseif KavenCapital and KavenCapital.TabletteOuverte and KavenCapital.TabletteOuverte() then
            KavenCapital.FermerTablette()
        end
    end
    return true
end

function SWEP:OnRemove()
    if CLIENT and IsValid(self:GetOwner()) and self:GetOwner() == LocalPlayer() then
        local t = T3()
        if t and t.Rangement then t.Rangement(self) end
    end
end


function SWEP:KcapLever(ecran, sansOuvrir)
    ecran = (ecran and ecran ~= "") and ecran or nil
    local t = T3()
    if t and t.Lever then
        t.Lever(self, ecran, sansOuvrir)
    elseif not sansOuvrir and KavenCapital and KavenCapital.OuvrirTablette then
        KavenCapital.OuvrirTablette(ecran)
    end
end



local function ouvrir(self, ecran)
    if SERVER and game.SinglePlayer() then
        if (util.NetworkStringToID("kcap_ouvrir") or 0) == 0 then self:CallOnClient("KcapLever", ecran or "") return end
        self:CallOnClient("KcapLeverSolo", ecran or "")
        local ply = self:GetOwner()
        timer.Simple(0.25, function()
            if not IsValid(ply) or not IsValid(self) or ply:GetActiveWeapon() ~= self then return end
            net.Start("kcap_ouvrir") net.WriteString(ecran or "") net.Send(ply)
        end)
    elseif CLIENT and IsFirstTimePredicted() then
        self:KcapLever(ecran)
    end
end

function SWEP:KcapLeverSolo(ecran) self:KcapLever(ecran, true) end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.6)
    self:SetNextSecondaryFire(CurTime() + 0.6)
    ouvrir(self)
end

function SWEP:SecondaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.6)
    self:SetNextSecondaryFire(CurTime() + 0.6)
    ouvrir(self, "dossiers")
end

function SWEP:Reload() end

if SERVER then

    local function brancherDarkRP()
        local gc = GAMEMODE and GAMEMODE.Config
        if gc then
            gc.DisallowDrop = gc.DisallowDrop or {}
            gc.DisallowDrop.kaven_tablette = true
        end
        if KvnInv and KvnInv.Config and KvnInv.Config.ArmesInterdites then KvnInv.Config.ArmesInterdites.kaven_tablette = true end
    end
    hook.Add("loadCustomDarkRPItems", "KavenCapital_TabletteNonJetable", function() brancherDarkRP() end)
    hook.Add("InitPostEntity", "KavenCapital_TabletteNonJetable", function() brancherDarkRP() end)
    if GAMEMODE then brancherDarkRP() end
    return
end



function SWEP:DrawWorldModel()
    local t = T3()
    if t and t.DessinerMonde then t.DessinerMonde(self) end
end

function SWEP:DrawWorldModelTranslucent() end

function SWEP:PreDrawViewModel(vm, arme, ply)
    local t = T3()
    if t and t.PreVue then t.PreVue(self, vm) end
end

function SWEP:PostDrawViewModel(vm, arme, ply)
    local t = T3()
    if t and t.PostVue then t.PostVue(self, vm) end
end

function SWEP:GetViewModelPosition(pos, ang)
    local t = T3()
    if t and t.PositionVue then return t.PositionVue(self, pos, ang) end
    return pos, ang
end

function SWEP:DrawHUD()
    local t = T3()
    if t and t.AideHUD then t.AideHUD(self) end
end

