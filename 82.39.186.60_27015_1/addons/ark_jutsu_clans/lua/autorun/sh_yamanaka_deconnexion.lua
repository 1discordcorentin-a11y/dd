-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/sh_yamanaka_deconnexion.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Deconnexion des Esprits — ce que le serveur et les clients calculent A
-- L'IDENTIQUE.
--
-- Le dome s'ouvre en suivant une courbe, et c'est son FRONT qui coupe les
-- esprits : une cible est prise a l'instant ou l'onde la traverse a l'ecran.
-- Pour que le coup tombe la ou on le voit, le serveur et les clients lisent le
-- meme rayon, a la meme horloge (CurTime, depart envoye par le serveur), par la
-- meme fonction. C'est la seule raison d'etre de ce fichier.
--
-- OU VIT QUOI :
--   ici                               -> courbe d'ouverture, dilution, noms reseau
--   yamanaka_deconnexion.lua          -> l'onde, la coupure, la reprise (serveur)
--   client/cl_yamanaka_deconnexion    -> le dome, le fil coupe, l'esprit hors du corps
-- ───────────────────────────────────────────────────────────────

ARK_YAM_DECO = ARK_YAM_DECO or {}
local D = ARK_YAM_DECO

D.JID = "yamanaka_deconnexion"

-- Messages reseau. Declares par le serveur (util.AddNetworkString).
D.NET_DOME   = "ARK_Deco_Dome"     -- ouverture / effondrement d'un dome, bilan du lanceur
D.NET_ESPRIT = "ARK_Deco_Esprit"   -- un esprit coupe ou rendu, pour ceux qui regardent
D.NET_MOI    = "ARK_Deco_Moi"      -- la victime elle-meme : coupure, retour
D.NET_QTE    = "ARK_Deco_QTE"      -- sa sequence de reprise

-- Les trois temps d'un message de dome.
D.DOME_OUVRE  = 0
D.DOME_TOMBE  = 1
D.DOME_BILAN  = 2

-- Pourquoi un esprit revient. Le client choisit sa sortie dessus : un retour
-- avant l'heure se fait en fondu court, l'echeance laisse finir le plan.
D.FIN_ECHEANCE = 0
D.FIN_DOULEUR  = 1
D.FIN_VOLONTE  = 2
D.FIN_AUTRE    = 3

-- Courbe d'ouverture : vive au depart, freinee a l'arrivee. 0 -> 0, 1 -> 1.
-- Une ouverture lineaire se lit comme une sphere qu'on gonfle ; celle-ci se
-- lit comme une onde qui part du Yamanaka et s'essouffle.
function D.Ouverture(k)
    if k <= 0 then return 0 end
    if k >= 1 then return 1 end
    local u = 1 - k
    return 1 - u * u * u
end

-- Rayon du front a l'instant `t`.
function D.Rayon(rayon, t0, croissance, t)
    if not croissance or croissance <= 0 then return rayon end
    return rayon * D.Ouverture((t - t0) / croissance)
end

-- Duree de coupure de CHAQUE esprit, selon combien le dome en tient.
-- Plus il y a d'esprits sous le dome, plus l'attention du Yamanaka se partage :
-- couper un adversaire seul est long, couper toute une escouade est bref. C'est
-- ce qui empeche la technique de devenir une fin de combat en guerre.
function D.DureeParEsprit(base, parEsprit, mini, n)
    base = tonumber(base) or 3
    n = math.max(1, math.floor(tonumber(n) or 1))
    mini = math.min(tonumber(mini) or base, base)

    local d = base - (tonumber(parEsprit) or 0) * (n - 1)
    if d < mini then d = mini end
    return d
end

