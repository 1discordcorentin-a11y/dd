-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/chakra/sh_chakra.lua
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

local IsValid, math_max = IsValid, math.max

function ARK_GetChakra(ply)
    return IsValid(ply) and ply:GetNWInt("Ark_Chakra", 0) or 0
end

net.Receive("ARK_Chakra_Update", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local chakra = net.ReadUInt(16)
    ply:SetNWInt("Ark_Chakra", chakra)
end)

