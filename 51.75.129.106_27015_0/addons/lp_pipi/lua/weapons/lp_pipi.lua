-- oink.industries
-- lua source: addons/lp_pipi/lua/weapons/lp_pipi.lua
--[[-------------------------------------------------------------------------
    lp_pipi : arme du SDF « Envie pressante » — clic gauche maintenu pour faire pipi (lp_pipi 1.0.0)
    Aucun modèle : le jet est dessiné par cl_pipi.lua ; tout est décidé par le serveur (sv_pipi.lua).
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName = "Envie pressante"
SWEP.Author = "Liberty Paris"
SWEP.Category = "Liberty Paris"
SWEP.Instructions = "Clic gauche maintenu : faire pipi"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 7
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.UseHands = false
SWEP.HoldType = "normal"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:Think()
    if SERVER and LPPipi and LPPipi.Penser then
        local ply = self:GetOwner()
        if IsValid(ply) and ply:IsPlayer() then LPPipi.Penser(ply, self) end
    end
end

function SWEP:Holster()
    if SERVER and LPPipi and LPPipi.Arreter then LPPipi.Arreter(self:GetOwner()) end
    return true
end
function SWEP:OnRemove()
    if SERVER and LPPipi and LPPipi.Arreter and IsValid(self:GetOwner()) then LPPipi.Arreter(self:GetOwner()) end
end

if CLIENT then
    function SWEP:ShouldDrawViewModel() return false end
    function SWEP:DrawWorldModel() end
    function SWEP:DrawHUD() if LPPipi and LPPipi.DessinerHUD then LPPipi.DessinerHUD(self) end end
end

