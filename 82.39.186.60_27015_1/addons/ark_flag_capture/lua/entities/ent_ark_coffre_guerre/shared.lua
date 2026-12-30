-- oink.industries
-- lua source: addons/ark_flag_capture/lua/entities/ent_ark_coffre_guerre/shared.lua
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

-- Le coffre de guerre : il apparaît sur un drapeau pris par une opération, se
-- porte sur le dos et se livre au trésorier du village (sv_flag_coffre.lua).
-- Jamais posé à la main, jamais permaproppé (préfixe ent_ark_).

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Coffre de guerre"
ENT.Author = "Arkaïa"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "CoffreNom")
    self:NetworkVar("String", 1, "CoffreVillage")
    self:NetworkVar("Entity", 0, "Porteur")
end

