-- oink.industries
-- lua source: addons/lp_livraison/lua/autorun/lp_livraison_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_livraison 1.2.0 (14/11/2026) — métier Livreur « Liberty Eats »
    - Restaurants (PNJ) et adresses de livraison posés par le staff (commandes console, accès ULX « lp_livraison_gerer »).
    - 1.2.0 : les commandes arrivent sur le téléphone (offre à accepter ou refuser dans l'appli « Liberty Eats »),
      plus au comptoir ; pause / reprise dans l'appli ; 3 offres sans réponse = mis en pause.
    - Récupérer au restaurant (E), livrer à pied à l'adresse (E). Paie selon la distance, bonus de rapidité, pourboire ;
      moitié en retard, rien si la commande expire. Annulée si le livreur meurt, change de métier ou se déconnecte.
    - 1.1.0 : PNJ des restaurants visibles seulement par les livreurs (et le staff en service) ; page « Livraison » du
      panneau staff F6 (poser, voir dans le monde, aller à, retirer) ; lp_livraison_retirer <id>.
    - Sac « Liberty Eats » visible sur le dos des livreurs (modèle du pack Workshop « Liberty Paris - Livraison »).
    Le serveur décide de tout : position réelle du joueur, délais, paie. Le client affiche seulement.
    Dépendances : DarkRP, lp_core, lp_hud ; facultatives : lp_telephone (appli), lp_inventaire (étiquette du PNJ).
---------------------------------------------------------------------------]]
LPLivraison = LPLivraison or {}
LPLivraison.Version = "1.3.0"

AddCSLuaFile("lp_livraison/sh_config.lua")
AddCSLuaFile("lp_livraison/cl_livraison.lua")
AddCSLuaFile("lp_livraison/cl_sac.lua")
AddCSLuaFile("lp_livraison/cl_appli.lua")
AddCSLuaFile("lp_livraison/cl_staff.lua")
include("lp_livraison/sh_config.lua")

if SERVER then
    include("lp_livraison/sv_livraison.lua")
    include("lp_livraison/sv_adresses.lua")      -- 1.3.0 : adresses aléatoires (portes de la carte)
else
    include("lp_livraison/cl_livraison.lua")
    include("lp_livraison/cl_sac.lua")
    include("lp_livraison/cl_appli.lua")
    include("lp_livraison/cl_staff.lua")
end

