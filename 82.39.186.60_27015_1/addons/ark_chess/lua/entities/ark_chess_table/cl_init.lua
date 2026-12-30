-- oink.industries
-- lua source: addons/ark_chess/lua/entities/ark_chess_table/cl_init.lua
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

include("shared.lua")

function ENT:Initialize()
    if ArkChess and ArkChess.Client and ArkChess.Client.Board then ArkChess.Client.Board.Init(self) end
end

function ENT:Draw()
    if ArkChess and ArkChess.Client and ArkChess.Client.Board then
        ArkChess.Client.Board.DrawTable(self)
    else
        self:DrawModel()
    end
end

function ENT:Think()
    if ArkChess and ArkChess.Client and ArkChess.Client.Board then ArkChess.Client.Board.Think(self) end
    self:SetNextClientThink(CurTime())
    return true
end

function ENT:OnRemove()
    if ArkChess and ArkChess.Client and ArkChess.Client.Board then ArkChess.Client.Board.Remove(self) end
end

