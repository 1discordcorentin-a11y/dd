-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_rempart_collision/shared.lua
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

-- La masse solide du Rempart de terre : une boite orientee aux dimensions du
-- mur VISIBLE, faite d'un objet physique fige (voir init.lua). Ses bornes sont
-- diffusees aux clients, qui posent la meme boite : leur prediction de
-- mouvement bute au meme endroit que le serveur.
ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Doton - masse du rempart"
ENT.Spawnable = false
ENT.AdminOnly = false
ENT.PhysgunDisabled = true

function ENT:SetupDataTables()
    self:NetworkVar("Vector", 0, "Mini")
    self:NetworkVar("Vector", 1, "Maxi")
end

--- La boite orientee (mn, mx), dans le repere de l'entite : une seule piece
--- convexe, immobile, posee une fois. Meme recette que les murs des natures
--- (ark_nt_collision), en jeu depuis octobre.
function ENT:Solidifier(mn, mx)
    self:PhysicsInitBox(mn, mx)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_NONE)
    self:EnableCustomCollisions(true)
    self:SetCollisionBounds(mn, mx)
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(false)
        phys:Sleep()
    end
    self.ArkBornes = { mn, mx }
end

