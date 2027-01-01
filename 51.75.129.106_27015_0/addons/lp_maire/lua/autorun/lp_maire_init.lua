-- oink.industries
-- lua source: addons/lp_maire/lua/autorun/lp_maire_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_maire — adaptation de « Slawer Mayor » 1.1.8 et de son DLC « Slawer Elections » 1.0.3
    (GModStore). Les addons payants ne sont PAS modifiés : réglages, langue, règles et corrections sont appliqués
    à l'exécution par cet addon. Décisions du 28/10/2026 :
      - maire uniquement par élection, mandat jusqu'à sa mort ou sa démission (changement de métier, départ) ;
      - impôts sur les salaires : 50 % au maximum ;
      - le maire peut se servir dans le trésor sous un plafond horaire ; au-delà, la ville passe en DICTATURE :
        annonce, bandeau, dictateur recherché, la police peut l'arrêter (arrestation = destitution) ;
      - coffre de la mairie braquable (E maintenu, 4 policiers) pour une part limitée du trésor.
    Dépendances : DarkRP, Slawer Mayor, Slawer Elections, lp_core ; facultatives : lp_armurier (indice
    économique), lp_police (carte Situation), lp_telephone (appel 17), lp_hud (alertes), lp_moderation (logs).
---------------------------------------------------------------------------]]
LPMaire = LPMaire or {}
LPMaire.Version = "1.0.7"

local base = "lp_maire/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_maire.lua")
AddCSLuaFile(base .. "cl_maire.lua")
include(base .. "sh_config.lua")
include(base .. "sh_maire.lua")

if SERVER then
    -- « lp_maire » se charge avant « lp_core » et avant les addons Slawer (ordre alphabétique) : serveur chargé ensuite
    local function chargerServeur()
        if LPMaire.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[lp_maire] lp_core est introuvable : l'adaptation de la mairie est désactivée.\n")
            return
        end
        LPMaire.ServeurCharge = true
        include(base .. "sv_maire.lua")
        include(base .. "sv_entites.lua")
    end
    if LPCore and LPCore.DB then chargerServeur()
    else
        hook.Add("PostGamemodeLoaded", "LPMaire.Serveur", chargerServeur)
        hook.Add("Initialize", "LPMaire.Serveur", chargerServeur)
    end
else
    include(base .. "cl_maire.lua")
end

