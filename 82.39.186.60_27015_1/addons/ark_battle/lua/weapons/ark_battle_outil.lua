-- oink.industries
-- lua source: addons/ark_battle/lua/weapons/ark_battle_outil.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- L'outil de pose du jeu du soir : points de retour des deux camps et tour de la zone. On se met à l'endroit voulu
-- et on clique : le point est posé sous ses pieds, dans la direction du regard.
--
-- Les gestes sont traités CÔTÉ SERVEUR, qui revérifie le rang (superadmin) : aucun message réseau n'est envoyé par
-- le client. Une touche = un geste, jamais de combinaison avec Shift. Pour l'avoir en main : SAM, battle_outil.

AddCSLuaFile()

SWEP.Base = "weapon_base"
SWEP.PrintName = "Outil du jeu du soir"
SWEP.Author = "Arkaïa"
SWEP.Instructions = "Clic gauche : poser ici · Clic droit : changer (retour Konoha, retour Kiri, zone) · R : retirer"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Category = "Arkaïa"

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

function SWEP:SetupDataTables() self:NetworkVar("Int", 0, "Mode") end

function SWEP:Initialize()
    self:SetHoldType("normal")
    if SERVER then self:SetMode(1) end
    if CLIENT and ARK_BATTLE and ARK_BATTLE._outils then ARK_BATTLE._outils[self] = true end
end

local function Geste(self, fn)
    local p, BN = self:GetOwner(), ARK_BATTLE
    if CLIENT or not (IsValid(p) and p:IsPlayer() and p:IsSuperAdmin() and BN and BN.DirePoints) then return end
    local ok, texte = fn(BN, p)
    if texte then p:ChatPrint("[" .. BN.NOM .. "] " .. texte) end
    p:EmitSound(ok and "buttons/blip1.wav" or "buttons/button10.wav", 55, 120)
    BN.DirePoints(p)
end

function SWEP:Deploy()
    if SERVER and ARK_BATTLE and ARK_BATTLE.DirePoints then ARK_BATTLE.DirePoints(self:GetOwner()) end
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.35)
    Geste(self, function(BN, p) return BN.PoserPoint(p, self:GetMode(), p:GetPos(), p:EyeAngles().y) end)
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.25)
    if SERVER then self:SetMode(self:GetMode() % 3 + 1) end
end

function SWEP:Reload()
    -- Reload se répète tant que la touche est tenue : un geste par appui
    if (self._ArkProchainR or 0) > CurTime() then return end
    self._ArkProchainR = CurTime() + 0.5
    Geste(self, function(BN, p) return BN.RetirerPoint(p, self:GetMode(), p:GetPos()) end)
end

