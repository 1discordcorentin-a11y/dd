-- oink.industries
-- lua source: addons/ark_core/lua/weapons/gmod_tool/stools/arkaia_training.lua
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

TOOL.Category = "Arkaïa - Entraînement"
TOOL.Name = "Zone d'entraînement"
TOOL.Command = nil
TOOL.ConfigName = ""

if CLIENT then
    language.Add("tool.arkaia_training.name", "Zone d'entraînement")
    language.Add("tool.arkaia_training.desc", "Créer une zone d'entraînement persistante")
    language.Add("tool.arkaia_training.0", "Clic gauche : placer le point 1")
    language.Add("tool.arkaia_training.1", "Clic gauche : placer le point 2")
    language.Add("tool.arkaia_training.2", "Clic gauche : placer le point 3")
    language.Add("tool.arkaia_training.3", "Clic gauche : placer le point 4")
end

local PlayerPoints = PlayerPoints or {}

function TOOL:LeftClick(trace)
    local ply = self:GetOwner()
    if not IsValid(ply) then return false end
    if not ply:GetNWBool("BuilderMode", false) then return false end
    if not trace.Hit then return false end

    local stage = self:GetStage()

    if CLIENT then
        PlayerPoints[ply] = PlayerPoints[ply] or {}
        local points = PlayerPoints[ply]

        points[stage + 1] = trace.HitPos
        ply:ChatPrint("Point " .. (stage + 1) .. " / 4 placé")

        if stage >= 3 then
            net.Start("ARK_Training_SaveZone")
                for i = 1, 4 do
                    net.WriteVector(points[i])
                end
            net.SendToServer()

            PlayerPoints[ply] = nil
            self:SetStage(0)
        else
            self:SetStage(stage + 1)
        end
    end

    return true
end

function TOOL:Reload()
    local ply = self:GetOwner()
    if CLIENT and PlayerPoints[ply] then
        PlayerPoints[ply] = nil
        self:SetStage(0)
        ply:ChatPrint("Points réinitialisés.")
    end
    return true
end

function TOOL:DrawHUD()
    local ply = LocalPlayer()
    local points = PlayerPoints and PlayerPoints[ply]
    if not points then return end

    for _, pos in ipairs(points) do
        local s = pos:ToScreen()
        draw.SimpleText("●", "DermaLarge", s.x, s.y, Color(0,200,255), TEXT_ALIGN_CENTER)
    end
end

