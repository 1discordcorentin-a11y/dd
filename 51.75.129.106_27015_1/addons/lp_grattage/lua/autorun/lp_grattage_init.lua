-- oink.industries
-- lua source: addons/lp_grattage/lua/autorun/lp_grattage_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_grattage — tickets à gratter vendus à la Supérette (11/11/2026)
    - Deux tickets : « Le Pactole » (100 €, jusqu'à 10 000 €) et « Grand Palais » (1 000 €, jusqu'à 100 000 €).
    - Achat au vendeur général (lp_magasin, rubrique « Jeux ») → fenêtre du ticket : 9 cases à gratter à la souris,
      3 montants identiques = gain. Tableau des gains et des chances imprimé sur le ticket.
    - Le résultat est tiré par le SERVEUR à l'achat ; la fenêtre ne fait que le dévoiler. Paiement une seule fois,
      à la fin du grattage (ou révélation automatique après 2 min). Ticket non terminé (déconnexion, redémarrage) :
      payé au prochain chargement du personnage (table lp_grattage_tickets).
    - 10 tickets par heure et par compte Steam. Gros gain : annonce dans le chat avec le nom du personnage.
    Commandes (superadmin / console) : lp_grattage_test [ticket], lp_grattage_simuler <ticket> [n], lp_grattage_stats.
    Dépendances : DarkRP, lp_core (base, journal), lp_hud (fenêtre), lp_magasin 1.0.3+ (vente).
    Facultative : lp_economie (gros gains versés en banque).
    NB : ce dossier se charge AVANT lp_hud (ordre alphabétique) : LPHud n'est lu qu'à l'ouverture de la fenêtre.
---------------------------------------------------------------------------]]
LPGrattage = LPGrattage or {}
LPGrattage.Version = "1.1.2"

local base = "lp_grattage/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_grattage.lua")
AddCSLuaFile(base .. "cl_ticket.lua")
include(base .. "sh_config.lua")
include(base .. "sh_grattage.lua")

if SERVER then
    local function chargerServeur()
        if LPGrattage.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[lp_grattage] lp_core est introuvable : les tickets à gratter sont désactivés.\n")
            return
        end
        LPGrattage.ServeurCharge = true
        include(base .. "sv_grattage.lua")
    end
    if LPCore and LPCore.DB then chargerServeur()
    else hook.Add("Initialize", "LPGrattage.Serveur", function() chargerServeur() end) end
else
    include(base .. "cl_ticket.lua")
end

