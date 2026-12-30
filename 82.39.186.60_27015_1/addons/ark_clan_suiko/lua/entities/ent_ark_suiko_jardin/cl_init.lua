-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/entities/ent_ark_suiko_jardin/cl_init.lua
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

-- le jardin vit dans ark_suiko/cl_jardin.lua : modeles, temps forts, particules et lumiere 10 fois par seconde
function ENT:Think()
    local J = ARK_SUIKO and ARK_SUIKO.JARDIN_FX
    if J and J.Penser then J.Penser(self) end
    self:SetNextClientThink(CurTime() + 0.1)
    return true
end

-- le tronc, les branches, la couronne et les petales (alpha-test : passe opaque)
function ENT:Draw(drapeaux)
    local J = ARK_SUIKO and ARK_SUIKO.JARDIN_FX
    if J and J.Dessiner then J.Dessiner(self, drapeaux) end
end

-- les halos
function ENT:DrawTranslucent()
    local J = ARK_SUIKO and ARK_SUIKO.JARDIN_FX
    if J and J.Lueur then J.Lueur(self) end
end

function ENT:OnRemove()
    local J = ARK_SUIKO and ARK_SUIKO.JARDIN_FX
    if J and J.Finir then J.Finir(self) end
end

