-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/entities/ent_ark_suiko_bourgeon/cl_init.lua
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

-- le bourgeon, la vague et le lotus vivent dans ark_suiko/cl_bourgeon.lua : modeles, sol, particules, dix fois par seconde
function ENT:Think()
    local B = ARK_SUIKO and ARK_SUIKO.BOURGEON_FX
    if B and B.Penser then B.Penser(self) end
    self:SetNextClientThink(CurTime() + 0.1)
    return true
end

function ENT:Draw()
    local B = ARK_SUIKO and ARK_SUIKO.BOURGEON_FX
    if B and B.Dessiner then B.Dessiner(self) end
end

function ENT:OnRemove()
    local B = ARK_SUIKO and ARK_SUIKO.BOURGEON_FX
    if B and B.Finir then B.Finir(self) end
end

