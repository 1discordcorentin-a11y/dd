-- oink.industries
-- lua source: addons/ark_personnage/lua/ark_personnage/cl_perso_garde.lua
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

-- LE MENU DES ARBRES N'EXISTE QUE SUR UN SERVEUR QUI PORTE SA LICENCE.
--
-- Le noyau DRM (hors depot, charge en premier sur nos serveurs) diffuse a chaque
-- client l'etat de la licence et pose une fonction globale qui repond « oui »
-- seulement si cet etat est valide et recent (moins de dix minutes). Le menu
-- F4 la consulte a l'ouverture et pendant qu'il est ouvert (cl_perso_menu) :
-- fonction absente, licence invalide ou diffusion perdue, l'ecran ne s'ouvre
-- pas, ou se ferme.
--
-- CE QUE CA PROTEGE, ET CE QUE CA NE PROTEGE PAS.
--   * Une copie des fichiers clients rejouee sur un serveur qui n'a pas notre
--     noyau ne recoit jamais cet etat : le menu reste ferme. C'est le cas vise.
--   * Quelqu'un qui tient les fichiers peut retirer ces appels, ou redefinir la
--     fonction. Aucune verification cote client n'y resiste ; ce qui tient face
--     a lui, c'est le serveur, qui n'envoie les arbres et n'accepte les
--     ameliorations que sous licence valide (noyau cote serveur). Ici on rend la
--     reutilisation penible, pas impossible.
--
-- Chaque refus est signale au serveur (sv_perso_garde.lua), qui les groupe par
-- minute pour le panel DRM : on y voit les refus des clients honnetes — noyau
-- absent du deploiement, horloge, « pending » — pas ceux qui ont retire la garde.
--
-- La regle vit dans ce fichier pour etre testee seule (scripts/banc_garde_drm_f4).

if not CLIENT then return end

ARK_PERSO = ARK_PERSO or {}

local NOM_GARDE = "_ARKDRM_GUARD_OK"
local NOM_CTX   = "_ARKDRM_CTX"

--- Le menu peut-il s'afficher ? Rend (vrai) ou (faux, motif court pour la console).
function ARK_PERSO.GardeDRM()
    local garde = rawget(_G, NOM_GARDE)
    if not isfunction(garde) then return false, "garde absente" end

    local ok, reponse = pcall(garde)
    if not ok then return false, "garde en erreur" end
    if reponse == true then return true end

    local ctx = rawget(_G, NOM_CTX)
    local etat = istable(ctx) and ctx.state
    return false, isstring(etat) and etat or "refus"
end

-- ── Le signal au serveur ─────────────────────────────────────────────────────

local SIGNAL       = "ARK_Perso_GardeRefus"
local SIGNAL_REPIT = 300            -- un signal par motif toutes les cinq minutes
local prochainSignal = {}

--- Dit au serveur qu'un refus a eu lieu. Rend vrai si un message est parti.
function ARK_PERSO.GardeDRM_Signaler(motif)
    motif = tostring(motif or "?")
    if (prochainSignal[motif] or 0) > RealTime() then return false end

    -- Un serveur qui n'a pas le receveur n'a pas mis ce nom en table : envoyer
    -- quand meme leverait chez nous une erreur « unpooled message name », que
    -- l'anti-forge du serveur prend pour une manipulation.
    if util.NetworkStringToID(SIGNAL) == 0 then return false end

    prochainSignal[motif] = RealTime() + SIGNAL_REPIT
    net.Start(SIGNAL)
        net.WriteString(string.sub(motif, 1, 32))
    net.SendToServer()
    return true
end

-- ON BLOQUE QUAND LE NOYAU DIT NON ; ON OBSERVE QUAND IL NE DIT RIEN.
--
-- « invalid », « locked », « no_license » viennent du noyau : la licence n'est
-- pas valide (coupee depuis le panel, revoquee, expiree), le menu se ferme.
-- C'est ce qu'on doit voir quand on coupe la DRM pour l'essayer.
--
-- Les autres motifs disent qu'on ne SAIT pas : garde absente (noyau pas envoye
-- au client), erreur, « pending » juste apres l'apparition, « stale » (horloge en
-- avance). Un deploiement incomplet ou une horloge ne doivent pas priver les
-- joueurs de F4 : tant que GARDE_DRM_OBSERVATION est vrai, on signale seulement.
-- Passer la constante a false = bloquer sur tout motif. Une constante, pas une
-- convar : un reglage que le serveur dicterait, un serveur pirate le dicterait aussi.
ARK_PERSO.GARDE_DRM_OBSERVATION = true

local REFUS_DU_NOYAU = { invalid = true, locked = true, no_license = true }

local function Bloquant(motif)
    if REFUS_DU_NOYAU[motif] then return true end
    return ARK_PERSO.GARDE_DRM_OBSERVATION ~= true
end

-- Une ligne de console par motif, pas une par appui sur la touche.
local dits = {}

function ARK_PERSO.GardeDRM_Refus(motif)
    motif = tostring(motif or "?")
    ARK_PERSO.GardeDRM_Signaler(motif)
    if dits[motif] then return end
    dits[motif] = true
    print("[ARK_PERSO] Menu des arbres : licence du serveur non confirmee (" .. motif .. ")"
        .. (Bloquant(motif) and "." or " - en observation, le menu reste ouvert."))
end

--- Faut-il fermer le menu ? Rend (bloque, motif). Le refus est toujours signale.
function ARK_PERSO.GardeDRM_Bloque()
    local autorise, motif = ARK_PERSO.GardeDRM()
    if autorise then return false end
    ARK_PERSO.GardeDRM_Refus(motif)
    return Bloquant(motif), motif
end

-- POUR TESTER SOI-MEME, SANS L'IMPOSER AUX AUTRES.
--
--   ark_perso_garde_mode             -> affiche le mode et l'etat de la garde
--   ark_perso_garde_mode bloque      -> CE client ferme le menu sur refus
--   ark_perso_garde_mode observation -> CE client revient au mode livre
--
-- N'agit que sur le client qui la tape ; les autres joueurs gardent le mode
-- livre. Un joueur qui s'en servirait pour « observation » sur un serveur sans
-- licence n'y gagne rien de plus qu'en editant le fichier, qu'il a deja.
concommand.Add("ark_perso_garde_mode", function(_, _, args)
    local mode = string.lower(tostring(args and args[1] or ""))
    if mode == "bloque" or mode == "bloquer" then
        ARK_PERSO.GARDE_DRM_OBSERVATION = false
    elseif mode == "observation" then
        ARK_PERSO.GARDE_DRM_OBSERVATION = true
    elseif mode ~= "" then
        print("[ARK_PERSO] ark_perso_garde_mode [observation | bloque]")
        return
    end
    local autorise, motif = ARK_PERSO.GardeDRM()
    print(string.format("[ARK_PERSO] Garde F4 : mode %s ; etat : %s",
        ARK_PERSO.GARDE_DRM_OBSERVATION and "observation (le menu reste ouvert)" or "blocage",
        autorise and "licence confirmee" or ("refus (" .. tostring(motif) .. ")")))
end)

