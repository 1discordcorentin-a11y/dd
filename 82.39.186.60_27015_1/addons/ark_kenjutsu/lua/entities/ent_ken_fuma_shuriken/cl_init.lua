-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/entities/ent_ken_fuma_shuriken/cl_init.lua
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
    local mdl = self:GetNWString("KenFumaVisMdl", "")
    if mdl == "" then mdl = self.VisualModel or ENT.VisualModel end
    self:SetModel(mdl)
    local sc = self:GetNWFloat("KenFumaVisScale", 1)
    if self.SetModelScale then self:SetModelScale(sc, 0) end
end

