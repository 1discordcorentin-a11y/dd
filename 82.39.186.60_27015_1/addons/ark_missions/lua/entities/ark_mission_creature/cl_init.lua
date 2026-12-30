-- oink.industries
-- lua source: addons/ark_missions/lua/entities/ark_mission_creature/cl_init.lua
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

-- ============================================================================
--  LE BOT, COTE CLIENT : il n'existe que chez son proprietaire, qui est donc
--  le seul a l'entendre. Il miaule de temps en temps (plus souvent quand il
--  est calme : c'est ce qui permet de le chercher a l'oreille), feule quand
--  il prend peur, miaule doucement quand il devient curieux.
--  Quatre pensees par seconde, aucun hook.
-- ============================================================================

ARK_MISSIONS = ARK_MISSIONS or {}
local H = ARK_MISSIONS.HUMEUR or { CALME = 0, CURIEUX = 1, MEFIANT = 2, EFFRAYE = 3, APPRIVOISE = 4 }

function ENT:Initialize()
    self._miaou = CurTime() + math.Rand(1.5, 4)
    self._humeur = self:GetHumeur()
end

function ENT:Think()
    local now = CurTime()
    local esp = ARK_MISSIONS.ESPECES and ARK_MISSIONS.ESPECES[self:GetEspece()]
    local sons = esp and esp.sons
    if sons then
        local h = self:GetHumeur()
        if h ~= self._humeur then
            if h == H.EFFRAYE and sons.feule then
                self:EmitSound(sons.feule, 70, math.random(96, 106), 0.8)
            elseif h == H.CURIEUX and sons.miaule then
                self:EmitSound(sons.miaule, 62, math.random(114, 124), 0.55)
            end
            self._humeur = h
        end
        if now >= (self._miaou or 0) then
            local calme = h == H.CALME
            if h ~= H.EFFRAYE and sons.miaule then
                self:EmitSound(sons.miaule, calme and 72 or 66, math.random(90, 112), calme and 0.75 or 0.55)
            end
            self._miaou = now + (calme and math.Rand(4, 8) or math.Rand(7, 12))
        end
    end
    self:SetNextClientThink(now + 0.25)
    return true
end

function ENT:Draw()
    self:DrawModel()
end

