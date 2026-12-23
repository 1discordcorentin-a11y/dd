-- oink.industries
-- lua source: addons/kvn_tueur/lua/weapons/kvn_tueur_tablette.lua












AddCSLuaFile()


KAVEN = KAVEN or {}
KAVEN.ColumnsWeapons = KAVEN.ColumnsWeapons or {}
KAVEN.ColumnsWeapons.kvn_tueur_tablette = { "Tablette", "TAB", "util" }

SWEP.PrintName = "Tablette"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche ou E : ouvrir la tablette · Échap : la fermer"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 8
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

local CLASSE = "kvn_tueur_tablette"
local function TB() return KvnTueur and KvnTueur.Tab end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    if CLIENT then

        self:SetRenderBounds(Vector(-40, -40, -10), Vector(40, 40, 80))

        local t = TB()
        if t and t.Preparation then t.Preparation() end
    end
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    if CLIENT and IsFirstTimePredicted() then
        local t = TB()
        if t and t.Deploiement and self:GetOwner() == LocalPlayer() then t.Deploiement(self) end
    end
    return true
end

function SWEP:Holster()

    if CLIENT and IsValid(self:GetOwner()) and self:GetOwner() == LocalPlayer() then
        local t = TB()
        if t and t.Rangement then t.Rangement(self) end
    end
    return true
end

function SWEP:OnRemove()
    if CLIENT and IsValid(self:GetOwner()) and self:GetOwner() == LocalPlayer() then
        local t = TB()
        if t and t.Rangement then t.Rangement(self) end
    end
end



function SWEP:KvnTueurOuvrir()
    local t = TB()
    if t and t.Basculer then t.Basculer() end
end


local function ouvrir(self)
    if SERVER and game.SinglePlayer() then
        self:CallOnClient("KvnTueurOuvrir", "")
    elseif CLIENT and IsFirstTimePredicted() then
        self:KvnTueurOuvrir()
    end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.5)
    self:SetNextSecondaryFire(CurTime() + 0.5)
    ouvrir(self)
end

function SWEP:SecondaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.5)
    self:SetNextSecondaryFire(CurTime() + 0.5)
end

function SWEP:Reload() end

if SERVER then



    local function brancher()
        local gc = GAMEMODE and GAMEMODE.Config
        if gc then
            gc.DisallowDrop = gc.DisallowDrop or {}
            gc.DisallowDrop[CLASSE] = true
        end
        if KvnInv and KvnInv.Config and KvnInv.Config.ArmesInterdites then KvnInv.Config.ArmesInterdites[CLASSE] = true end
    end
    hook.Add("loadCustomDarkRPItems", "KvnTueurTab_NonJetable", function() brancher() end)
    hook.Add("InitPostEntity", "KvnTueurTab_NonJetable", function() brancher() end)
    if GAMEMODE then brancher() end
    return
end




function SWEP:Think()
    local ply = self:GetOwner()
    if ply ~= LocalPlayer() then return end
    local appui = ply:KeyDown(IN_USE)
    if appui and not self.kvnUse then
        local t = TB()
        if t and t.Etat and t.Etat() == "ferme" and not vgui.CursorVisible() then
            local tr = ply:GetEyeTrace()
            local libre = not IsValid(tr.Entity) or tr.HitPos:DistToSqr(ply:EyePos()) > 96 * 96
            if libre then t.Ouvrir() end
        end
    end
    self.kvnUse = appui
end

function SWEP:DrawWorldModel()
    local t = TB()
    if t and t.DessinerMonde then t.DessinerMonde(self) end
end

function SWEP:DrawWorldModelTranslucent() end

function SWEP:PreDrawViewModel(vm, arme, ply)
    local t = TB()
    if t and t.PreVue then t.PreVue(self, vm) end
end

function SWEP:PostDrawViewModel(vm, arme, ply)
    local t = TB()
    if t and t.PostVue then t.PostVue(self, vm) end
end

function SWEP:GetViewModelPosition(pos, ang)
    local t = TB()
    if t and t.PositionVue then return t.PositionVue(self, pos, ang) end
    return pos, ang
end

function SWEP:DrawHUD()
    local t = TB()
    if t and t.AideHUD then t.AideHUD(self) end
end

