-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/entities/ent_ark_aburame_nuee/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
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

-- La nuee nait quand le porteur arrive chez ce client (lancement, ou joueur qui arrive en cours de route) et se
-- reforme en Shino quand le serveur le retire (cl_effets.lua : ARK_ABURAME_NUEE). Rien n'est dessine ici.
function ENT:Initialize()
    self:SetRenderBounds(Vector(-16, -16, -16), Vector(16, 16, 16))
end

function ENT:Draw() end

function ENT:Think()
    if self.ArkPret then return end
    local ply = self:GetOwner()
    -- les variables reseau arrivent avec l'entite ; tant qu'elles manquent, on attend l'image suivante
    if not IsValid(ply) or not ARK_ABURAME_NUEE or self:GetFin() <= 0 then return end
    self.ArkPret = true
    ARK_ABURAME_NUEE.Naitre(ply, self)
end

function ENT:OnRemove()
    if self.ArkPret and ARK_ABURAME_NUEE then ARK_ABURAME_NUEE.Fin(self:GetOwner(), self) end
end

