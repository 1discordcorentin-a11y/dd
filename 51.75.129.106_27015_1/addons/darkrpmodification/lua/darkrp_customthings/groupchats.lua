-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/groupchats.lua
--[[---------------------------------------------------------------------------
Group chats
---------------------------------------------------------------------------
Team chat for when you have a certain job.
e.g. with the default police group chat, police officers, chiefs and mayors can
talk to one another through /g or team chat.

HOW TO MAKE A GROUP CHAT:
Simple method:
GAMEMODE:AddGroupChat(List of team variables separated by comma)

Advanced method:
GAMEMODE:AddGroupChat(a function with ply as argument that returns whether a random player is in one chat group)
This is for people who know how to script Lua.

---------------------------------------------------------------------------]]
-- Example: GAMEMODE:AddGroupChat(TEAM_MOB, TEAM_GANG)
-- Example: GAMEMODE:AddGroupChat(function(ply) return ply:isCP() end)

--[[---------------------------------------------------------------------------
Liberty Paris (03/11/2026) : canal « Équipe » du chat (lp_hud 2.3.0, commande /g et touche d'équipe)
Les collègues d'un même service se parlent entre eux, quel que soit leur métier exact dans la catégorie.
- Police nationale + RAID : un seul canal (forces de l'ordre).
- Civils, Illégal (et toute catégorie absente de la liste) : canal du même métier seulement
  (groupe de chat n° 3 de DarkRP, actif dans disabled_defaults.lua) : un dealer ne parle pas à tous les illégaux.
Les noms sont ceux des catégories de categories.lua / jobs.lua : à garder identiques.
---------------------------------------------------------------------------]]
local LP_EQUIPES = {
    ["Police nationale"]    = "ordre",
    ["RAID"]                = "ordre",
    ["Sapeurs-pompiers"]    = "pompiers",
    ["Mairie"]              = "mairie",
    ["Transports"]          = "transports",
    ["Dépannage"]           = "depannage",
    ["DIR"]                 = "dir",
    ["Convoyeurs de fonds"] = "convoyeurs",
    ["Staff"]               = "staff",
}
local function lpEquipe(ply)
    local job = IsValid(ply) and RPExtraTeams and RPExtraTeams[ply:Team()]
    return job and LP_EQUIPES[job.category] or nil
end
-- DarkRP appelle f(expéditeur) pour savoir s'il a ce canal, puis f(destinataire, expéditeur) pour chaque joueur
DarkRP.createGroupChat(function(listener, sender)
    if not sender then return lpEquipe(listener) ~= nil end
    local e = lpEquipe(sender)
    return e ~= nil and lpEquipe(listener) == e
end)

