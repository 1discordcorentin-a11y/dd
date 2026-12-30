-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/entities/ent_ark_suiko_pollen_fleur/cl_init.lua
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

-- tout est dans ark_suiko/cl_pollen.lua (S.POLLEN : Penser 10 fois par seconde, Dessiner, Finir)
function ENT:Initialize() end

function ENT:Think()
    local P = ARK_SUIKO and ARK_SUIKO.POLLEN
    if P and P.Penser then P.Penser(self) end
    self:SetNextClientThink(CurTime() + 0.1)
    return true
end

function ENT:Draw()
    local P = ARK_SUIKO and ARK_SUIKO.POLLEN
    if P and P.Dessiner then P.Dessiner(self) end
end

function ENT:OnRemove()
    local P = ARK_SUIKO and ARK_SUIKO.POLLEN
    if P and P.FinirFleur then P.FinirFleur(self) end
end

