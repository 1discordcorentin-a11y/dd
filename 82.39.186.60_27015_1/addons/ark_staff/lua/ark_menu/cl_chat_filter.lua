-- oink.industries
-- lua source: addons/ark_staff/lua/ark_menu/cl_chat_filter.lua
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

if not CLIENT then return end

ARK_STAFF = ARK_STAFF or {}
ARK_STAFF.ChatFilter = ARK_STAFF.ChatFilter or {}

ARK_STAFF.ChatFilter.BlockPatterns = {

    "a rejoint la partie",
    "joined the game",
    "joined the server",

    -- En toutes lettres (09/10/2026) : « [ée] » ne marche pas en Lua, qui
    -- compare OCTET par octet ; « é » en fait deux en UTF-8, le motif ne
    -- reconnaissait donc jamais « quitté ». Les departs s'affichaient tous
    -- (« Le joueur X a quitté la partie (Ping trop élevé...) »), les
    -- arrivees, sans accent, etaient bien masquees.
    "a quitté la partie",
    "a quitte la partie",
    "left the game",
    "left the server",
    "timed out",
    "disconnect by user",
    "disconnected%.",

    "has been banned",
    "a [ée]t[ée] banni",
    "has been kicked",
    "a [ée]t[ée] kick",
    "has been unbanned",
    "a [ée]t[ée] d[ée]banni",
    "%[sam%].-ban",
    "%[sam%].-kick",

    "you are banned by",
    "vous .tes banni par",
    "you will be unbanned in",
    "you have been kicked",
    "%[security%]",
    "bypass de ban",
    "join spam",

    "is trying to connect",
    "tente de rejoindre",
    "join attempt",
    "tentative de connexion",

    "teleported",
    "t[ée]l[ée]port[ée]",
    "%!goto",
    "%!bring",
    "%!tp ",
    "%!return",

    "spectating",
    "no longer spectating",
}

ARK_STAFF.ChatFilter.AllowPatterns = {

}

local function MatchAny(textLow, patterns)
    for _, p in ipairs(patterns) do
        if string.find(textLow, p) then return true end
    end
    return false
end

local function ShouldBlock(text)
    if not text or text == "" then return false end
    local low = string.lower(text)
    if MatchAny(low, ARK_STAFF.ChatFilter.AllowPatterns) then return false end
    if MatchAny(low, ARK_STAFF.ChatFilter.BlockPatterns) then return true end
    return false
end

hook.Add("ChatText", "ARK_STAFF_ChatFilter", function(_, _, text, msgType)
    if msgType == "chat" then return end
    if ShouldBlock(text) then return true end
end)

local _originalAddText = chat.AddText
chat.AddText = function(...)
    local args = { ... }
    local fullText = ""
    for _, v in ipairs(args) do
        if isstring(v) then
            fullText = fullText .. " " .. v
        end
    end
    if ShouldBlock(fullText) then return end
    return _originalAddText(...)
end

print("[ARK_STAFF ChatFilter] active (block: " .. #ARK_STAFF.ChatFilter.BlockPatterns .. " patterns)")

