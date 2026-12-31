-- oink.industries
-- lua source: addons/lp_armurier/lua/autorun/lp_armurier_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_armurier — vendeur d'armes itinérant (marché noir) (28/10/2026)
    - Apparaît une fois par heure, pendant 20 minutes, à l'un des points posés par le staff (tiré au hasard).
    - Annonce à tous les joueurs à son arrivée (secteur), rappel 2 minutes avant son départ.
    - Vend les armes du catalogue et des gilets pare-balles (munitions : F4), en argent liquide uniquement ; stock limité par passage.
    - Prix dynamiques, recalculés à chaque passage :
        richesse médiane des personnages actifs (liquide + banque)  ×  rareté (ventes 24 h + armes déjà en circulation)
        ×  petite variation aléatoire ; le prix d'une arme monte aussi à chaque vente pendant le passage.
    - Chaque arme vendue reçoit un numéro de série (suivi par lp_inventaire) et est journalisée.
    Dépendances : DarkRP, lp_core, lp_hud ; facultatives : lp_inventaire (numéro de série, armes en circulation),
    lp_economie (soldes bancaires dans l'indice), lp_police (policiers refusés), lp_moderation (logs argent).
---------------------------------------------------------------------------]]
LPArm = LPArm or {}
LPArm.Version = "1.2.1"

local base = "lp_armurier/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_armurier.lua")
AddCSLuaFile(base .. "cl_annonce.lua")
AddCSLuaFile(base .. "cl_boutique.lua")
AddCSLuaFile(base .. "cl_staff.lua")
include(base .. "sh_config.lua")
include(base .. "sh_armurier.lua")

if SERVER then
    -- « lp_armurier » se charge avant « lp_core » (ordre alphabétique) : serveur chargé quand lp_core est là.
    -- lp_core se connecte à la base à PostGamemodeLoaded (connexion asynchrone) : nos migrations sont déclarées avant.
    local function chargerServeur()
        if LPArm.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[lp_armurier] lp_core est introuvable : le vendeur d'armes est désactivé.\n")
            return
        end
        LPArm.ServeurCharge = true
        include(base .. "sv_armurier.lua")
    end
    if LPCore and LPCore.DB then chargerServeur()
    else
        hook.Add("PostGamemodeLoaded", "LPArm.Serveur", chargerServeur)
        hook.Add("Initialize", "LPArm.Serveur", chargerServeur)
    end
else
    -- « lp_armurier » se charge avant « lp_hud » : interface chargée à l'Initialize
    local function chargerClient()
        if LPArm.ClientCharge then return end
        LPArm.ClientCharge = true
        include(base .. "cl_annonce.lua")
        include(base .. "cl_boutique.lua")
        include(base .. "cl_staff.lua")         -- page du panneau staff (lp_moderation), si présent
    end
    if LPHud then chargerClient() else hook.Add("Initialize", "LPArm.Client", chargerClient) end
end

