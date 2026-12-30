-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/entities/ent_ark_suiko_pollen/shared.lua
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

-- Nuage du Pollen du Sommeil (rang C, v2). Aucune physique, aucune collision : le centre au sol, et (serveur) le
-- registre de ses fleurs geantes ent_ark_suiko_pollen_fleur. Le serveur decide de tout (ark_suiko/sv_pollen.lua) ; le
-- client dessine le bord de la zone et le tapis de fleurs (ark_suiko/cl_pollen.lua), chaque fleur se dessine elle-meme.
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pollen Suiko"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

-- la zone : fleurs a PLACE x rayon du centre, chacune couvre PORTEE x rayon ; pieds de la cible entre BAS et HAUT du sol
-- de la fleur, vue depuis la corolle (COEUR u au-dessus de son pied). Avec les cinq fleurs, tout le disque est couvert.
ENT.PLACE, ENT.PORTEE = 0.6, 0.65
ENT.BAS, ENT.HAUT = -64, 220
ENT.COEUR = 90
-- memes temps que la fleur (ent_ark_suiko_pollen_fleur) : la corolle se referme puis la fleur rentre sous terre
ENT.FERME, ENT.RENTRE = 0.5, 0.7

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Lanceur")
    self:NetworkVar("Float", 0, "Debut")    -- le sol se fend
    self:NetworkVar("Float", 1, "Fin")      -- la zone s'eteint, les corolles se referment
    self:NetworkVar("Float", 2, "Rayon")
    self:NetworkVar("Float", 3, "Actif")    -- les corolles s'ouvrent : la zone s'allume
end

--- quand tout est rentre sous terre (une fin avant l'ouverture ne referme rien : les boutons rentrent tout de suite)
function ENT:FinVie()
    local f = self:GetFin()
    return f + (f > self:GetActif() and self.FERME or 0) + self.RENTRE
end

