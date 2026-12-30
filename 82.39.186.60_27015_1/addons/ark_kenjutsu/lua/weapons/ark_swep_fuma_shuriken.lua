-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_fuma_shuriken.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

AddCSLuaFile()

SWEP.Base = "ark_swep_base_kenjutsu"
SWEP.PrintName = "Shuriken Fuma"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_arme_shuriken/arkaia_arme_shuriken.mdl"
SWEP.ViewModel = "models/slayn/arkaia/arkaia_arme_shuriken/arkaia_arme_shuriken.mdl"
SWEP.Spawnable = true
SWEP.Damage = 42
SWEP.AlwaysUseHandOffsetCSM = true

if CLIENT then
    net.Receive("ARK_KenFuma_TeleportFX", function()
        local oldPos = net.ReadVector()
        local newPos = net.ReadVector()

        local function puff(at)
            pcall(function()
                ParticleEffect("arkaia_smoke_jump_2", at + Vector(0, 0, 14), angle_zero, nil)
            end)
        end

        puff(oldPos)
        puff(newPos)
        sound.Play("ark_sound/teleport.wav", oldPos, 82, 100, 1)
        sound.Play("ark_sound/teleport.wav", newPos, 82, 100, 1)
    end)

    function SWEP:DrawWorldModel()
        local ply = self:GetOwner()
        if IsValid(ply) and ply:GetNWBool("Ark_KenFumaHideWM", false) then return end
        if self.BaseClass and self.BaseClass.DrawWorldModel then
            self.BaseClass.DrawWorldModel(self)
        else
            self:DrawModel()
        end
    end
end

function SWEP:Holster()
    if SERVER then
        local ply = self:GetOwner()
        if IsValid(ply) and ARK_KenFuma_Cleanup then ARK_KenFuma_Cleanup(ply) end
    end
    if self.BaseClass and self.BaseClass.Holster then return self.BaseClass.Holster(self) end
    return true
end

function SWEP:Think()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    if not ply:GetNWBool("InKenjutsu", false) then
        if SERVER then
            if ply.Ark_GunbaiActive then
                ply.Ark_GunbaiActive = false
                timer.Remove("Ark_GunbaiEnd_" .. ply:SteamID())
                if IsValid(ply.Ark_GunbaiParticle) then
                    ply.Ark_GunbaiParticle:Remove()
                    ply.Ark_GunbaiParticle = nil
                end
            end
            ply:StripWeapon(self:GetClass())
        end
        return
    end

end

