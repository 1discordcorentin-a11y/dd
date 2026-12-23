-- oink.industries
-- lua source: addons/kvn_serflex/lua/autorun/kvn_serflex.lua






















KvnSerflex = KvnSerflex or {}

local D = "kvn_serflex/"
local function partage(f) if SERVER then AddCSLuaFile(D .. f) end include(D .. f) end
local function serveur(f) if SERVER then include(D .. f) end end
local function joueur(f) if SERVER then AddCSLuaFile(D .. f) else include(D .. f) end end

partage("sh_config.lua")
partage("sh_gestes_vues.lua")
partage("sh_gestes.lua")
partage("sh_etat.lua")
serveur("sv_mesures_donnees.lua")
serveur("sv_liens.lua")
serveur("sv_gestes.lua")
serveur("sv_compat.lua")
joueur("cl_etat.lua")
joueur("cl_repos_donnees.lua")
joueur("cl_membres.lua")
joueur("cl_scene.lua")
joueur("cl_gestes.lua")
joueur("cl_corps.lua")
joueur("cl_invite.lua")
joueur("cl_fenetre_web.lua")
joueur("cl_fenetre_web_2.lua")
joueur("cl_fenetre_web_3.lua")
joueur("cl_fenetre.lua")
joueur("cl_otage.lua")

