-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/rp_actions/sh_rp_action.lua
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

--
-- ACTIONS DE JEU DE RÔLE
--
-- Un geste qui prend du temps et que les autres VOIENT. Manger, s'habiller,
-- former une escouade : trois choses qui se faisaient jusqu'ici en un clic
-- silencieux, sans que personne autour ne s'en aperçoive.
--
-- Une action RP tient en quatre effets, et le but de ce fichier est qu'un
-- appelant n'ait à en écrire aucun :
--   · une émote « /me » à la proximité, comme si le joueur l'avait tapée ;
--   · une animation jouée sur le corps ;
--   · une barre fine en bas de l'écran qui montre le temps qui passe ;
--   · l'interdiction d'entrer en mode combat tant que ça dure.
--
-- CE QU'ON NE BLOQUE PAS : le déplacement. On mange en marchant, on ne mange
-- pas cloué au sol — c'est une contrainte de jeu de rôle, pas une punition.
-- `ARK_BlockActions` (posé par la canalisation) empêche déjà de frapper et de
-- lancer une technique, et il ne touche pas à la vitesse.
--
-- Tout repose sur ARK_CHANNEL, qui savait déjà faire durer, animer, bloquer et
-- s'interrompre proprement. Ce fichier ne réécrit rien : il l'habille.

AddCSLuaFile()

ARK_RPACTION = ARK_RPACTION or {}

--- L'action RP en cours porte-t-elle sur ce joueur ?
--- Lisible des deux côtés : le serveur pour refuser, le client pour griser.
--- Chez un client, seulement pour lui-même : ces variables ne partent plus aux autres joueurs.
function ARK_RPACTION.EnCours(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    return ply:GetNWString("Ark_ChannelStyle", "") == "rp"
       and ply:GetNWBool("Ark_Channeling", false)
end

if not SERVER then return end

--- Lance une action de jeu de rôle.
---
--- @param ply    Player  l'acteur
--- @param opts   table
---   id       identifiant technique (clé de timer, obligatoire)
---   me       texte de l'émote, à la troisième personne sans le nom
---            (« mange un bol de ramen » → « Iyashi Kuro mange un bol de ramen »)
---   label    ce que lit l'acteur au-dessus de sa barre
---   duree    secondes
---   anim     séquence jouée sur le corps (nom brut accepté)
---   onDone   appelé à la fin SEULEMENT si l'action est allée au bout
---   onCancel appelé si elle a été interrompue
--- @return boolean  false si le joueur est déjà occupé
function ARK_RPACTION.Start(ply, opts)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if not ARK_CHANNEL or not ARK_CHANNEL.Start then return false end

    -- Une action à la fois. Sans ce refus, deux clics rapides sur « manger »
    -- consommeraient deux rations pour une seule animation.
    if ply.Ark_ChannelActive then return false end

    -- On ne mange pas au milieu d'un échange. Le mode combat est la frontière
    -- que le serveur connaît déjà entre le jeu de rôle et le duel.
    if ply:GetNWBool("InCombatMode", false) then
        if ARK_SendNotification then
            ARK_SendNotification(ply, "Impossible", "Quitte le mode combat d'abord.", "error", 4)
        end
        return false
    end

    if ARK_CC and ARK_CC.Has and ARK_CC.Has(ply, "stun") then return false end
    if ply:GetNWBool("Ark_KO", false) then return false end

    local duree = math.Clamp(tonumber(opts.duree) or 3, 0.5, 60)

    if opts.me and opts.me ~= "" and ARK_RP_Me then
        ARK_RP_Me(ply, opts.me)
    end

    return ARK_CHANNEL.Start(ply, {
        id       = opts.id or "action_rp",
        label    = opts.label or "",
        style    = "rp",
        duration = duree,
        anim     = opts.anim,
        -- ON MARCHE. C'est tout l'intérêt d'une action de jeu de rôle : elle
        -- occupe, elle n'immobilise pas.
        canMove  = true,
        -- Et surtout : pas de `Ark_BlockActions`. Ce drapeau fait
        -- `cmd:ClearMovement()` côté client — le poser aurait cloué le joueur
        -- quoi qu'en dise `canMove`. Ce qu'on veut interdire, c'est le mode
        -- combat, et c'est le hook plus bas qui s'en charge.
        blockActions = false,
        -- Une action RP se coupe si on se fait frapper : continuer à mastiquer
        -- sous les coups n'aurait aucun sens, et ça deviendrait un abri.
        interruptOnDamage = true,
        onFinish = function(p, interrompu)
            if interrompu then
                if opts.onCancel then opts.onCancel(p) end
                return
            end
            if opts.onDone then opts.onDone(p) end
        end,
    })
end

-- ── Le mode combat reste fermé pendant l'action ────────────────────────────
--
-- Par le hook prévu pour ça plutôt qu'en modifiant le bascule de mode combat :
-- le jour où une autre mécanique veut interdire l'entrée en combat, elle
-- s'accroche ici aussi, et personne n'a à relire sv_mode_combat.
hook.Add("ARK_CanEnterCombatMode", "ARK_RPAction_BloqueCombat", function(ply)
    if ARK_RPACTION.EnCours(ply) then
        if ARK_SendNotification then
            ARK_SendNotification(ply, "Occupé",
                "Termine ce que tu fais avant de te mettre en combat.", "warning", 3)
        end
        return false
    end
end)

-- ── S'ÉQUIPER ──────────────────────────────────────────────────────────────
--
-- Enfiler quelque chose se voit. Ça se voyait jusqu'ici uniquement dans la
-- fenêtre de celui qui s'habille.
--
-- On se branche sur `ArkInventory_OnEquipUpdated` plutôt que sur les dix
-- branches qui équipent : elles émettent toutes ce hook, et une branche ajoutée
-- demain sera couverte sans qu'on y pense.
--
-- Deux pièges que ce hook pose, et qu'il faut désamorcer ici :
--   1. il part AUSSI au chargement du personnage, donc à chaque réapparition —
--      sans garde, le joueur annoncerait qu'il s'habille en boucle au spawn ;
--   2. il part pour TOUT l'équipement. Sortir un kunai ou poser un compagnon
--      n'est pas s'habiller.
--
-- L'ÉMOTE NE NOMME JAMAIS L'OBJET, seulement la pièce : « enfile ses bottes »,
-- pas « enfile les Bottes de Célérité +3 ». Ce que les gens autour voient, ce
-- sont des bottes ; le reste, c'est de la fiche technique, et l'annoncer
-- reviendrait à lire les statistiques de quelqu'un par-dessus son épaule.

-- Les pièces qui se portent, et ce qu'on en dit. `nu` sert quand on la retire.
local PIECES = {
    collier    = { mis = "enfile son collier",     nu = "retire son collier" },
    bague      = { mis = "passe sa bague",         nu = "retire sa bague" },
    masque     = { mis = "met son masque",         nu = "retire son masque" },
    chapeau    = { mis = "met son chapeau",        nu = "retire son chapeau" },
    gants      = { mis = "enfile ses gants",       nu = "retire ses gants" },
    bottes     = { mis = "enfile ses bottes",      nu = "retire ses bottes" },
    sac_a_dos  = { mis = "ajuste son sac",         nu = "pose son sac" },
    -- Le haut, le bas et la tenue complète parlent d'une seule voix : changer
    -- de pantalon et de veste dans la foulée, ce n'est qu'un habillage.
    vetement   = { mis = "change de tenue",        nu = "change de tenue", groupe = "tenue" },
    haut       = { mis = "change de tenue",        nu = "change de tenue", groupe = "tenue" },
    bas        = { mis = "change de tenue",        nu = "change de tenue", groupe = "tenue" },
    accessoire  = { mis = "ajuste un accessoire",  nu = "retire un accessoire", groupe = "accessoire" },
    accessoire2 = { mis = "ajuste un accessoire",  nu = "retire un accessoire", groupe = "accessoire" },
}

-- Le personnage se met en place : on regarde sans commenter. Cinq secondes
-- couvrent largement la cascade de sept emissions du chargement, et aucun
-- joueur n'ouvre son sac pour se changer dans la seconde qui suit son arrivee.
local DELAI_CHARGEMENT = 5

-- Deux secondes de silence par groupe : rhabiller trois pièces d'affilée dans
-- le menu ne doit pas produire trois lignes en une seconde.
local REPOS = 2.5

hook.Add("ArkInventory_OnEquipUpdated", "ARK_RPAction_Equipement", function(ply, equipement)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not istable(equipement) then return end

    local avant = ply.Ark_RP_Equip
    local apres = {}
    for slot in pairs(PIECES) do
        apres[slot] = equipement[slot] or false
    end
    ply.Ark_RP_Equip = apres

    -- ── LE SILENCE DU CHARGEMENT ────────────────────────────────────────
    --
    -- Se taire au PREMIER relevé ne suffisait pas, et c'est ce qui remplissait
    -- le chat au spawn. Charger un personnage émet ce hook SEPT fois de suite :
    -- les premières passent un équipement encore vide, les suivantes le vrai.
    -- L'écart entre les deux n'est pas un geste du joueur, c'est la base de
    -- données qui arrive — mais vu d'ici, ça ressemble exactement à quelqu'un
    -- qui s'habille.
    --
    -- On mesure donc une FENÊTRE de silence, pas un premier appel : tant que le
    -- personnage se met en place, on note l'état sans jamais parler.
    if avant == nil then
        -- Le premier relevé arme la fenêtre LUI-MÊME. Sans ça, un chargement
        -- lent (base de données qui traîne, joueur qui arrive sur un serveur
        -- chargé) laisserait passer la cascade une fois le délai écoulé.
        ply.Ark_RP_EquipSilence = CurTime() + DELAI_CHARGEMENT
        return
    end
    if (ply.Ark_RP_EquipSilence or 0) > CurTime() then return end
    -- Un mort ne s'habille pas.
    if not ply:Alive() then return end

    ply.Ark_RP_EquipDit = ply.Ark_RP_EquipDit or {}
    local maintenant = CurTime()

    for slot, piece in pairs(PIECES) do
        local ancien, nouveau = avant[slot], apres[slot]
        if ancien ~= nouveau then
            local groupe = piece.groupe or slot
            if (ply.Ark_RP_EquipDit[groupe] or 0) + REPOS <= maintenant then
                ply.Ark_RP_EquipDit[groupe] = maintenant
                if ARK_RP_Me then
                    ARK_RP_Me(ply, nouveau and piece.mis or piece.nu)
                end
            end
        end
    end
end)

local function SilenceChargement(ply)
    if not IsValid(ply) then return end
    ply.Ark_RP_EquipSilence = CurTime() + DELAI_CHARGEMENT
end

hook.Add("PlayerSpawn", "ARK_RPAction_EquipSilence", SilenceChargement)
hook.Add("ARK_OnCharacterSelected", "ARK_RPAction_EquipSilence", SilenceChargement)

hook.Add("PlayerDisconnected", "ARK_RPAction_EquipPurge", function(ply)
    ply.Ark_RP_Equip = nil
    ply.Ark_RP_EquipDit = nil
    ply.Ark_RP_EquipSilence = nil
end)

