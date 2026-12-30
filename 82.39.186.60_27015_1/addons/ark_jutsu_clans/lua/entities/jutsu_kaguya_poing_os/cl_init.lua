-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_kaguya_poing_os/cl_init.lua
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

include("shared.lua")

function ENT:Initialize()
end

function ENT:Draw()

end

function ENT:Think()
    local owner = self:GetOwner()

    if not IsValid(owner) or not owner:Alive() then
        return
    end

    self:SetNextClientThink(CurTime() + 0.1)
    return true
end

