-- oink.industries
-- lua source: addons/limule_mechanic_system/lua/weapons/weapon_mechanic_wrench.lua
AddCSLuaFile()

-- Clé du mécanicien (équipages de chars, distribuée par limule_kits).
-- LBDH : réécrite au passage à LimuleLib v3. Tout se décide sur le SERVEUR (mechanic_system/server) :
-- le clic gauche commence ou arrête une réparation, le clic droit demande un diagnostic. L'arme ne fait plus
-- que relayer les clics et afficher la barre (NetworkVars posées par le serveur). Avant, le clic n'était traité
-- que côté client (rien en solo) et la réussite était envoyée par le client.
-- Sans LimuleLib v3, l'arme se charge quand même mais ne fait rien (et le dit au clic).

local function L(cle, repli)
    if Limule and Limule.Booted and Limule.L then return Limule.L(cle) end
    return repli
end

SWEP.PrintName = L("lbdh_mecano.arme.nom", "Outils de réparation")
SWEP.Author = "Limule, LBDH"
SWEP.Purpose = L("lbdh_mecano.arme.but", "Répare les véhicules terrestres, leurs roues et les chars.")
SWEP.Instructions = L("lbdh_mecano.arme.instr", "Clic gauche : réparer · Clic droit : diagnostiquer")
SWEP.Category = "Limule WW2"

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.Slot = 0
SWEP.SlotPos = 4

SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType("melee")
end

-- État de la réparation, écrit par le serveur (sv_repair_logic.lua, majArme) et lu par le HUD.
function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "MecaActif")
    self:NetworkVar("Bool", 1, "MecaPause")
    self:NetworkVar("Float", 0, "MecaDebut")
    self:NetworkVar("Float", 1, "MecaDuree")
    self:NetworkVar("Float", 2, "MecaFait")
    self:NetworkVar("Int", 0, "MecaGenre")
end

local function pret()
    return LimuleMechanic and LimuleMechanic.Clic and LimuleMechanic.A and LimuleMechanic.A.state == "loaded"
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.6)
    if CLIENT then return end
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    if not pret() then
        -- la lib (donc ses traductions) manque : les deux langues en clair
        ply:ChatPrint("[LBDH] Réparations indisponibles (LimuleLib v3 absente). / Repairs unavailable (LimuleLib v3 missing).")
        return
    end
    LimuleMechanic.Clic(ply, self)
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 1)
    if CLIENT or not pret() then return end
    local ply = self:GetOwner()
    if IsValid(ply) then LimuleMechanic.Diagnostic(ply, self) end
end

function SWEP:Holster()
    if SERVER and pret() then LimuleMechanic.Rangee(self:GetOwner(), self) end
    return true
end

function SWEP:OnRemove()
    if SERVER and pret() then LimuleMechanic.Rangee(self:GetOwner(), self) end
end

function SWEP:OnDrop()
    if SERVER and pret() then LimuleMechanic.Rangee(self:GetOwner(), self) end
end

if CLIENT then
    -- Le HUD (barre et aide) est dessiné par mechanic_system/client/cl_hud.lua (LimuleLib v3).
    function SWEP:DrawHUD()
        if LimuleMechanic and LimuleMechanic.DessinerHUD then LimuleMechanic.DessinerHUD(self) end
    end
end

