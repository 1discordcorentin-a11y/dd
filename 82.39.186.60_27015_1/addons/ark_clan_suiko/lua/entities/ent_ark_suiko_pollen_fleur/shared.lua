-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/entities/ent_ark_suiko_pollen_fleur/shared.lua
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

-- Une des cinq fleurs geantes du Pollen du Sommeil (rang C, v2), au pied de laquelle le sol s'ouvre. Posee a son sol,
-- tournee vers le centre du nuage (+x local). Frappable de l'ouverture a la fermeture : les joueurs la traversent, les
-- coups et les projectiles la touchent (ArkDamageableSummon). Le serveur decide (ark_suiko/sv_pollen.lua), le client la
-- dessine (ark_suiko/cl_pollen.lua).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Fleur du Pollen Suiko"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

-- temps du modele (s) : sortie de terre, ouverture, fermeture, retour sous terre, fanaison (fleur detruite)
ENT.MONTE, ENT.OUVRE, ENT.FERME, ENT.RENTRE, ENT.FANE = 0.8, 0.4, 0.5, 0.7, 1.2
-- ce qu'on frappe : la tige et la corolle (a l'echelle 1)
ENT.BOITE_BAS, ENT.BOITE_HAUT = Vector(-60, -60, 0), Vector(60, 60, 160)

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Nuage")
    self:NetworkVar("Float", 0, "Debut")     -- le sol se fend
    self:NetworkVar("Float", 1, "Actif")     -- la corolle s'ouvre
    self:NetworkVar("Float", 2, "Fin")       -- la corolle se referme
    self:NetworkVar("Float", 3, "Chute")     -- 0 : debout ; sinon l'heure ou elle a ete abattue
    self:NetworkVar("Float", 4, "Echelle")
    self:NetworkVar("Int", 0, "Indice")      -- 1 a 5, sa place autour du nuage
end

--- ouverte et frappable a `now`
function ENT:Debout(now)
    return self:GetChute() <= 0 and now >= self:GetActif() and now < self:GetFin()
end

--- quand elle a fini de rentrer sous terre
function ENT:FinVie()
    local c = self:GetChute()
    if c > 0 then return c + self.FANE end
    local f = self:GetFin()
    return f + (f > self:GetActif() and self.FERME or 0) + self.RENTRE
end

