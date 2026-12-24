-- oink.industries
-- lua source: addons/ld_misc/lua/weapons/weapon_ld_button_inspector.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_base"
SWEP.PrintName = "Inspecteur de boutons"
SWEP.Category = "LD Misc"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/c_pistol.mdl"
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Instructions = "Clic gauche : relever les identifiants des boutons dans la zone."
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local radius = 48

-- Initialise la posture du SWEP ; aucun parametre ni retour.
function SWEP:Initialize()
    self:SetHoldType("pistol")
end

-- Renvoie le trace (table) et les boutons proches (table) du viseur du joueur.
-- owner : Player. La distance est mesuree jusqu'au volume de chaque bouton.
local function FindButtons(owner)
    local trace = owner:GetEyeTrace()
    local buttons = {}
    for _, button in ipairs(ents.FindByClass("func_button")) do
        if button == trace.Entity or button:NearestPoint(trace.HitPos):DistToSqr(trace.HitPos) <= radius * radius then
            buttons[#buttons + 1] = button
        end
    end
    table.sort(buttons, function(a, b) return a:EntIndex() < b:EntIndex() end)
    return trace, buttons
end

-- Affiche au proprietaire admin les identifiants serveur ; aucun parametre ni retour.
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.5)
    if CLIENT then return end
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:IsPlayer() or not owner:IsAdmin() then return end

    local _, buttons = FindButtons(owner)
    if #buttons == 0 then
        owner:ChatPrint("[LD Misc] Aucun func_button dans la zone (rayon : 48 unités).")
        return
    end

    for _, button in ipairs(buttons) do
        local message = string.format("[LD Misc] func_button | MapCreationID: %d | EntIndex: %d | HammerID: %s | Nom: %s",
            button:MapCreationID(), button:EntIndex(),
            tostring(button:GetKeyValues().hammerid or "?"), button:GetName())
        owner:ChatPrint(message)
        owner:PrintMessage(HUD_PRINTCONSOLE, message .. "\n")
    end
end

-- Desactive le tir secondaire ; aucun parametre ni retour.
function SWEP:SecondaryAttack() end

if CLIENT then
    local zoneColor = Color(196, 168, 140)
    local buttonColor = Color(230, 230, 220)

    -- Dessine la zone du trace et les volumes des boutons ; aucun parametre ni retour.
    function SWEP:DrawHUD()
        local owner = self:GetOwner()
        if not IsValid(owner) then return end
        local trace, buttons = FindButtons(owner)

        cam.Start3D()
        render.DrawWireframeSphere(trace.HitPos, radius, 16, 8, zoneColor, true)
        for _, button in ipairs(buttons) do
            render.DrawWireframeBox(button:GetPos(), button:GetAngles(), button:OBBMins(), button:OBBMaxs(), buttonColor, true)
        end
        cam.End3D()

        local scale = LDUI and LDUI.S or function(value) return value * ScrH() / 1080 end
        draw.SimpleText("Clic gauche : relever les ID des boutons · Rayon : 48 unités", "LD.Body",
            ScrW() / 2, ScrH() / 2 + scale(70), zoneColor, TEXT_ALIGN_CENTER)
        draw.SimpleText("Utiliser MapCreationID pour le script map_init", "LD.Body",
            ScrW() / 2, ScrH() / 2 + scale(94), buttonColor, TEXT_ALIGN_CENTER)
    end
end

