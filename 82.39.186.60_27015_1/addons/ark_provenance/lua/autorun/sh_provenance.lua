-- oink.industries
-- lua source: addons/ark_provenance/lua/autorun/sh_provenance.lua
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

-- D'OÙ VIENNENT LES NOUVEAUX JOUEURS ? (15 octobre 2026)
--
-- Demande de Slayn : beaucoup de nouveaux joueurs arrivent, on veut savoir
-- pourquoi. Un petit questionnaire d'un clic s'ouvre à l'arrivée en jeu
-- (après la gazette et l'avertissement), pour les COMPTES vus pour la première
-- fois il y a moins de `JOURS` jours (ark_players.ark_first_join), une seule
-- fois par compte. OBLIGATOIRE depuis le 19/12/2026 (Slayn : « fais en sorte
-- qu'ils sont obligés de marquer une réponse ») : ni « Plus tard » ni ÉCHAP ;
-- sans réponse enregistrée, la question revient à la connexion suivante.
--
--   sh : la liste des choix et le nettoyage du texte libre (les deux côtés) ;
--   sv : qui doit répondre, l'enregistrement (`ark_provenance`), `ark_provenance`
--        en console pour lire les résultats ;
--   cl : la fenêtre (charte ARK_UI).

ARK_PROVENANCE = ARK_PROVENANCE or {}
local P = ARK_PROVENANCE

P.JOURS     = 15     -- compte vu pour la première fois il y a moins de 15 jours
P.TEXTE_MAX = 60     -- caractères du texte libre de « Autre »
P.TEXTE_MIN = 3      -- « Autre » exige au moins 3 caractères (après nettoyage)

P.NET_DEMANDER = "ARK_Provenance_Demander"   -- serveur -> client : pose la question
P.NET_REPONSE  = "ARK_Provenance_Reponse"    -- client -> serveur : id du choix (+ texte)

-- L'ordre est celui de l'écran. `id` est ce qui part en base : ne jamais le
-- renommer (les réponses déjà enregistrées le portent). Couleurs = marques.
P.CHOIX = {
    { id = "discord",  nom = "Discord",                 couleur = Color(88, 101, 242) },
    { id = "tiktok",   nom = "TikTok",                  couleur = Color(238, 29, 82) },
    { id = "serveurs", nom = "Liste des serveurs GMod", couleur = Color(64, 196, 208) },
    { id = "twitch",   nom = "Twitch",                  couleur = Color(145, 70, 255) },
    { id = "autre",    nom = "Autre",                   couleur = Color(146, 160, 181), texte = true },
}
P.PAR_ID = {}
for _, c in ipairs(P.CHOIX) do P.PAR_ID[c.id] = c end

--- LE TEXTE LIBRE, NETTOYÉ. Une seule ligne, aucun caractère de contrôle,
--- espaces resserrés, UTF-8 valide (sinon rien), `TEXTE_MAX` caractères au plus.
--- Le serveur l'applique à ce qu'il reçoit, quoi que le client ait fait.
function P.Nettoyer(s)
    if not isstring(s) then return "" end
    s = string.sub(s, 1, 400)          -- borne brute, avant tout traitement
    s = string.gsub(s, "%c", " ")      -- sauts de ligne, tabulations, contrôles
    s = string.gsub(s, "%s+", " ")
    s = string.Trim(s)
    local n = utf8.len(s)
    if not n then return "" end        -- octets invalides : on ne garde rien
    if n > P.TEXTE_MAX then
        s = string.sub(s, 1, utf8.offset(s, P.TEXTE_MAX + 1) - 1)
        s = string.Trim(s)
    end
    return s
end

