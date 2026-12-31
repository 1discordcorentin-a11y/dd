-- oink.industries
-- lua source: addons/lp_police/lua/weapons/lp_radar.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : jumelles radar (laser), dotation police + commissaires (lp_police, 28/10)
    Clic gauche : mesurer la vitesse du véhicule visé (~100 m). La mesure est faite par le serveur
                  (lp_police/sv_radar.lua) ; le résultat s'affiche dans le cadran (lp_police/cl_radar.lua).
    Clic droit  : viser (zoom ×4, réticule).   R : effacer les mesures.
    Mesure seulement : aucune limite, aucune amende automatique (l'agent fait le PV, barème « vitesse »).
    Modèle : appareil de visée de Garry's Mod (models/maxofs2d/camera.mdl), en attendant un modèle maison.
---------------------------------------------------------------------------]]
AddCSLuaFile()

local function cfg() return LPPolice and LPPolice.Config and LPPolice.Config.Radar end

SWEP.PrintName = "Jumelles radar"
SWEP.Author = "Liberty Paris"
SWEP.Category = "Liberty Paris"
SWEP.Purpose = "Mesurer la vitesse d'un véhicule."
SWEP.Instructions = "Clic gauche : mesurer · Clic droit : viser · R : effacer"
SWEP.Spawnable = true          -- menu Q, admins seulement : pour tester
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms_animations.mdl"   -- comme l'appareil photo de Garry's Mod : rien en main à l'écran
SWEP.WorldModel = "models/maxofs2d/camera.mdl"
SWEP.UseHands = false
SWEP.AutoSwitchTo = false
SWEP.Weight = 0

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "Vise")
end

function SWEP:Initialize() self:SetHoldType("camera") end
function SWEP:ShouldDropOnDie() return false end

function SWEP:PrimaryAttack()
    local c = cfg()
    if not c then return end
    self:SetNextPrimaryFire(CurTime() + c.Cadence)
    if SERVER then
        if LPPolice.Radar and LPPolice.Radar.Mesurer then LPPolice.Radar.Mesurer(self:GetOwner()) end
    elseif IsFirstTimePredicted() then
        surface.PlaySound("buttons/button16.wav")
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.25)
    self:SetVise(not self:GetVise())
end

function SWEP:Reload()
    if CLIENT and IsFirstTimePredicted() and (self.ProchainEffacer or 0) < RealTime() then
        self.ProchainEffacer = RealTime() + 0.6
        if LPPolice.Radar and LPPolice.Radar.Effacer then LPPolice.Radar.Effacer() end
    end
end

function SWEP:Holster() self:SetVise(false) return true end
function SWEP:OnRemove() if self.SetVise then self:SetVise(false) end end

function SWEP:TranslateFOV(fov)
    local c = cfg()
    if self:GetVise() and c then return fov / c.Zoom end
    return fov
end

function SWEP:AdjustMouseSensitivity()
    local c = cfg()
    if self:GetVise() and c then return 1 / c.Zoom end
end

if CLIENT then
    function SWEP:DoDrawCrosshair() return true end
    function SWEP:DrawHUD()
        if LPPolice.Radar and LPPolice.Radar.DessinerJumelles then LPPolice.Radar.DessinerJumelles(self) end
    end
end

