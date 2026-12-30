-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/entities/ent_ark_suiko_ronces/cl_init.lua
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

-- la haie vit dans ark_suiko/cl_ronces.lua : modeles, temps forts, particules, dix fois par seconde
function ENT:Think()
    local R = ARK_SUIKO and ARK_SUIKO.RONCES
    if R and R.Penser then R.Penser(self) end
    self:SetNextClientThink(CurTime() + 0.1)
    return true
end

-- les cinq segments (alpha-test : passe opaque)
function ENT:Draw()
    local R = ARK_SUIKO and ARK_SUIKO.RONCES
    if R and R.Dessiner then R.Dessiner(self) end
end

function ENT:OnRemove()
    local R = ARK_SUIKO and ARK_SUIKO.RONCES
    if R and R.Finir then R.Finir(self) end
end

