-- oink.industries
-- lua source: addons/soldbuch/lua/weapons/sb_soldbuch.lua
-- Papiers militaires (SWEP) — refonte 30/11/2026
--   clic gauche            : ouvrir mes papiers
--   clic droit en visant   : montrer mes papiers au soldat visé
--   R en visant            : demander ses papiers au soldat visé (ou aux occupants du véhicule visé)
-- Rendu : le livret dans la main (1re et 3e personne), ouvert tant que la fenêtre l'est.
AddCSLuaFile()

if SERVER then
    util.AddNetworkString("sb_book_close")   -- l'interface s'est fermée : refermer le livret en main
end

SWEP.Base        = "weapon_base"
SWEP.PrintName   = "Papiers militaires"
SWEP.Author      = "LBDH"
SWEP.Purpose     = "Clic gauche : ouvrir mes papiers. Clic droit en visant : les montrer. R en visant : demander ses papiers."
SWEP.Instructions = SWEP.Purpose
SWEP.Category    = "LBDH"
SWEP.Spawnable   = true    -- visible dans le menu des armes, réservé aux admins (les postes le donnent)
SWEP.AdminOnly   = true

SWEP.Slot          = 1
SWEP.SlotPos       = 1
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = false

SWEP.ViewModel     = "models/7ac/soldbuch.mdl"
SWEP.WorldModel    = "models/7ac/soldbuch.mdl"
SWEP.UseHands      = false
SWEP.ViewModelFOV  = 62

SWEP.Primary   = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "" }

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "IsOpen")
end

function SWEP:Initialize()
    self:SetHoldType("slam")
    if SERVER then self:SetIsOpen(false); self:SetBodygroup(0, 0) end
    if CLIENT then self:SBBuildVM() end
end

function SWEP:SBBuildVM()
    if IsValid(self.SBVM) then self.SBVM:Remove() end
    self.SBVM = ClientsideModel(self.ViewModel, RENDER_GROUP_VIEW_MODEL_OPAQUE)
    if IsValid(self.SBVM) then self.SBVM:SetNoDraw(true) end
end

function SWEP:OnRemove()
    if CLIENT then
        if IsValid(self.SBVM) then self.SBVM:Remove() end
        if WW2_SB and WW2_SB.CleanHandModels then WW2_SB.CleanHandModels(self) end
    end
end

function SWEP:GetPrintName() return "Papiers militaires" end
function SWEP:Deploy() self.sb_anim = CurTime() return true end
function SWEP:Holster() return true end

-- 3e personne : le livret dans la main, vu de tous.
function SWEP:DrawWorldModel()
    local o = self:GetOwner()
    if not IsValid(o) then self:DrawModel() return end
    if CLIENT and WW2_SB and WW2_SB.DrawHandModel then
        o:SetupBones()
        WW2_SB.DrawHandModel(self, "soldbuch", o, 0, self:GetIsOpen() and 1 or 0)
    end
end

-- 1re personne : le livret tenu devant soi.
function SWEP:PreDrawViewModel(vm)
    if not CLIENT then return end
    if not IsValid(self.SBVM) then self:SBBuildVM() end
    if not IsValid(self.SBVM) then return end
    local f, r, u    = 9, 3, -3
    local pi, ya, ro = -78, 180, 0
    local sc         = 0.85
    local pos, ang = vm:GetPos(), vm:GetAngles()
    local dp = pos + ang:Forward() * f + ang:Right() * r + ang:Up() * u
    if WW2_SB and WW2_SB.SwitchDip then dp = dp + WW2_SB.SwitchDip(self, ang) end
    local a = Angle(ang.p, ang.y, ang.r)
    a:RotateAroundAxis(a:Up(), ya); a:RotateAroundAxis(a:Right(), pi); a:RotateAroundAxis(a:Forward(), ro)
    self.SBVM:SetPos(dp); self.SBVM:SetAngles(a)
    self.SBVM:SetBodygroup(0, self:GetIsOpen() and 1 or 0)
    self.SBVM:SetSkin((WW2_SB and WW2_SB.SkinSide and WW2_SB.SkinSide(self:GetOwner()) == "us") and 1 or 0)
    local m = Matrix(); m:Scale(Vector(sc, sc, sc))
    self.SBVM:EnableMatrix("RenderMultiply", m)
    self.SBVM:SetupBones(); self.SBVM:DrawModel()
    return true
end

local function Ouvrir(self)
    self:SetIsOpen(true); self:SetBodygroup(0, 1)
    self:EmitSound("physics/cardboard/cardboard_box_impact_soft2.wav", 60, 110)
end

-- clic gauche : ouvrir mes papiers
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.6)
    if not IsFirstTimePredicted() then return end
    if SERVER then
        if self.sb_ignore and CurTime() < self.sb_ignore then return end
        local o = self:GetOwner()
        if not (IsValid(o) and isfunction(WW2_OpenSoldbuch)) then return end
        Ouvrir(self)
        WW2_OpenSoldbuch(o, o)
    end
end

-- clic droit en visant : montrer mes papiers
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.8)
    if not IsFirstTimePredicted() then return end
    if SERVER then
        local o = self:GetOwner()
        if IsValid(o) and WW2_SB and WW2_SB.Montrer then WW2_SB.Montrer(o) end
    end
end

-- R en visant : demander ses papiers (le serveur recalcule la cible)
function SWEP:Reload()
    if not CLIENT or not IsFirstTimePredicted() then return end
    if self.sb_nextR and CurTime() < self.sb_nextR then return end
    self.sb_nextR = CurTime() + 0.8
    net.Start("WW2_SB_Demander"); net.SendToServer()
end

-- Indication à l'écran, sous le viseur, quand on vise un soldat.
if CLIENT then
    function SWEP:DrawHUD()
        local ply = LocalPlayer()
        if not (WW2_SB and WW2_SB.LookTarget) or vgui.CursorVisible() then return end
        local t = WW2_SB.LookTarget(ply)
        if not IsValid(t) then return end
        local UI = Limule and Limule.UI
        local font = UI and UI.Font and UI.Font(14, 600) or "DermaDefaultBold"
        local txt = "Clic droit : montrer mes papiers   ·   R : demander ses papiers"
        if LBDH_LANGUE_TR then txt = LBDH_LANGUE_TR(txt) or txt end
        surface.SetFont(font)
        local tw, th = surface.GetTextSize(txt)
        local x, y = ScrW() / 2, ScrH() / 2 + 60
        draw.RoundedBox(8, x - tw / 2 - 12, y - 6, tw + 24, th + 12, Color(16, 18, 16, 190))
        draw.SimpleText(txt, font, x, y, Color(232, 226, 210), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(t:Nick(), font, x, y - th - 10, Color(225, 184, 98), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- Appelé par l'interface quand le livret se ferme : refermer le livret en main.
    function SB_NotifyBookClosed()
        net.Start("sb_book_close"); net.SendToServer()
    end
end

if SERVER then
    net.Receive("sb_book_close", function(_, ply)
        if not IsValid(ply) then return end
        local wep = ply:GetWeapon("sb_soldbuch")
        if IsValid(wep) then
            wep:SetIsOpen(false); wep:SetBodygroup(0, 0)
            wep.sb_ignore = CurTime() + 0.4   -- le clic qui a fermé la fenêtre ne la rouvre pas
        end
    end)
end

