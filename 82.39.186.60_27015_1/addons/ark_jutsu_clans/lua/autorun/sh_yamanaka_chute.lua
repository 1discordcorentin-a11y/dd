-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/sh_yamanaka_chute.lua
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

-- Chute de l'Esprit — rotation du deplacement.
--
-- POURQUOI CE FICHIER EST PARTAGE, ET PAS SERVEUR :
--   Le deplacement d'un joueur est PREDIT. Le client simule sa propre commande
--   immediatement, le serveur la rejoue, et si les deux ne tombent pas sur le
--   meme resultat, le serveur corrige — le joueur se fait tirer en arriere a
--   chaque tick. Une rotation du vecteur de deplacement posee cote serveur
--   seulement produirait exactement ca : du caoutchouc permanent pendant les
--   trois secondes de l'effet.
--
--   Sur les 57 hooks SetupMove du depot, TROIS seulement tournent des deux
--   cotes — sh_ark_cc, sh_stun et sh_channel, tous charges en realm partage.
--   Celui-ci est le quatrieme, et pour la meme raison.
--
-- COMMENT LES DEUX REALMS TOMBENT D'ACCORD :
--   Aucune donnee n'est envoyee par tick. L'angle est RECALCULE de part et
--   d'autre a partir de trois variables repliquees une seule fois au lancement
--   (echeance, amplitude, frequence) et de `CurTime()`, qui vaut la meme chose
--   sur les deux realms pour une meme commande predite. Meme entree, meme
--   fonction, meme sortie : il n'y a rien a corriger.
-- ───────────────────────────────────────────────────────────────

ARK_YAM_CHUTE = ARK_YAM_CHUTE or {}

-- Ces trois cles sont le SEUL contrat entre le serveur, la prediction et la
-- mise en scene client. Elles sont volontairement des NWFloat natives et non
-- des ARK_NV : elles doivent etre lisibles sur un joueur DISTANT (la victime
-- vue par les autres) et survivre au passage de PVS sans handshake, ce que
-- fait deja la replication moteur pour les 16 ARK_CC_*.
ARK_YAM_CHUTE.NW_FIN  = "Ark_Chute_Fin"
ARK_YAM_CHUTE.NW_AMP  = "Ark_Chute_Amp"
ARK_YAM_CHUTE.NW_FREQ = "Ark_Chute_Freq"
-- Duree TOTALE de l'effet. Necessaire pour les enveloppes de montee et de
-- retombee : sans elle on ne sait pas ou l'on en est, seulement combien il
-- reste.
ARK_YAM_CHUTE.NW_TOTAL = "Ark_Chute_Total"

-- Angle de rotation a appliquer au deplacement, en degres. 0 = aucun effet.
--
-- Deux enveloppes multipliees :
--   - une MONTEE rapide sur les 0,35 premieres secondes : la desorientation
--     s'installe, elle ne claque pas d'un coup (un saut instantane de 55° se
--     lit comme un bug de reseau, pas comme un vertige) ;
--   - une RETOMBEE sur le dernier tiers : la cible sent qu'elle reprend pied,
--     ce qui lui dit quand relancer une action propre.
function ARK_YAM_CHUTE.Angle(ply)
    local fin = ply:GetNWFloat(ARK_YAM_CHUTE.NW_FIN, 0)
    if fin <= 0 then return 0 end

    local reste = fin - CurTime()
    if reste <= 0 then return 0 end

    local amp = ply:GetNWFloat(ARK_YAM_CHUTE.NW_AMP, 0)
    if amp == 0 then return 0 end

    local freq  = ply:GetNWFloat(ARK_YAM_CHUTE.NW_FREQ, 0.55)
    local total = ply:GetNWFloat(ARK_YAM_CHUTE.NW_TOTAL, 0)
    if total <= 0 then total = reste end

    local ecoule = total - reste

    local montee   = math.min(1, ecoule / 0.35)
    local retombee = math.min(1, reste / (total * 0.33))

    return amp * math.sin(ecoule * freq * math.pi * 2) * montee * retombee
end

-- ───────────────────────────────────────────────────────────────
-- Application
-- ───────────────────────────────────────────────────────────────
-- SORTIE IMMEDIATE quand personne n'est desoriente, et c'est la premiere ligne.
--
-- SetupMove tourne pour CHAQUE joueur a CHAQUE tick, sur les deux realms. Le
-- test le moins cher disponible est le booleen que le systeme de CC replique
-- deja pour nous : une lecture native, aucun calcul, aucune allocation. Le
-- reste du travail n'a lieu que sur une victime reelle.
hook.Add("SetupMove", "ARK_YamChute_Reperes", function(ply, mv, cmd)
    if not ply:GetNWBool("ARK_CC_vertige", false) then return end

    -- La cible IMMOBILE ne se trompe pas de direction : c'est le contre-jeu de
    -- la technique. Tenir sa position en encaissant, ou fuir de travers — le
    -- choix doit exister, sinon l'effet n'est qu'une punition passive.
    if mv:GetForwardSpeed() == 0 and mv:GetSideSpeed() == 0 then return end

    local decalage = ARK_YAM_CHUTE.Angle(ply)
    if decalage == 0 then return end

    -- `SetMoveAngles` est la primitive exacte : elle change le repere dans
    -- lequel avant/arriere/gauche/droite sont interpretes, sans toucher ni a la
    -- vitesse ni a la vue. La cible garde sa camera et son controle, seule sa
    -- notion de « devant » ment. C'est deja ce qu'utilisent la Transposition et
    -- les techniques Nara pour rediriger un corps.
    local ang = mv:GetMoveAngles()
    ang.y = ang.y + decalage
    mv:SetMoveAngles(ang)
end)

