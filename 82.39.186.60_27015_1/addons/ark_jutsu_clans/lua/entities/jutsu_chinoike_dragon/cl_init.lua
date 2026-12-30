-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_chinoike_dragon/cl_init.lua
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
--  Meme defaut que sur le dragon Inkuton (ent_inkuton_oiseau/cl_init.lua), a
--  une moitie pres.
--
--  Le dragon est parente au pilote (chinoike_dragon.lua:119) et son Think
--  serveur (init.lua:45) ne lui rend QUE le tangage : `SetLocalAngles(
--  Angle(owner:EyeAngles().p, 0, 0))`. Le lacet local reste donc a zero a vie,
--  et le lacet MONDE du dragon est integralement celui du parent — c'est-a-dire
--  le modele du joueur. Chez un observateur, ce modele traine derriere le
--  regard et tourne par a-coups : le dragon file a 1500 u/s
--  (sh_chinoike_dragon_move.lua) dans une direction que son corps n'indique
--  pas.
--
--  Le correctif existait deja juste en dessous, mais garde par
--  `owner == LocalPlayer()` : il ne s'appliquait donc jamais a un dragon
--  distant. C'etait tout le trou.
--
--  Les angles de VUE sont repliques pour TOUS les joueurs : `EyeAngles()` est
--  exact sur un joueur distant. On s'en sert pour redresser le rendu.
--
--  On ne reprend PAS le `SetRenderOrigin` du pilote pour les autres : il masque
--  le retard d'interpolation de sa propre entite, mais a distance il
--  superposerait deux interpolations et ferait trembler le modele. Seuls les
--  angles manquaient.
local ANG = Angle(0, 0, 0)

function ENT:Draw()
    local owner = self:GetOwner()
    if not IsValid(owner) then owner = self:GetParent() end

    if IsValid(owner) and owner == LocalPlayer() and owner:GetNWBool("Ark_IsDragonForm", false) then
        local pos = owner:GetPos()
        local ang = owner:EyeAngles()
        ang.r = 0
        self:SetRenderOrigin(pos)
        self:SetRenderAngles(ang)
        self.DragonCORide = true
    else
        -- Sortie de l'etat pilote : on rend l'origine au moteur, sinon
        -- l'override reste fantome.
        if self.DragonCORide then
            self:SetRenderOrigin(nil)
            self:SetRenderAngles(nil)
            self.DragonCORide = false
        end

        -- Le dragon d'un AUTRE joueur. Le roulis reste a zero : le pilote n'en
        -- a pas, et en injecter un ferait pencher la monture sans raison.
        if IsValid(owner) and owner:IsPlayer() then
            local e = owner:EyeAngles()
            ANG.p, ANG.y, ANG.r = e.p, e.y, 0
            self:SetRenderAngles(ANG)
        end
    end

    self:DrawModel()
end

function ENT:OnRemove()
    if self.DragonCORide then
        self:SetRenderOrigin(nil)
        self:SetRenderAngles(nil)
        self.DragonCORide = false
    end
end

