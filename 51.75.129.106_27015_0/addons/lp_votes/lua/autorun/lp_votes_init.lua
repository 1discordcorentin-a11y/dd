-- oink.industries
-- lua source: addons/lp_votes/lua/autorun/lp_votes_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_votes — récompenses des votes Top-Serveurs
    - À l'arrivée sur le serveur (une fois le joueur en jeu, aucun menu ouvert) : fenêtre « Votez pour
      Liberty Paris » → bouton de vote, solde de points, catalogue (argent, armes).
    - 1 vote = 10 points (réglable). Le serveur vérifie lui-même auprès de Top-Serveurs (à l'arrivée, toutes les
      5 min, et juste après le clic sur « Voter »). Annonce dans le chat.
    - Points par compte Steam, en base MySQL (lp_core). Achats validés et débités côté serveur avant remise.
    - Le jeton Top-Serveurs vit dans lua/lp_votes/sv_jeton.lua (serveur seulement, jamais envoyé aux joueurs,
      jamais dans les livraisons : voir INSTALLER_JETON.txt).
    Commandes : !voter, /voter (fenêtre ; !vote marche aussi mais ULX l utilise pour ses sondages) ; console superadmin : lp_votes_test <joueur>, lp_votes_points <joueur> <±n>,
    lp_votes_diag.
    Dépendances : DarkRP, lp_core (base MySQL, journal). Facultative : aucune.
---------------------------------------------------------------------------]]
LPVotes = LPVotes or {}
LPVotes.Version = "1.5.3"

local base = "lp_votes/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "cl_votes.lua")

include(base .. "sh_config.lua")

if SERVER then
    -- jeton : fichier serveur facultatif (absent = vérification désactivée, la boutique marche quand même)
    if file.Exists(base .. "sv_jeton.lua", "LUA") then include(base .. "sv_jeton.lua") end
    include(base .. "sv_votes.lua")
else
    include(base .. "cl_votes.lua")
end

