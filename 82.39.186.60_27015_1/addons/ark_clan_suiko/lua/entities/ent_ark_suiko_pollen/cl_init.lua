-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/entities/ent_ark_suiko_pollen/cl_init.lua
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

function ENT:Initialize()
    self.ArkSuikoBornes = false
end

-- le nuage : particules emises 4 fois par seconde (ark_suiko/cl_pollen.lua)
function ENT:Think()
    local P = ARK_SUIKO and ARK_SUIKO.POLLEN
    if P then P.Nuage(self) end
    self:SetNextClientThink(CurTime() + 0.25)
    return true
end

function ENT:Draw() end

-- l'anneau de petales au sol, qui marque le bord de la zone
function ENT:DrawTranslucent()
    local P = ARK_SUIKO and ARK_SUIKO.POLLEN
    if P then P.Anneau(self) end
end

function ENT:OnRemove()
    local P = ARK_SUIKO and ARK_SUIKO.POLLEN
    if P then P.Finir(self) end
end

