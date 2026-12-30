-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_salamandre/shared.lua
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

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Salamandre"
ENT.Author = "Arkaia"
ENT.Spawnable = false

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "SalamandreLevel")
    self:NetworkVar("Float", 0, "SalamandreScale")
    -- PV propres de la salamandre : la jauge du maitre les lit cote client.
    self:NetworkVar("Int", 1, "InvocPV")
    self:NetworkVar("Int", 2, "InvocPVMax")
end

-- Contrat « invocation frappable », le meme que l'Enma, le boss et le pantin
-- Yamanaka : les techniques qui visent une entite frappable appellent Alive()
-- avant de frapper. Vivante tant qu'il lui reste des PV.
function ENT:Alive()
    return self:GetInvocPV() > 0
end

