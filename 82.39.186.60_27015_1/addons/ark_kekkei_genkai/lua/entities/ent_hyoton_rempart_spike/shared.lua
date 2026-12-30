-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_hyoton_rempart_spike/shared.lua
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

ENT.Type = "anim"; ENT.Base = "base_anim"; ENT.Spawnable = false

-- Une seule pique par ligne porte l'effet de particules lourd (voir OPTIMISATION.md :
-- "jamais de burst d'entites, effet lourd = 1 par ligne/zone"). La DTVar est repliquee
-- avec l'entite : fiable, contrairement a un champ Lua serveur.
function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "FxCarrier")
end

