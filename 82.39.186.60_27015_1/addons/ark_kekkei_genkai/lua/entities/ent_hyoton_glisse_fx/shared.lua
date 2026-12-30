-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_hyoton_glisse_fx/shared.lua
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

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Spawnable = false

function ENT:Think()
    local owner = self:GetOwner()
    if IsValid(owner) and owner:IsPlayer() then
        self:SetPos(owner:GetPos())
        local ang = owner:GetAngles()
        ang.y = ang.y - 90
        self:SetAngles(ang)
    end
    self:NextThink(CurTime())
    return true
end

