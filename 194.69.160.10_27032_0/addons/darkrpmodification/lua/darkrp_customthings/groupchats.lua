-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/groupchats.lua

-----------------------------------------------------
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

GAMEMODE:AddGroupChat(TEAM_ASSISTANT, TEAM_SUPERVISEUR)
GAMEMODE:AddGroupChat(TEAM_Recrue, TEAM_Recrue,TEAM_Garde,TEAM_AGENTAE,TEAM_CHEFGarde,TEAM_SYNTH)
GAMEMODE:AddGroupChat(TEAM_UT, TEAM_FIM,TEAM_SGTFIM,TEAM_AGENTMTF,TEAM_CHEFMTF)
GAMEMODE:AddGroupChat(TEAM_IA,TEAM_CONSEILLER,TEAM_ADMINISTRATEUR,TEAM_RFIM,TEAM_LFIM,TEAM_RFIM,TEAM_CE)
