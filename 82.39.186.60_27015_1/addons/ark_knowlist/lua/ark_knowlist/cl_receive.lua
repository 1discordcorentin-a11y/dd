-- oink.industries
-- lua source: addons/ark_knowlist/lua/ark_knowlist/cl_receive.lua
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

if SERVER then return end

include("sh_shared.lua")

LocalPlayer().Ark_KnownCharacters = LocalPlayer().Ark_KnownCharacters or {}

net.Receive("ARK_KL_SendKnowList", function()
    local count = net.ReadUInt(16)
    local known = {}
    for _ = 1, count do
        known[net.ReadUInt(32)] = true
    end
    LocalPlayer().Ark_KnownCharacters = known
end)

net.Receive("ARK_KL_UpdateSingleKnow", function()
    local charId = net.ReadUInt(32)
    local isKnown = net.ReadBool()

    if isKnown then
        LocalPlayer().Ark_KnownCharacters[charId] = true
    else
        LocalPlayer().Ark_KnownCharacters[charId] = nil
    end
end)

function ARK_KnowList_ClientIsKnown(targetEnt)
    if not IsValid(targetEnt) or not targetEnt:IsPlayer() then return false end

    local charId = targetEnt:GetNWInt("CharacterId", 0)

    if charId <= 0 then return false end

    if targetEnt == LocalPlayer() then return true end

    return LocalPlayer().Ark_KnownCharacters[charId] == true
end

local function ARK_KnowList_PresentToTarget()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local tr = ply:GetEyeTrace()
    local target = tr.Entity

    if not ARK_MenuPeutMontrer(target) then
        ply:ChatPrint("[Know List] Vous devez regarder un joueur pour vous présenter.")
        return
    end

    if ply:GetPos():Distance(target:GetPos()) > 200 then
        ply:ChatPrint("[Know List] Le joueur est trop loin pour se présenter.")
        return
    end

    net.Start("ARK_KL_RequestKnow")
        net.WriteEntity(target)
    net.SendToServer()
end

concommand.Add("ark_presenter", function(ply)
    if ply ~= LocalPlayer() then return end
    ARK_KnowList_PresentToTarget()
end)

