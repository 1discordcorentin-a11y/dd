-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_susano_parfait/cl_init.lua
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

function ENT:Draw()
    self:DrawModel()
end

-- La position et l'inclinaison sont posées ICI, sur l'entité elle-même, et
-- pour TOUT LE MONDE — pas en SetRenderOrigin/SetRenderAngles.
--
-- C'est la correction du décalage des auras. Un override de rendu ne déplace
-- que le dessin du modèle : les ancres de particules, elles, sont parentées
-- et suivent la transformée RÉELLE de l'entité. Le modèle était donc peint à
-- un endroit et ses effets calculés à un autre. L'écart passait inaperçu en
-- ligne droite et sautait aux yeux en virage, puisque l'inclinaison était
-- calculée deux fois — une fois serveur, une fois client — et que les deux
-- lissages divergeaient.
--
-- En écrivant la vraie transformée, le modèle et ses ancres partagent la même
-- source. Le serveur continue de l'écrire de son côté pour la logique ; ici
-- on la réaffirme chaque image, donc c'est cette valeur-là qui est vue.
function ENT:Initialize()
    -- Sans cette demande explicite, le Think client n'est pas rappelé à
    -- chaque image et le colosse saccaderait derrière son porteur.
    self:SetNextClientThink(CurTime())
end

function ENT:Think()
    local owner = self:GetOwner()
    if IsValid(owner) then
        self:SetPos(owner:GetPos() + Vector(0, 0, self:ArkZOffset()))

        -- EyeAngles et pas GetAngles : sur un joueur DISTANT, GetAngles().y
        -- vaut 0 côté client. Comme ce Think réaffirme la transformée à
        -- chaque image, il écrasait l'angle correct venu du serveur par 0 —
        -- le colosse restait planté face au nord pour tous les spectateurs,
        -- alors que son porteur le voyait tourner normalement.
        local pitch, roll = self:ArkComputeLean(owner)
        self:SetAngles(Angle(pitch, owner:EyeAngles().y, roll))
    end

    self:SetNextClientThink(CurTime())
    return true
end

