-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/sh_yamanaka_possession.lua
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

-- Registre de possession du clan Yamanaka.
--
-- Ce fichier ne contient QUE l'etat et les questions qu'on lui pose. La technique
-- elle-meme vit dans yamanaka_transposition.lua. La separation est volontaire :
-- des systemes exterieurs (combat, melee, chakra, inventaire) doivent pouvoir
-- demander "ce joueur est-il possede ?" sans charger toute la technique, et
-- surtout sans en dupliquer la logique dans leur coin.
--
-- REGLE : ce fichier ne modifie JAMAIS un joueur. Il ne fait que retenir qui
-- pilote qui. Toute action (gel, vue, chakra) appartient a la technique.
-- ───────────────────────────────────────────────────────────────

ARK_POSSESSION = ARK_POSSESSION or {}

-- Registre BIDIRECTIONNEL. Deux tables plutot qu'une seule parcourue : les
-- questions "qui pilote ce corps ?" et "quel corps pilote ce joueur ?" sont
-- posees a chaque tick par les hooks d'entree, elles doivent etre en O(1).
ARK_POSSESSION.Bodies  = ARK_POSSESSION.Bodies  or {}   -- [lanceur] = corps
ARK_POSSESSION.Casters = ARK_POSSESSION.Casters or {}   -- [corps]   = lanceur

-- Jeton de session, incremente a chaque prise de controle. Un timer arme pour la
-- possession n°1 ne doit JAMAIS nettoyer la possession n°2 : il compare son jeton
-- avant d'agir. Sans ca, un joueur qui repossede vite se fait couper par le timer
-- de la session precedente.
ARK_POSSESSION.Session = ARK_POSSESSION.Session or {}

-- Le corps pilote par ce joueur, ou nil.
function ARK_POSSESSION.BodyOf(ply)
    if not IsValid(ply) then return nil end
    local body = ARK_POSSESSION.Bodies[ply]
    if IsValid(body) then return body end
    return nil
end

-- Le marionnettiste de ce corps, ou nil.
function ARK_POSSESSION.CasterOf(body)
    if not IsValid(body) then return nil end
    local caster = ARK_POSSESSION.Casters[body]
    if IsValid(caster) then return caster end
    return nil
end

-- Ce joueur est-il un corps pilote par quelqu'un d'autre ?
function ARK_POSSESSION.IsBody(ply)
    return ARK_POSSESSION.CasterOf(ply) ~= nil
end

-- Ce joueur est-il en train de piloter un corps ?
function ARK_POSSESSION.IsCaster(ply)
    return ARK_POSSESSION.BodyOf(ply) ~= nil
end

-- Le joueur qui doit REELLEMENT agir quand `ply` envoie une action de combat.
-- C'est le point d'entree unique du reroutage : les receveurs net s'en servent
-- pour rediriger une requete du lanceur vers le corps possede.
--
-- Retourne : acteur, refus
--   refus = true  -> la requete doit etre ignoree (c'est un corps possede qui
--                    essaie d'agir de lui-meme, il n'a plus la main)
function ARK_POSSESSION.Actor(ply)
    if not IsValid(ply) then return ply, false end

    -- Un corps possede n'agit plus pour lui-meme.
    if ARK_POSSESSION.IsBody(ply) then return ply, true end

    local body = ARK_POSSESSION.BodyOf(ply)
    if IsValid(body) then return body, false end

    return ply, false
end

-- Un joueur implique dans une possession, dans un sens ou dans l'autre. Sert aux
-- systemes qui doivent simplement se mettre en retrait (menus, inventaire,
-- boutique) sans avoir a savoir de quel cote il est.
function ARK_POSSESSION.IsInvolved(ply)
    return ARK_POSSESSION.IsCaster(ply) or ARK_POSSESSION.IsBody(ply)
end

-- CE QUE LE LANCEUR PEUT FAIRE DU SAC DE SA CIBLE.
--
-- La possession prete le corps, pas les biens. Ranger, equiper ou diviser une
-- pile se defait en rouvrant son sac ; detruire, jeter au sol ou consommer ne se
-- defait jamais. Huit secondes suffisaient a vider le sac d'autrui : un objet par
-- seconde au broyeur, ou deux par seconde jetes aux pieds d'un complice, pendant
-- que la cible, sous le plan d'ecran, ne pouvait pas encore resister.
-- Ces messages sont donc refuses sous possession, en silence, au lieu d'etre
-- reroutes vers le corps. Le reroutage lui-meme vit dans le receveur
-- d'inventaire, qui interroge cette liste : elle reste ici, avec les autres
-- regles de la possession.
local INVENTAIRE_IRREVERSIBLE = {
    ArkInventory_DestroyItem   = true,
    ArkInventory_DropItem      = true,
    ArkScroll_DropWithReason   = true,
    ArkInventory_ConsumeItem   = true,
}

-- Le lanceur peut-il envoyer ce message d'inventaire au nom du corps ?
function ARK_POSSESSION.InventaireAutorise(msgName)
    return not INVENTAIRE_IRREVERSIBLE[msgName]
end

if not SERVER then return end

-- Enregistre le lien et retourne le jeton de session correspondant.
-- N'applique AUCUN effet : c'est la technique qui gele, bascule la vue, etc.
function ARK_POSSESSION.Bind(caster, body)
    if not IsValid(caster) or not IsValid(body) then return nil end

    ARK_POSSESSION.Bodies[caster] = body
    ARK_POSSESSION.Casters[body]  = caster

    local token = (ARK_POSSESSION.Session[caster] or 0) + 1
    ARK_POSSESSION.Session[caster] = token
    return token
end

-- Retire le lien. Idempotent : appelable autant de fois que necessaire, ce qui
-- est indispensable puisque la rupture peut venir d'une dizaine d'evenements
-- concurrents (mort, deconnexion, distance, chakra, resistance...).
function ARK_POSSESSION.Forget(caster, body)
    if IsValid(caster) then
        body = body or ARK_POSSESSION.Bodies[caster]
        ARK_POSSESSION.Bodies[caster] = nil
    end
    if IsValid(body) then
        ARK_POSSESSION.Casters[body] = nil
    end

    -- Balayage de securite : une entite devenue invalide (deconnexion brutale)
    -- laisserait sinon une cle morte qui garderait l'autre joueur bloque.
    for k, v in pairs(ARK_POSSESSION.Bodies) do
        if not IsValid(k) or not IsValid(v) then ARK_POSSESSION.Bodies[k] = nil end
    end
    for k, v in pairs(ARK_POSSESSION.Casters) do
        if not IsValid(k) or not IsValid(v) then ARK_POSSESSION.Casters[k] = nil end
    end
end

-- Le jeton courant est-il encore celui de cette session ?
function ARK_POSSESSION.IsCurrentSession(caster, token)
    if not IsValid(caster) then return false end
    return ARK_POSSESSION.Session[caster] == token
end

-- Journal des actions faites SOUS possession.
--
-- La technique autorise l'usurpation : parler, agir et ranger le sac d'autrui
-- (jamais le vider, voir InventaireAutorise). C'est voulu en RP, mais un acte
-- fait par un corps emprunte ne doit
-- jamais etre imputable au seul proprietaire du corps. On trace donc le couple
-- (marionnettiste, corps) pour que la moderation puisse remonter au vrai auteur.
--
-- Volontairement limite : uniquement en jeu (ARK_STAFF.Logs), jamais de webhook.
-- Anti-flood : une meme categorie d'action n'est journalisee qu'une fois par
-- seconde et par lien, sinon un deplacement d'objet repete noierait le journal.
local lastLog = {}

function ARK_POSSESSION.LogAction(caster, body, what)
    if not IsValid(caster) or not IsValid(body) then return end
    if not (ARK_STAFF and ARK_STAFF.Logs and ARK_STAFF.Logs.Add) then return end

    local kind = string.match(what or "", "^[^:]+") or "action"
    local key  = caster:EntIndex() .. "|" .. kind
    local now  = CurTime()

    if (lastLog[key] or 0) + 1 > now then return end
    lastLog[key] = now

    ARK_STAFF.Logs.Add("jutsu", string.format(
        "[Yamanaka] %s agit via le corps de %s — %s",
        caster:Nick(), body:Nick(), what or "?"))
end

-- Changement de map / rechargement a chaud : on repart d'un registre vide.
-- Un lien survivant pointerait sur des entites d'une partie precedente.
hook.Add("PostCleanupMap", "ARK_Possession_Reset", function()
    ARK_POSSESSION.Bodies  = {}
    ARK_POSSESSION.Casters = {}
end)

