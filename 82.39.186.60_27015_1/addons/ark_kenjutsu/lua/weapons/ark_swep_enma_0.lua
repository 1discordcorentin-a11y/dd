-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_enma.lua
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
SWEP.PrintName = "Enma"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_jutsu_hiruzen_baton_henma_worldmodel/arkaia_jutsu_hiruzen_baton_henma_worldmodel.mdl"
SWEP.Spawnable = true
SWEP.Damage = 190

function SWEP:DoSlash(attackType)
    if SERVER then
        local ply = self:GetOwner()
        if IsValid(ply) and ply:GetNWBool("Ark_EnmaExtension", false) then
            local abCfg = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetAbility("ark_swep_enma")
            self.Range = abCfg and abCfg.extendedRange or 300
        else
            local cfg = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig("ark_swep_enma")
            self.Range = cfg and cfg.range or 85
        end
    end
    return self.BaseClass.DoSlash(self, attackType)
end

