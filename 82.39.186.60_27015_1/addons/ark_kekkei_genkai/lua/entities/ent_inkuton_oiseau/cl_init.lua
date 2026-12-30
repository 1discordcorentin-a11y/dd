-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_inkuton_oiseau/cl_init.lua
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
--  Signale en jeu le 22/08 : le pilote se voit virer et piquer, les autres
--  voient le dragon fige dans un seul angle.
--
--  Le dragon est parente au pilote avec `SetLocalAngles(angle_zero)`
--  (inkuton_oiseaux.lua) : son orientation monde est donc celle du MODELE du
--  pilote. Or ce modele ne pique jamais — le tangage d'un joueur vaut toujours
--  zero — et, pour les joueurs DISTANTS, son lacet est celui du CORPS, qui
--  traine derriere le regard et tourne par a-coups. Le pilote, lui, ne voyait
--  pas le probleme : sa camera est batie sur ses propres angles de vue.
--
--  Les angles de VUE sont repliques pour TOUS les joueurs : `EyeAngles()` est
--  exact sur un joueur distant. C'est la source qui manquait. On s'en sert pour
--  redresser l'orientation de RENDU du dragon.
--
--  `SetRenderAngles` est une surcouche purement visuelle : elle ne touche ni a
--  la physique, ni au parentage, ni au reseau. Le meme correctif existait deja
--  pour la camera de la victime (cl_inkuton_dragon_vue.lua), qui prend la meme
--  source pour la meme raison — il ne manquait que le modele lui-meme.
--
--  Ecrit dans le Draw de l'entite, donc paye UNIQUEMENT par les dragons
--  reellement rendus : pas de balayage de joueurs par image.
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

