-- oink.industries
-- lua source: addons/limule_propslimit/lua/autorun/limule_propslimit.lua
--[[----------------------------------------------------------------------------
    limule_propslimit — loader

    Système UNIQUE de limite de props du serveur LBDH : limite par grade et par job,
    réglable par les superadmins dans `limule_menu` (onglet "Limites de props").

    Pattern IDENTIQUE à limule_kits (dont l'onglet de config s'affiche correctement) :
      - fichiers `shared/*.lua` : AddCSLuaFile + include sur les DEUX realms
        (le client en a besoin pour enregistrer l'onglet de config) ;
      - fichiers `server/*.lua` : include serveur uniquement (enforcement) ;
      - chargement gaté sur la disponibilité de LimuleLib : immédiat si déjà prête,
        sinon au hook `LimuleLib.Ready` émis en fin de chargement de la lib.

    IMPORTANT : les fichiers client (shared/) ne descendent chez un joueur qu'après
    un VRAI redémarrage du serveur (le AddCSLuaFile ci-dessous doit tourner au boot)
    PUIS une reconnexion du client. Un déploiement incrémental / refresh lua ne
    suffit pas pour un NOUVEL addon. (Kits s'affiche parce qu'il était déjà présent
    au dernier redémarrage.)
------------------------------------------------------------------------------]]

LimulePropsLimit = LimulePropsLimit or {}

local function Load()
    local root = "limule_propslimit/"

    -- Shared : config serveur + résolveur (client = onglet, serveur = application).
    for _, f in ipairs(file.Find(root .. "shared/*.lua", "LUA")) do
        if SERVER then AddCSLuaFile(root .. "shared/" .. f) end
        include(root .. "shared/" .. f)
    end

    -- Server : application de la limite (hook + diagnostic).
    if SERVER then
        for _, f in ipairs(file.Find(root .. "server/*.lua", "LUA")) do
            include(root .. "server/" .. f)
        end
        print("[limule_propslimit] Chargé — limite active + config enregistrée.")
    end
end

-- LimuleLib peut se charger APRÈS cet addon (ordre alphabétique des dossiers).
if LimuleLib and LimuleLib.Loaded then
    Load()
else
    hook.Add("LimuleLib.Ready", "LimulePropsLimit_Load", Load)
end

