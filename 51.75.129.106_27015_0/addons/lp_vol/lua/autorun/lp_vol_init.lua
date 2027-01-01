-- oink.industries
-- lua source: addons/lp_vol/lua/autorun/lp_vol_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_vol — vol de véhicules et piratage (23/10/2026)
    1.2.0 (29/10) : plus de métier « Voleur » ; l'outil s'achète au vendeur d'armes (lp_armurier 1.0.11) et sert à tout
    joueur qui n'est pas dans un métier de service public (Config.CategoriesInterdites).
    Outil unique : « hacktool » de l'addon payant Hackable server cabinet (Chorbier, GModStore), NON modifié :
      - portes et keypads : comportement de l'addon (portes des bâtiments publics refusées) ;
      - véhicules Glide : branchés ici (l'addon ne gère que les véhicules Source) → déverrouillé, marqué « volé » ;
      - armoires serveur : seule l'option « Voler de l'argent » est gardée, avec délai par armoire et minimum de policiers.
    Receleur (PNJ posé par le staff) : rachète un véhicule volé (part du prix catalogue) ; le véhicule retourne au garage du
    propriétaire avec des frais de récupération (lp_garage 1.7.0, colonne fourrière).
    1.4.0 (17/12/2026) : distributeurs Blue's ATM piratables avec l'outil (sv_distributeur) ; appel 17 automatique 15 s après le début.
    1.3.1 (06/12/2026) : toutes les portes du serveur se crackent avec l'outil (banque, bâtiments publics : Config.PortesPubliques = false).
    1.3.0 (11/11/2026) : le receleur prend aussi un véhicule simplement conduit par le vendeur (sans l'outil), sans minimum de
    policiers ; frais de récupération 10 % → 20 % (pour qu'un faux vol entre complices ne rapporte rien).
    Correctifs de sécurité de l'addon : messages réseau « hack_tool.gui » et « hacktool_server_cmd » remplacés (sv_outil, sv_armoire).

    Dépendances : DarkRP, Glide, lp_core, lp_garage 1.7.0, Hackable server cabinet (+ Workshop 1809848125) ;
    facultatives : lp_police (comptage des agents), lp_telephone (appels 17).
---------------------------------------------------------------------------]]
LPVol = LPVol or {}
LPVol.Version = "1.4.0"

local base = "lp_vol/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "cl_vol.lua")
include(base .. "sh_config.lua")

if SERVER then
    local function chargerServeur()
        if LPVol.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[lp_vol] lp_core est introuvable : le métier de voleur est désactivé.\n")
            return
        end
        LPVol.ServeurCharge = true
        include(base .. "sv_outil.lua")
        include(base .. "sv_receleur.lua")
        include(base .. "sv_armoire.lua")
        include(base .. "sv_distributeur.lua")    -- 1.4.0 : piratage des distributeurs
    end
    if LPCore and LPCore.DB then chargerServeur()
    else hook.Add("Initialize", "LPVol.Serveur", function() chargerServeur() end) end
else
    include(base .. "cl_vol.lua")
end

