-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/entities/ent_ark_suiko_jardin/shared.lua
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

-- Jardin du Renouveau du clan Suiko (rang S) : la glycine geante. Plantee au pied de l'arbre, elle porte ses heures, son
-- rayon et ses huit vagues de grappes (sa vie, sans barre). Le serveur decide de tout (ark_suiko/sv_jardin.lua) ; le client
-- dessine l'arbre, la pluie de petales et le sol fleuri (ark_suiko/cl_jardin.lua).
-- Pendant la tenue, le tronc se frappe (boite TRONC_BAS / TRONC_HAUT) ; les joueurs, eux, le traversent.
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Jardin Suiko"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

-- le cylindre protege, relatif au sol ; le coeur de la couronne ; la boite du tronc
ENT.BAS, ENT.HAUT = -160, 1300
ENT.COEUR = Vector(0, 0, 620)
ENT.TRONC_BAS, ENT.TRONC_HAUT = Vector(-120, -120, 0), Vector(120, 120, 560)
-- apres la tenue (s) : la tempete (sautee si le jardin est coupe), puis le tronc qui rentre sous terre
ENT.TEMPS_TEMPETE, ENT.TEMPS_RETOMBEE = 2, 2

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Lanceur")
    self:NetworkVar("Float", 0, "Debut")
    self:NetworkVar("Float", 1, "Montee")
    self:NetworkVar("Float", 2, "Eclosion")
    self:NetworkVar("Float", 3, "Fin")
    self:NetworkVar("Float", 4, "Rayon")
    self:NetworkVar("Float", 5, "Lacet")
    self:NetworkVar("Int", 0, "Vagues")
    self:NetworkVar("Bool", 0, "Tempete")
end

