-- oink.industries
-- lua source: addons/lbdh_activite/lua/lbdh_activite/sh_config.lua
--[[ LBDH Activité du front — réglages et outils partagés. PARTAGÉ.

     Remplace l'ancien `actif_passif_disabled` (cycle lancé à la main par le
     staff avec !activite). Désormais le serveur tourne seul :

        TRÊVE ──(assez de joueurs dans chaque camp)──► VOTE COMMUN
          ▲                                               │ adopté
          │                                               ▼
          └──── HOSTILITÉ ◄──────────────────────── PRÉPARATION

     Le staff garde la main : !activite actif / passif / stop / auto / vote et
     les statuts manuels (cérémonie, formation, attaque de base…).

     Les valeurs par défaut ci-dessous sont réglables en jeu, sans code :
     menu LimuleLib → Réglages LBDH → « Activité du front ». ]]

LBDH_Activite = LBDH_Activite or {}
local A = LBDH_Activite

A.Defaults = {
    Auto               = true, -- pilote automatique
    MinParCamp         = 6,    -- joueurs minimum DANS CHAQUE CAMP pour ouvrir un vote
    EcartVote          = 4,    -- pas de vote quand un camp a au moins ce nombre de joueurs de plus (0 = jamais)
    DureeVote          = 60,   -- secondes
    Participation      = 40,   -- % des soldats présents qui doivent avoir voté
    MajoriteParCamp    = false,-- exiger aussi la majorité dans chaque camp
    DelaiApresEchec    = 15,   -- minutes avant le vote automatique suivant
    DelaiVoteJoueur    = 5,    -- minutes entre deux votes demandés par les joueurs
    DureePrepa         = 15,   -- minutes entre le vote adopté et l'ouverture du feu
    DureeHostilite     = 60,   -- minutes
    DureeTreve         = 15,   -- minutes de trêve garantie après une hostilité (et après un secteur pris)
    TreveApresSecteur  = true, -- un secteur pris pendant l'hostilité : trêve, puis reprise automatique
    AttaqueBase        = true, -- un camp tient tous les secteurs : préparation, puis attaque de base
    DureePrepaBase     = 15,   -- minutes de préparation avant l'attaque de base
    DureeAttaqueBase   = 15,   -- minutes d'attaque de base
    TreveDemarrage     = 10,   -- minutes de trêve après un redémarrage / changement de map
    MinMaintien        = 3,    -- sous ce nombre dans un camp, l'hostilité lancée par le vote s'arrête…
    DelaiSousEffectif  = 3,    -- …après ce nombre de minutes d'affilée
    RetourAutoSansStaff = 15,  -- minutes sans staff connecté avant que le pilote reprenne la main
    FigerDrapeaux      = true, -- pas de capture des points hors hostilité
    VerrouEquilibre    = true, -- refuser le camp qui a déjà trop de joueurs d'avance…
    EcartMax           = 4,    -- …à partir de cet écart
    VerrouToujours     = false,-- aussi pendant la trêve (sinon : préparation + hostilité)
    DiscordActif       = true, -- annonces Discord : vote adopté, ouverture du feu
    DiscordBilan       = true, -- rapport de soirée sur Discord
    SoireeCalme        = 30,   -- minutes sans assez de monde pour un vote → fin de soirée
    SoireeMax          = 180,  -- minutes sans hostilité → fin de soirée
    AdresseServeur     = "194.69.160.12:27063",
    AerienMin          = 12,   -- soldats par camp, en hostilité, pour le témoin « combats aériens » du staff (0 = éteint)
}

A.Camps = { "US", "ALL" }
A.CampLabels = { US = "Alliés", ALL = "Axe" }

-- Nom des phases dans les messages du chat (!activite etat, refus de vote). Le cadre de
-- l'écran a ses propres mots, en casse normale (cl_front.lua).
A.Libelles = {
    treve     = "TRÊVE",
    prepa     = "PRÉPARATION",
    hostilite = "HOSTILITÉ",
}

-- Statuts posés à la main par le staff (!activite <clé>). Ils suspendent le
-- pilote automatique jusqu'à !activite auto (ou jusqu'au départ du staff).
A.StatutsManuels = {
    ceremonie = "CÉRÉMONIE",
    formation = "FORMATION",
    prepa     = "PHASE DE PRÉPARATION",
    base      = "ATTAQUE DE BASE",
}

-- Rangs staff : même liste que LBDH_STAFF_GROUPS (darkrpmodification/jobs.lua).
-- Les animateurs sont exclus volontairement.
A.RangsStaff = {
    ["helpeur"]           = true,
    ["moderateur"]        = true,
    ["administrateur"]    = true,
    ["super_admin"]       = true,
    ["admin"]             = true,
    ["superadmin"]        = true,
    ["developpeur"]       = true,
}

function A.EstStaff(ply)
    if not IsValid(ply) then return false end
    local group = string.lower(ply:GetUserGroup() or "")
    if string.find(group, "anim", 1, true) then return false end
    return A.RangsStaff[group] == true
end

function A.Cfg()
    return A.Config or A.Defaults
end

function A.CampLabel(side)
    return A.CampLabels[side] or side or "?"
end

-- Camp d'un joueur : champ `side` de son métier DarkRP ("US" / "ALL"), nil pour
-- les métiers sans camp (spawn, staff, civil, clergé, brevets).
function A.Camp(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    local side = job and job.side
    if side == "US" or side == "ALL" then return side end
    return nil
end

-- Métiers de recrue (commande DarkRP) : hors des effectifs de l'actif (seuil du
-- vote, arrêt faute de combattants, reprise, chiffres affichés) depuis le 05/10.
-- Ils restent dans leur camp : vote, verrou d'équilibre et bilan inchangés.
A.MetiersRecrues = {
    usrecruit = true,   -- ✪ Recruit
    anwarter  = true,   -- ✠ Anwärter (Recrue)
}

function A.EstRecrue(ply)
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job ~= nil and A.MetiersRecrues[job.command] == true
end

-- Soldats par camp, recrues exclues. Tourne aussi côté client (liste des joueurs
-- et métiers connus de tous) : le HUD affiche les mêmes chiffres que le serveur.
function A.Effectifs()
    local n = { US = 0, ALL = 0 }
    for _, ply in player.Iterator() do
        local side = A.Camp(ply)
        if side and not A.EstRecrue(ply) then n[side] = n[side] + 1 end
    end
    return n
end

-- « 4:05 », « 59:59 ».
function A.Chrono(sec)
    sec = math.max(0, math.ceil(sec or 0))
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

-- « 45 s », « 5 min », « 2 min 15 s ».
function A.Duree(sec)
    sec = math.max(0, math.ceil(sec or 0))
    if sec < 60 then return sec .. " s" end
    local m, s = math.floor(sec / 60), sec % 60
    if s == 0 then return m .. " min" end
    return string.format("%d min %02d s", m, s)
end

--[[---------------------------------------------------------------------------
    Réglages en jeu (LimuleLib.ServerConfig)

    Seul appel restant à l'ancienne lib (v2), gardé par un test de présence : c'est
    lui qui fait la page « Réglages LBDH > Activité du front », avec les autres
    addons LBDH du même groupe (lbdh_config, lbdh_capture, lbdh_accueil…). Aucun
    menu de l'addon n'en dépend. Le passer à LimuleLib v3 (A.Config) demande un
    chargeur Limule.Addon et la reprise des valeurs déjà enregistrées : à décider
    pour tout le groupe « Réglages LBDH » en même temps, pas addon par addon.
-----------------------------------------------------------------------------]]

local D = A.Defaults

local function register()
    if not (LimuleLib and LimuleLib.ServerConfig and LimuleLib.ServerConfig.Register) then return false end

    LimuleLib.ServerConfig.Register({
        id = "activite",
        name = "Activité du front",
        group = "reglages_lbdh",
        groupName = "Réglages LBDH",
        order = 1,
        fields = {
            { key = "Auto", name = "Pilote automatique", type = "bool", header = "Actif automatique",
              default = D.Auto,
              help = "Le serveur enchaîne seul trêve → vote → préparation → hostilité → trêve. "
                  .. "Décoché : plus aucun vote automatique, le staff lance l'actif avec !activite. "
                  .. "Se réactive tout seul quand aucun staff n'est connecté (voir en bas)." },
            { key = "MinParCamp", name = "Joueurs minimum par camp", type = "int",
              default = D.MinParCamp, min = 1, max = 40,
              help = "Le vote d'actif ne s'ouvre que si CHAQUE camp (Alliés et Axe) compte au moins "
                  .. "ce nombre de joueurs dans un métier de combat. Staff, civils, clergé, spawn et recrues ne comptent pas." },
            { key = "EcartVote", name = "Écart qui bloque le vote", type = "int",
              default = D.EcartVote, min = 0, max = 20,
              help = "Pas de vote d'actif (automatique ou !voteactif) quand un camp a au moins ce nombre de joueurs "
                  .. "de plus que l'autre, recrues non comptées. Un vote en cours est rejeté si l'écart l'atteint. 0 = jamais bloqué." },

            { key = "DureeVote", name = "Durée du vote (secondes)", type = "int", header = "Vote",
              default = D.DureeVote, min = 15, max = 300,
              help = "Le vote se ferme plus tôt si tout le monde a voté." },
            { key = "Participation", name = "Participation minimale (%)", type = "int",
              default = D.Participation, min = 0, max = 100,
              help = "Part des soldats présents qui doivent avoir voté pour que le résultat compte. "
                  .. "Ensuite, il faut plus de OUI que de NON (égalité = rejeté)." },
            { key = "MajoriteParCamp", name = "Majorité dans chaque camp", type = "bool",
              default = D.MajoriteParCamp,
              help = "Coché : il faut AUSSI plus de OUI que de NON chez les Alliés ET chez l'Axe. "
                  .. "Décoché (défaut) : vote commun, toutes les voix sont additionnées." },
            { key = "DelaiApresEchec", name = "Nouveau vote après un rejet (minutes)", type = "int",
              default = D.DelaiApresEchec, min = 1, max = 120,
              help = "Délai avant que le serveur repropose l'actif de lui-même." },
            { key = "DelaiVoteJoueur", name = "Délai entre deux !voteactif (minutes)", type = "int",
              default = D.DelaiVoteJoueur, min = 1, max = 60,
              help = "Les joueurs peuvent redemander un vote avec !voteactif, au plus une fois par ce délai." },

            { key = "DureePrepa", name = "Préparation (minutes)", type = "int", header = "Durées",
              default = D.DureePrepa, min = 0, max = 30,
              help = "Temps entre le vote adopté et l'ouverture des hostilités (s'équiper, se regrouper)." },
            { key = "DureeHostilite", name = "Hostilité (minutes)", type = "int",
              default = D.DureeHostilite, min = 5, max = 240 },
            { key = "DureeTreve", name = "Trêve minimale (minutes)", type = "int",
              default = D.DureeTreve, min = 0, max = 240,
              help = "Trêve garantie après une hostilité, avant le vote suivant ; aussi la pause qui suit un secteur pris." },
            { key = "TreveApresSecteur", name = "Trêve après un secteur pris", type = "bool",
              default = D.TreveApresSecteur,
              help = "Quand un camp prend un secteur entier pendant l'hostilité : trêve (durée ci-dessus), puis "
                  .. "les hostilités reprennent toutes seules pour une durée complète, sans vote ni préparation. "
                  .. "Pas de reprise si un camp n'a plus assez de combattants (règle d'arrêt ci-dessous) : on revient au vote." },
            { key = "AttaqueBase", name = "Attaque de base quand un camp tient tout", type = "bool",
              default = D.AttaqueBase,
              help = "Quand un camp prend tous les secteurs pendant l'hostilité : préparation (durée ci-dessous), puis "
                  .. "« ATTAQUE DE BASE » avec son compteur, puis trêve et retour au cycle normal (vote)." },
            { key = "DureePrepaBase", name = "Préparation avant l'attaque de base (minutes)", type = "int",
              default = D.DureePrepaBase, min = 0, max = 60 },
            { key = "DureeAttaqueBase", name = "Durée de l'attaque de base (minutes)", type = "int",
              default = D.DureeAttaqueBase, min = 1, max = 240 },
            { key = "TreveDemarrage", name = "Trêve au démarrage (minutes)", type = "int",
              default = D.TreveDemarrage, min = 0, max = 120,
              help = "Après un redémarrage ou un changement de map, le temps que tout le monde se reconnecte." },

            { key = "MinMaintien", name = "Arrêt si un camp tombe sous", type = "int", header = "Fin automatique",
              default = D.MinMaintien, min = 0, max = 40,
              help = "Pendant une hostilité lancée par le vote, si un camp a moins de joueurs que ce nombre pendant le délai "
                  .. "ci-dessous, l'hostilité s'arrête (0 = jamais). Une hostilité lancée par le staff (!activite) ne s'arrête pas seule." },
            { key = "DelaiSousEffectif", name = "Délai avant arrêt (minutes)", type = "int",
              default = D.DelaiSousEffectif, min = 1, max = 30 },
            { key = "RetourAutoSansStaff", name = "Reprise auto sans staff (minutes)", type = "int",
              default = D.RetourAutoSansStaff, min = 1, max = 240,
              help = "Un statut manuel (cérémonie, formation…) ou un pilote coupé reste tel quel tant qu'un "
                  .. "staff est connecté. Sans aucun staff pendant ce délai, le pilote automatique reprend." },

            { key = "FigerDrapeaux", name = "Drapeaux figés hors hostilité", type = "bool", header = "Drapeaux et camps",
              default = D.FigerDrapeaux,
              help = "Les points de capture ne se prennent que pendant l'hostilité (et pendant un statut "
                  .. "« attaque de base »). Au passage en trêve, une capture en cours retombe à son propriétaire "
                  .. "et la barre du drapeau affiche « Trêve : drapeau figé »." },
            { key = "VerrouEquilibre", name = "Verrou d'équilibre des camps", type = "bool",
              default = D.VerrouEquilibre,
              help = "Le F4 refuse de rejoindre un camp qui a déjà trop de joueurs d'avance sur l'autre. "
                  .. "Changer de poste dans son propre camp reste libre ; les changements forcés par un admin "
                  .. "ou une escouade passent toujours." },
            { key = "EcartMax", name = "Écart maximal entre les camps", type = "int",
              default = D.EcartMax, min = 1, max = 20,
              help = "Avec 3 : à 9 contre 6, plus personne ne rejoint le camp de 9 tant que l'écart ne se réduit pas." },
            { key = "VerrouToujours", name = "Verrou aussi pendant la trêve", type = "bool",
              default = D.VerrouToujours,
              help = "Décoché (défaut) : verrou seulement pendant la préparation et l'hostilité." },

            { key = "DiscordActif", name = "Annoncer l'actif sur Discord", type = "bool", header = "Discord",
              default = D.DiscordActif,
              help = "Message quand le vote passe, puis quand le feu s'ouvre (fin de la préparation, ou actif lancé "
                  .. "par le staff). Il faut l'URL d'un webhook dans "
                  .. "garrysmod/data/lbdh_activite/discord_webhook.txt (SFTP) ; un rôle à mentionner, "
                  .. "facultatif, dans discord_mention.txt (<@&id>). Test : lbdh_activite_discord_test." },
            { key = "DiscordBilan", name = "Rapport de soirée sur Discord", type = "bool",
              default = D.DiscordBilan,
              help = "Un seul message par soirée, quand elle est finie : actifs, temps de combat, soldats au front, "
                  .. "éliminations, points de capture pris et tenus, camp en tête, meilleurs tireurs et preneurs de points, "
                  .. "déroulé. Après chaque hostilité, le bilan de l'actif passe seulement dans le chat du jeu. "
                  .. "Le staff peut publier le rapport à tout moment avec !activite soiree." },
            { key = "SoireeCalme", name = "Fin de soirée : calme (minutes)", type = "int",
              default = D.SoireeCalme, min = 5, max = 240,
              help = "La soirée est finie quand, après la dernière hostilité, il n'y a plus assez de joueurs "
                  .. "pour un vote pendant ce temps." },
            { key = "SoireeMax", name = "Fin de soirée : sans actif (minutes)", type = "int",
              default = D.SoireeMax, min = 30, max = 720,
              help = "…ou quand aucune hostilité n'a commencé depuis ce temps, même avec du monde." },
            { key = "AdresseServeur", name = "Adresse affichée pour rejoindre", type = "string",
              default = D.AdresseServeur, max = 64,
              help = "Ajoutée aux annonces (« connect 1.2.3.4:27015 »). Vide = pas d'adresse." },

            { key = "AerienMin", name = "Combats aériens : soldats par camp", type = "int", header = "Combats aériens (staff)",
              default = D.AerienMin, min = 0, max = 64,
              help = "Les staffs en !admin voient à droite un témoin « COMBATS AÉRIENS » : vert (AUTORISÉS) quand le "
                  .. "serveur est en hostilité ou en attaque de base ET que chaque camp a au moins ce nombre de soldats "
                  .. "(comptés comme pour l'actif : recrues, civils et staff exclus), rouge sinon. Une pop-up les "
                  .. "prévient quand ça s'ouvre et quand ça se referme. N'empêche aucun décollage. 0 = témoin éteint." },
        },
        onApply = function(cfg)
            A.Config = cfg
            if SERVER and A.Diffuser then A.Diffuser() end
        end,
    })
    return true
end

if not register() then
    -- l'autorun trie avant limulelib_loader.lua : on réessaie une fois tous les
    -- autoruns passés, puis à Initialize en dernier recours. Jamais `register`
    -- branché tel quel sur un hook : il renvoie true et couperait hook.Call.
    timer.Simple(0, function()
        if A.Config == nil then register() end
    end)
    hook.Add("Initialize", "LBDH_Activite_Config", function()
        if A.Config == nil then register() end
    end)
end

