-- oink.industries
-- lua source: addons/lp_convoyeur/lua/autorun/lp_convoyeur_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_convoyeur — convoyeur de fonds (28/10/2026)
    Remplace « Cash Logistics System » (GModStore) : son code n'est PAS utilisé (braquage instantané, erreurs Lua,
    coffre pillable sans braquage, mallette ramassable par tous, argent créé de rien) ; seul son contenu (modèles
    mallette / coffre, Workshop 1822967888) peut être utilisé, avec des modèles de secours.

    Tournée : PNJ régulateur au dépôt (action G) → 4 arrêts (supérettes : caisse réelle de lp_magasin ; distributeurs
    Blue's ATM : mallette à livrer ; points de collecte posés par le staff) → mallettes portées à la main jusqu'au
    Brinks de service → retour au dépôt, déchargement en salle forte, paie en banque (+25 % chacun à deux).
    Braquages (Citoyen / Citoyen VIP, charge C4 du vendeur d'armes) : fourgon à l'arrêt (2 policiers min.),
    salle forte du dépôt (3 policiers min., 1 h entre deux). Mallettes volées : à ouvrir loin, balise pour la police.

    Dépendances : DarkRP, lp_core, lp_hud ; facultatives : lp_garage (Brinks de service), lp_magasin, Blue's ATM,
    lp_police, lp_telephone, lp_economie (paie en banque), lp_reddition / menottes (la mallette tombe).
---------------------------------------------------------------------------]]
LPConv = LPConv or {}
LPConv.Version = "1.0.9"   -- 21/12 : mallette volée visée : consigne « Maintiens E » + montant au centre de l'écran, barre d'ouverture, refus expliqués ; 1.0.8 (21/12) : consignes claires (mallette volée : poser puis maintenir E ; salle forte ouverte : montant restant + G) ; 1.0.7 (21/12) : réserve de 25 000 à 35 000 € toujours à bord pendant une tournée (3 mallettes, non majorée) ; mallette volée récupérée par un convoyeur = valeur réelle ; 1.0.6 (10/12) : mallettes volées forcées en maintenant E 10 s, partout ; salle forte toujours braquable, butin 80 000 €

local base = "lp_convoyeur/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_convoyeur.lua")
AddCSLuaFile(base .. "cl_convoyeur.lua")
include(base .. "sh_config.lua")
include(base .. "sh_convoyeur.lua")

if SERVER then
    -- « lp_convoyeur » se charge avant « lp_core » (ordre alphabétique) : serveur chargé quand lp_core est là
    -- (lp_core se connecte à PostGamemodeLoaded, connexion asynchrone : nos migrations sont déclarées avant).
    local function chargerServeur()
        if LPConv.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[lp_convoyeur] lp_core est introuvable : le convoyeur de fonds est désactivé.\n")
            return
        end
        LPConv.ServeurCharge = true
        include(base .. "sv_base.lua")
        include(base .. "sv_points.lua")
        include(base .. "sv_mallettes.lua")
        include(base .. "sv_tournee.lua")
        include(base .. "sv_braquage.lua")
    end
    if LPCore and LPCore.DB then chargerServeur()
    else
        hook.Add("PostGamemodeLoaded", "LPConv.Serveur", chargerServeur)
        hook.Add("Initialize", "LPConv.Serveur", chargerServeur)
    end
else
    -- « lp_convoyeur » se charge avant « lp_hud » : interface chargée à l'Initialize
    local function chargerClient()
        if LPConv.ClientCharge then return end
        LPConv.ClientCharge = true
        include(base .. "cl_convoyeur.lua")
    end
    if LPHud then chargerClient() else hook.Add("Initialize", "LPConv.Client", chargerClient) end
end

