-- oink.industries
-- lua source: addons/lp_payday/lua/autorun/lp_payday_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_payday — adaptation de « PAYDAY Bank Robbery System » 1.9.9 (ToBadForYou, GModStore)
    L'addon payant n'est PAS modifié : réglages, métiers, langue, conditions et corrections sont appliqués à
    l'exécution par cet addon. Décisions du 28/10/2026 : pas de caméras, pas de détecteurs de métaux, pas de
    badges ; caches d'armes avec armes TFA ; perceuse / explosif vendus par le vendeur d'armes ; 4 policiers,
    2 h entre deux braquages de la banque ; butin : 350 000 € par braquage complet (28/12).
    Dépendances : DarkRP, PAYDAY Bank Robbery + tbfy_shared_v2, lp_core ; facultatives : lp_armurier (indice,
    matériel), lp_police, lp_telephone, lp_reddition, lp_moderation (logs « Braquage de banque (PAYDAY) »).
---------------------------------------------------------------------------]]
LPPD = LPPD or {}
LPPD.Version = "1.0.12"   -- 28/12 : butin des coffres-forts fixé à ButinTotal (350 000 € par braquage complet), partagé entre les coffres-forts posés ; 1.0.11 (21/12) : caisses d'armes du commissariat : PM, fusils, précision et Barrett M82 (plus de pistolets) ; 1.0.10 (10/12) : alerte police aux caisses d'armes, armes FA:S ; 1.0.9 (07/11) valeurs × 0,6 ; 1.0.8 (05/11) lp_payday_vider / _emplacements

local base = "lp_payday/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_payday.lua")
AddCSLuaFile(base .. "cl_payday.lua")
include(base .. "sh_config.lua")
include(base .. "sh_payday.lua")

if SERVER then
    -- « lp_payday » se charge avant « lp_core » et avant PAYDAY (ordre alphabétique) : serveur chargé ensuite
    local function chargerServeur()
        if LPPD.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[lp_payday] lp_core est introuvable : l'adaptation de PAYDAY est désactivée.\n")
            return
        end
        LPPD.ServeurCharge = true
        include(base .. "sv_payday.lua")
        include(base .. "sv_fichiers.lua")
    end
    if LPCore and LPCore.DB then chargerServeur()
    else
        hook.Add("PostGamemodeLoaded", "LPPD.Serveur", chargerServeur)
        hook.Add("Initialize", "LPPD.Serveur", chargerServeur)
    end
else
    include(base .. "cl_payday.lua")
end

