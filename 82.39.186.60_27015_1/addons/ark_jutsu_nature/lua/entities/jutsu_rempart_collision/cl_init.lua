-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_rempart_collision/cl_init.lua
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

-- Invisible : on voit le mur (jutsu_rempart_de_terre), on bute sur cette boite.
function ENT:Draw() end

-- La meme boite que le serveur, des que ses bornes sont arrivees : sans elle,
-- le client predirait un passage que le serveur refuse (le joueur tremblerait
-- contre le mur).
function ENT:Think()
    if self.ArkBornes then return end
    local mn, mx = self:GetMini(), self:GetMaxi()
    if mn == vector_origin and mx == vector_origin then return end
    self:Solidifier(mn, mx)
end

