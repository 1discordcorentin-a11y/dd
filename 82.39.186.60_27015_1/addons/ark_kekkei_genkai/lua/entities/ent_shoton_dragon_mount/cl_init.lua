-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_shoton_dragon_mount/cl_init.lua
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

-- ── L'ORIENTATION DU DRAGON, VUE PAR LES AUTRES ─────────────────────────────
--
--  Meme montage que le dragon Inkuton avant son correctif
--  (ent_inkuton_oiseau/cl_init.lua), a l'identique.
--
--  Le dragon est parente au pilote avec `SetLocalAngles(angle_zero)`
--  (shoton_dragon.lua:156-158), et le Think serveur (init.lua:64) ne lui rend
--  QUE le tangage. Son lacet monde est donc celui du parent : le modele du
--  joueur — lequel est masque par `SetNoDraw(true)` (shoton_dragon.lua:125),
--  si bien que le dragon EST l'avatar a l'ecran. Chez un observateur ce modele
--  traine derriere le regard et tourne par a-coups, alors que le vol suit le
--  regard a 1500 u/s (sh_shoton_dragon_move.lua). Le pilote, lui, ne voyait
--  rien : sa camera est batie sur ses propres angles de vue
--  (cl_ark_camera.lua, bloc camMode == "dragon").
--
--  Les angles de VUE sont repliques pour TOUS les joueurs : `EyeAngles()` est
--  exact sur un joueur distant. C'est la source qui manquait.
--
--  On reprend le tangage ET le lacet : `SetRenderAngles` remplace l'orientation
--  de rendu entiere, donc ne redonner que le lacet perdrait le tangage que le
--  Think serveur posait deja. Ce Think reste en place, inoffensif : il ne pilote
--  plus le rendu, seulement les angles reseau.
--
--  Purement visuel : ni physique (SOLID_NONE / MOVETYPE_NONE), ni parentage, ni
--  reseau. Ecrit dans le Draw, donc paye uniquement par les dragons reellement
--  rendus.
local ANG = Angle(0, 0, 0)

function ENT:Draw()
    local pilote = self:GetParent()
    if not IsValid(pilote) then pilote = self:GetOwner() end

    if IsValid(pilote) and pilote:IsPlayer() then
        local e = pilote:EyeAngles()
        -- Le roulis reste a zero : le pilote n'en a pas, et en injecter un
        -- ferait pencher la monture sans raison.
        ANG.p, ANG.y, ANG.r = e.p, e.y, 0
        self:SetRenderAngles(ANG)
    end

    self:DrawModel()
end

