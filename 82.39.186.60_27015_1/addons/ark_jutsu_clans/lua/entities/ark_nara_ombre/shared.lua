-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ark_nara_ombre/shared.lua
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

ENT.Type        = "anim"
ENT.Base        = "base_anim"
ENT.PrintName   = "Ombre du Kagemane"
ENT.Category    = "Arkaia | Nara"
ENT.Spawnable   = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

-- Ces quatre champs sont poses UNE fois au lancement et ne bougent plus.
-- Le client en deduit la longueur image par image (temps ecoule x vitesse) :
-- rien ne transite par tick, et l'ombre s'etire de facon parfaitement lisse.
-- Un DT Float reseau, lui, n'est mis a jour qu'au rythme des snapshots et
-- ferait avancer la bande par paliers.
function ENT:SetupDataTables()
    self:NetworkVar("Float",  0, "ExtendStart")
    self:NetworkVar("Float",  1, "ExtendSpeed")
    self:NetworkVar("Float",  2, "MaxLength")
    self:NetworkVar("Entity", 0, "LinkTarget")
end

-- Longueur de l'ombre a cet instant. Partagee : le serveur s'en sert pour la
-- detection, le client pour le rendu, et les deux tombent sur la meme valeur.
function ENT:ComputeLength()
    local caster = self:GetOwner()
    local victim = self:GetLinkTarget()

    -- Accrochee : l'ombre relie exactement les deux joueurs.
    if IsValid(victim) and IsValid(caster) then
        return caster:GetPos():Distance(victim:GetPos())
    end

    local start = self:GetExtendStart()
    if start <= 0 then return 0 end
    return math.min((CurTime() - start) * self:GetExtendSpeed(), self:GetMaxLength())
end

