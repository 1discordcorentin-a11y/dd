-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_chests.lua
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

-- Gestion des coffres depuis SAM.
--
-- Jusqu'ici, gérer un coffre demandait soit une concommand superadmin tapée à
-- l'aveugle, soit le panneau staff. Rien ne permettait de RÉPONDRE aux questions
-- qu'on se pose vraiment : combien y en a-t-il, lesquels ont disparu du monde en
-- gardant leur contenu, lequel porte les ryos du village, qui a essayé un code.
--
-- Toutes les listes sortent dans la console du staff (F1 / `), jamais dans le
-- chat : cent lignes de coffres dans le tchat, c'est illisible et c'est du
-- spam pour tout le monde.

if SAM_LOADED then return end

-- PAS de `if not SERVER then return end` ici.
--
-- Le menu SAM est construit CÔTÉ CLIENT : il liste les commandes déclarées
-- dans son propre realm. Un module qui sort tôt côté client n'enregistre rien,
-- et ses commandes n'apparaissent nulle part dans l'interface — même si elles
-- fonctionnent parfaitement en les tapant en console. C'est exactement ce qui
-- faisait manquer la catégorie Coffres.
--
-- Les corps des commandes ne s'exécutent que serveur (SAM route l'exécution),
-- donc les accès à la base et aux entités n'ont pas besoin de garde ici.

local sam, command = sam, sam.command

local function msg(ply, text)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, text)
    elseif IsValid(ply) then
        ply:ChatPrint(text)
    else
        print(text)
    end
end

-- Les listes vont en console : lisible, copiable, et ça ne pollue le tchat de
-- personne d'autre.
local function console(ply, text)
    if IsValid(ply) then
        ply:PrintMessage(HUD_PRINTCONSOLE, text)
    else
        print(text)
    end
end

-- ── Quel moteur de coffres tourne ? ────────────────────────────────────────
--
-- Deux moteurs coexistent dans le depot : l'historique (« legacy ») et ArkVault.
-- Le choix est fait AU CHARGEMENT par ark_inventory_init.lua, depuis le fichier
-- data/ark_vault_engine.txt (ARCHITECTURE-ArkVault §3.6). Ce module ne decide
-- rien : il CONSTATE.
--
-- Pourquoi il faut le savoir ici : en legacy, ark_chest_meta et ark_chest_spawns
-- existent et les requetes historiques sont justes. Apres l'etape M10 de la
-- migration, ces deux tables sont RENOMMEES et aucune vue ne les remplace :
-- toute requete qui les nomme leve une erreur 1146 « table inexistante ».
-- ark_chests survit en vue de compatibilite (§4) mais n'expose ni la pose, ni le
-- code, ni le grade minimum — un simple SELECT ne suffirait donc meme pas.
--
-- POURQUOI on teste des fonctions plutot qu'un numero de version : en legacy le
-- bloc ArkVault n'est pas charge du tout, donc la table globale n'existe pas.
-- Sa presence EST la decision du chargeur, transmise sans convention a tenir a
-- jour des deux cotes.
local MOTEUR_LEGACY  = "legacy"
local MOTEUR_VAULT   = "vault"
local MOTEUR_ATTENTE = "attente"   -- ArkVault charge, mais pas encore utilisable

local function moteur()
    if not istable(ArkVault) then return MOTEUR_LEGACY end

    -- On exige NOMMEMENT chaque point d'entree utilise plus bas. S'il en manque
    -- un, on refuse : on ne retombe PAS sur les requetes historiques, qui
    -- viseraient des tables renommees et echoueraient de facon incomprehensible.
    if not (isfunction(ArkVault.Ensure) and isfunction(ArkVault.Read)
        and isfunction(ArkVault.List) and isfunction(ArkVault.LegacyOf)
        and istable(ArkVault.State) and isfunction(ArkVault.State.Field)) then
        return MOTEUR_ATTENTE
    end

    -- Le schema confirme est la vraie condition : tant qu'il n'est pas pose,
    -- les tables peuvent ne pas exister ou ne pas avoir la forme attendue.
    if not ArkVault.SchemaReady then return MOTEUR_ATTENTE end

    return MOTEUR_VAULT
end

-- Point de passage obligé de chaque commande. Il porte aussi la garde de realm :
-- le fichier doit se charger côté client pour que le menu SAM affiche la
-- catégorie, mais rien de ce qui touche la base ne doit s'y exécuter.
local function dbReady(ply)
    if not SERVER then return false end
    -- ECHEC FERME : le moteur ArkVault est la mais pas pret. On ne devine pas,
    -- on ne se rabat pas sur l'ancien SQL, on dit d'attendre.
    if moteur() == MOTEUR_ATTENTE then
        msg(ply, "[Coffres] Systeme de coffres pas encore initialise — reessaie dans quelques secondes.")
        return false
    end
    if not ArkaiaDB then
        msg(ply, "[Coffres] Base de données indisponible.")
        return false
    end
    return true
end

-- Pas de repli par concatenation : sans ARK_SQLQuote, le texte tape par le
-- staff partait tel quel dans la requete (injection). ARK_SQLQuote est charge
-- par ark_core avant toute commande ; s'il manquait, l'erreur vaut mieux.
local function q(str)
    return ARK_SQLQuote(str)
end

-- Les comptes de banque (un par personnage, banque|<char_id>|compte) n'ont pas
-- de pose : leur guichet est ailleurs, et ils n'ont rien d'un coffre perdu.
-- Hors de la liste deroulante, des « orphelins » et du bilan ; `coffres banque`
-- les montre quand on les cherche. Condition sur l'alias `c` d'ark_chests.
local HORS_COMPTES_BANQUE = "NOT (c.chest_type = 'banque' AND c.owner_identifier <> 'public')"

-- ── Colonne d'ancrage du journal des coffres ───────────────────────────────
-- ARCHITECTURE-ArkVault : le passage au moteur ArkVault renomme
-- `ark_chest_logs.chest_db_id` en `chest_id` (etape M8 de la migration). Les
-- deux formes coexistent dans le temps, et PAS seulement de part et d'autre
-- du jour J :
--   * aujourd'hui, moteur `legacy` en production  -> `chest_db_id` ;
--   * apres `ark_vault_migrer --go`               -> `chest_id` ;
--   * moteur `vault` charge mais migration pas encore lancee -> encore
--     `chest_db_id` (sv_vault_schema.lua le detecte et le dit explicitement) ;
--   * retour arriere par sv_vault_downgrade SANS l'option `--journal` ->
--     `chest_id` alors que le moteur est redevenu `legacy`.
--
-- POURQUOI on interroge le SCHEMA et non le moteur charge : le nom de la
-- colonne appartient a la base, pas au moteur. Migrer et basculer le moteur
-- sont deux actes distincts, et le retour arriere ne les defait pas ensemble.
-- Tester `ArkVault` supposerait qu'ils vont toujours de pair : ils n'y vont
-- pas, et les deux etats mixtes ci-dessus donneraient une requete fausse.
local COL_JOURNAL_HERITEE = "chest_db_id"
local COL_JOURNAL_VAULT   = "chest_id"

-- Resolu une fois, garde jusqu'au prochain echec de lecture du journal (voir
-- forgetJournalColumn) : une migration en cours de session ne laisse donc pas
-- la commande cassee jusqu'au redemarrage.
local _colJournal = nil

local function forgetJournalColumn()
    _colJournal = nil
end

--- Resout le nom de la colonne du journal puis appelle cb(colonne).
--- cb(nil) = on ne sait pas : l'appelant REFUSE de lire le journal. Echec
--- ferme volontaire — mieux vaut « journal illisible » affiche au staff qu'une
--- requete construite au hasard qui tombe en erreur SQL le jour de la bascule.
local function withJournalColumn(cb)
    if _colJournal then return cb(_colJournal) end
    if not ArkaiaDB then return cb(nil) end

    ArkaiaDB:ArkaiaRunQuery(
        "SELECT LOWER(`COLUMN_NAME`) AS c FROM `information_schema`.`COLUMNS`"
        .. " WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = 'ark_chest_logs'"
        .. " AND `COLUMN_NAME` IN ('" .. COL_JOURNAL_VAULT .. "', '" .. COL_JOURNAL_HERITEE .. "');",
    function(rows, err)
        if err or not rows then return cb(nil) end

        local vues = {}
        for _, r in ipairs(rows) do vues[tostring(r.c or "")] = true end

        -- Les deux colonnes presentes en meme temps est une anomalie (la
        -- migration RENOMME, elle ne duplique pas). Dans ce cas seulement, le
        -- moteur charge departage : c'est lui qui decide ou les nouvelles
        -- lignes sont ecrites, donc ou se trouve l'historique recent.
        if vues[COL_JOURNAL_VAULT] and vues[COL_JOURNAL_HERITEE] then
            local moteurVault = istable(ArkVault) and istable(ArkVault.PERMS)
            if moteurVault then
                _colJournal = COL_JOURNAL_VAULT
            else
                _colJournal = COL_JOURNAL_HERITEE
            end
            print("[Coffres] ark_chest_logs porte A LA FOIS `" .. COL_JOURNAL_VAULT .. "` et `"
                .. COL_JOURNAL_HERITEE .. "` : lecture sur `" .. _colJournal .. "` (moteur actif).")
        elseif vues[COL_JOURNAL_VAULT] then
            _colJournal = COL_JOURNAL_VAULT
        elseif vues[COL_JOURNAL_HERITEE] then
            _colJournal = COL_JOURNAL_HERITEE
        end

        cb(_colJournal)
    end)
end

-- Les commandes qui touchent aux reglages ou aux droits passent par le module
-- V2. S'il n'est pas charge, mieux vaut le dire que planter sur un appel a nil.
local function v2Ready(ply)
    if ArkChestsV2 and ArkChestsV2.LoadMeta and ArkChestsV2.Perms then return true end
    msg(ply, "[Coffres] Module de gestion des coffres (V2) indisponible.")
    return false
end

-- Trace staff. Le journal du coffre reçoit l'action, et le journal staff aussi
-- quand il est présent : une manipulation de coffre par un admin doit être
-- retrouvable des deux côtés.
local function trace(admin, chestDbId, action, details)
    if ArkChestsV2 and ArkChestsV2.Log then
        ArkChestsV2.Log(chestDbId, IsValid(admin) and admin or nil, action, {
            meta = { staff = IsValid(admin) and admin:SteamID() or "console", details = details },
        })
    end
    if ARK_STAFF_LOGS and ARK_STAFF_LOGS.Add then
        ARK_STAFF_LOGS.Add(admin, "Coffre " .. action, {}, string.format("#%s %s", tostring(chestDbId), tostring(details or "")))
    end
    print(string.format("[Coffres][STAFF] %s -> %s sur coffre #%s %s",
        IsValid(admin) and (admin:Nick() .. " " .. admin:SteamID()) or "console",
        action, tostring(chestDbId), tostring(details or "")))
end

-- ── Résolution d'un coffre ─────────────────────────────────────────────────
-- Le staff désigne un coffre par son numéro. C'est la seule désignation stable :
-- le nom change, la position change, le propriétaire change.
--
-- LE NUMERO NE CHANGE PAS A LA BASCULE : ark_vault.id conserve a l'unite pres
-- l'ancien chest_db_id (ARCHITECTURE-ArkVault D1 / M4). Le « #42 » que le staff
-- a en tete, dans ses notes et dans ses tickets reste donc valide, et tout ce
-- fichier continue de parler en #dbId.

-- Sous ArkVault, le contenu n'est plus un blob : c'est une ligne par case. Mais
-- la moitie de ce module lit encore `r.content` comme une chaine JSON
-- « case -> {item, qty} » (countItems, coffrecontenu, coffresupprimer).
--
-- POURQUOI on reconstruit la chaine plutot que de reecrire ces affichages : la
-- forme de la fiche est le contrat interne entre la resolution et les dix
-- commandes qui la consomment. Le changer obligerait a toucher les dix, dont
-- huit ne sont pas dans le perimetre de ce patch. On garde donc UNE seule forme
-- de fiche, et c'est la couche de lecture qui s'adapte au moteur.
local function contenuEnJSON(slots)
    local t = {}
    for slot, e in pairs(slots or {}) do
        -- Clefs en TEXTE : util.TableToJSON rendrait un tableau JSON (et non un
        -- objet) sur des clefs numeriques contigues, ce que les lecteurs de
        -- `content` ne savent pas relire.
        t[tostring(slot)] = { item = e.item, qty = e.qty, data = e.data }
    end
    if not next(t) then return "{}" end
    local ok, js = pcall(util.TableToJSON, t)
    return (ok and js) or "{}"
end

-- La vue ArkVault n'expose pas la date de modification (elle ne sert qu'au
-- staff) mais le cache la porte : State.Field rend les scalaires du coffre
-- charge sans copie profonde.
local function dateMaj(chestId)
    local ts = tonumber(ArkVault.State.Field(chestId, "updated_ts"))
    if not ts then return nil end
    return os.date("%Y-%m-%d %H:%M:%S", ts)
end

-- Vue ArkVault -> fiche a la forme historique.
local function ficheDepuisVue(v)
    if not istable(v) then return nil end

    -- Le triplet d'identite ne vit plus dans la ligne du coffre : c'est un
    -- ALIAS, et l'alias primaire est celui que le shim rend aux consommateurs
    -- (§6.1). Les commandes de ce fichier qui agissent (renommer, supprimer,
    -- transferer, deplacer) passent toutes par ArkChests.*, qui s'adresse par
    -- triplet : il leur faut donc celui-la, et pas un autre.
    local cType, cOwner, vID = ArkVault.LegacyOf(v.id)
    if not vID then
        -- On n'invente PAS 'world/public/1' en repli : ce triplet existe pour de
        -- vrai en base, et le fabriquer ferait agir une commande staff sur le
        -- coffre de quelqu'un d'autre. Les champs restent nils, les commandes
        -- qui en dependent echoueront — c'est le comportement voulu.
        print(string.format(
            "[Coffres] Coffre #%d sans alias primaire : identite heritee inconnue, les commandes d'action vont refuser.",
            v.id))
    end

    -- PIEGE Lua : `cond and x or nil` ne rend jamais nil quand x est faux ou
    -- nul. On construit donc la pose par des affectations explicites, ou chaque
    -- branche est visible — « pas pose » doit rester un etat legitime et non
    -- une coordonnee zero.
    local spawnId, posX, posY, posZ, angY
    if v.placed then
        -- La pose est desormais adressee par chest_id (une pose par coffre,
        -- garantie par la cle primaire de ark_vault_pose). L'id fait donc
        -- office de « numero de pose » : les lecteurs de ce champ ne testent
        -- que sa presence, sauf l'affichage de la fiche qui l'imprime.
        spawnId = v.id
        if v.pos then posX, posY, posZ = v.pos.x, v.pos.y, v.pos.z end
        if v.ang then angY = v.ang.y end
    end

    return {
        chest_db_id      = v.id,
        chest_type       = cType,
        owner_identifier = cOwner,
        vault_id         = vID,
        ryos             = v.ryos,
        content          = contenuEnJSON(v.slots),
        updated_at       = dateMaj(v.id),
        -- Un seul nom desormais (§9 « les noms sont incoherents ») : les deux
        -- champs historiques portent la meme valeur, donc tous les
        -- `meta_name or chest_name` du fichier rendent le bon nom.
        meta_name        = v.name,
        chest_name       = v.name,
        a_un_code        = v.has_pin and 1 or 0,
        spawn_id         = spawnId,
        min_grade        = v.min_grade,
        pos_x            = posX,
        pos_y            = posY,
        pos_z            = posZ,
        ang_y            = angY,
    }
end

local function fetchChest(dbId, cb)
    if moteur() == MOTEUR_VAULT then
        local id = math.floor(tonumber(dbId) or 0)
        if id <= 0 then cb(nil) return end

        -- Ensure charge coffre + contenu + membres + pose en une lecture et
        -- coalesce les appels concurrents ; Read rend une copie profonde, ou nil
        -- si la lecture a echoue. nil signifie « je ne sais pas », jamais
        -- « coffre vide » : c'est exactement la distinction que l'ancien
        -- `cb({})` perdait.
        ArkVault.Ensure(id, function(ok)
            if not ok then cb(nil) return end
            cb(ficheDepuisVue(ArkVault.Read(id)))
        end)
        return
    end

    local sql = string.format([[
        SELECT c.chest_db_id, c.chest_type, c.owner_identifier, c.vault_id,
               c.ryos, c.content, c.updated_at,
               m.name AS meta_name,
               (m.pin_hash IS NOT NULL AND m.pin_hash <> '') AS a_un_code,
               s.spawn_id, s.chest_name, s.min_grade,
               s.pos_x, s.pos_y, s.pos_z, s.ang_y
        FROM ark_chests c
        LEFT JOIN ark_chest_meta m ON m.chest_db_id = c.chest_db_id
        LEFT JOIN ark_chest_spawns s
               ON s.chest_type = c.chest_type
              AND s.owner_identifier = c.owner_identifier
              AND s.vault_id = c.vault_id
        WHERE c.chest_db_id = %d LIMIT 1;
    ]], dbId)

    ArkaiaDB:ArkaiaRunQuery(sql, function(rows, err)
        if err or not rows or #rows == 0 then cb(nil) return end
        cb(rows[1])
    end)
end

-- UN STAFF NE SE SERT PAS LUI-MEME DANS UN COFFRE.
--
-- Reinitialiser le code d'un coffre ou en verser le contenu dans un autre est
-- un geste du staff sur le bien des joueurs. Celui qui est membre ou
-- proprietaire du coffre vise, par l'un quelconque de ses personnages, passe la
-- main a un collegue. Le superadmin et la console restent libres, comme pour
-- ARK_SAM_PLAYER.PasPourSoi.
--
-- Proprietaire : un coffre personnel (individuel, compte de banque) dont
-- owner_identifier est l'un de ses personnages. Membre : une ligne de la liste
-- des membres du coffre, quels qu'en soient les droits. La liste est lue dans
-- la table du moteur actif. Lecture impossible = refus.
local REFUS_SON_COFFRE = "Tu es membre ou proprietaire de ce coffre : demande a un autre membre du staff."

local function PasSonCoffre(ply, r, cb)
    if ply == nil or not IsValid(ply) or ply:IsSuperAdmin() then return cb(true) end
    local sid = tostring(ply:SteamID64() or "")
    local dbId = math.floor(tonumber(r.chest_db_id) or 0)
    if sid == "" or dbId <= 0 then return cb(false, "Coffre ou compte illisible.") end

    local owner = tostring(r.owner_identifier or "")
    if owner == sid then return cb(false, REFUS_SON_COFFRE) end

    local tMembres, cMembres = "ark_chest_member_perms", "chest_db_id"
    if moteur() == MOTEUR_VAULT then tMembres, cMembres = "ark_vault_member", "chest_id" end

    local proprio = "0"
    if owner:match("^%d+$") and #owner <= 10 then
        proprio = string.format([[(SELECT COUNT(*) FROM ark_characters c
            INNER JOIN ark_players p ON p.ark_id = c.ark_player_id
            WHERE c.ark_char_id = %s AND p.ark_steamid = %s)]], owner, q(sid))
    end

    ArkaiaDB:ArkaiaRunQuery(string.format([[
        SELECT %s AS proprio,
               (SELECT COUNT(*) FROM %s m
                  INNER JOIN ark_characters c ON c.ark_char_id = m.char_id
                  INNER JOIN ark_players p ON p.ark_id = c.ark_player_id
                 WHERE m.%s = %d AND p.ark_steamid = %s) AS membre;
    ]], proprio, tMembres, cMembres, dbId, q(sid)), function(rows, err)
        if err or not rows or not rows[1] then return cb(false, "Lecture des membres impossible.") end
        if (tonumber(rows[1].proprio) or 0) > 0 or (tonumber(rows[1].membre) or 0) > 0 then
            return cb(false, REFUS_SON_COFFRE)
        end
        cb(true)
    end)
end

-- fetchChest, puis PasSonCoffre : le rappel ne recoit le coffre que si le staff
-- n'en est ni membre ni proprietaire. Un coffre introuvable passe tel quel
-- (cb(nil)), pour que chaque commande garde son propre message.
local function fetchChestPasLeSien(ply, dbId, cb)
    fetchChest(dbId, function(r)
        if not r then return cb(nil) end
        PasSonCoffre(ply, r, function(autorise, why)
            if autorise then return cb(r) end
            msg(ply, "[Coffres] " .. tostring(why))
        end)
    end)
end

-- Nombre d'objets réellement présents, pour ne pas afficher une taille de JSON.
local function countItems(content)
    if not content or content == "" then return 0 end
    local ok, t = pcall(util.JSONToTable, content)
    if not ok or not istable(t) then return 0 end
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

-- ── La liste déroulante des coffres ────────────────────────────────────────
-- Taper un numéro de coffre à l'aveugle ne sert à rien : personne ne connaît
-- l'identifiant du coffre qu'il a sous les yeux. On propose donc la liste, et
-- le champ de recherche de SAM permet de la filtrer — le libellé contient à la
-- fois le numéro, le nom et le propriétaire, donc chercher « Hyuga », « 16607 »
-- ou « Coffre du Kage » fonctionne également.
--
-- DEUX PIÈGES, tous deux déjà payés dans ce projet :
--
--  1. Les options d'un dropdown SAM sont figées au chargement du module. Passer
--     une table construite sur le moment donne une liste vide à jamais. On passe
--     donc UNE table persistante, remplie EN PLACE — jamais réassignée.
--
--  2. Le menu SAM est construit côté CLIENT, mais la liste vient de la base,
--     donc du serveur. Il faut l'envoyer. Elle ne part qu'au staff, et
--     seulement quand elle a changé.
-- Désigner le coffre qu'on a sous les yeux : chercher son numéro dans une liste
-- de 280 quand il est juste devant soi n'a aucun sens.
--
-- DEUX listes plutôt qu'une. Ajouter cette entrée à la liste commune aurait
-- obligé les neuf commandes existantes à la gérer, sinon choisir « je vise »
-- dans l'une d'elles aurait répondu « choisis un coffre » sans rien expliquer.
-- Restructurer neuf commandes qui fonctionnent pour ajouter une option est un
-- mauvais échange : on tient donc une seconde liste, remplie dans le même geste,
-- et les commandes qui savent résoudre un visé l'utilisent.
local AIM_OPTION = "◆ le coffre que je vise"

local OPT_CHESTS     = { "(aucun coffre charge)" }
local OPT_CHESTS_AIM = { AIM_OPTION, "(aucun coffre charge)" }

-- Remplit les tables EN PLACE. Les réassigner casserait le lien que SAM garde.
local function FillOptions(liste)
    for i = #OPT_CHESTS, 1, -1 do OPT_CHESTS[i] = nil end
    for i = #OPT_CHESTS_AIM, 1, -1 do OPT_CHESTS_AIM[i] = nil end

    OPT_CHESTS_AIM[1] = AIM_OPTION

    if #liste == 0 then
        OPT_CHESTS[1] = "(aucun coffre)"
        OPT_CHESTS_AIM[2] = "(aucun coffre)"
        return
    end
    for i = 1, #liste do
        OPT_CHESTS[i] = liste[i]
        OPT_CHESTS_AIM[i + 1] = liste[i]
    end
end

-- Index identité → numéro, reconstruit à chaque rafraîchissement de la liste.
-- Il permet de résoudre « le coffre que je vise » SANS requête, donc sans
-- rappel différé : c'est ce qui rend le ciblage utilisable par les commandes
-- qui attendent leur cible immédiatement.
IDX_IDENTITE = IDX_IDENTITE or {}

function CleIdentite(cType, cOwner, vId)
    return string.format("%s|%s|%s", tostring(cType or ""), tostring(cOwner or ""), tostring(vId or ""))
end

-- Du libellé affiché vers le numéro. Accepte aussi un numéro tapé à la main :
-- l'habitude de taper directement doit continuer de marcher.
local function ResolveId(label)
    label = tostring(label or "")
    local direct = tonumber(label)
    if direct then return math.floor(direct) end
    local id = label:match("^#(%d+)")
    return id and tonumber(id) or nil
end

-- Le coffre visé, ou à défaut le plus proche.
--
-- Le tracé seul ne suffit pas en pratique : un coffre est bas et large, viser
-- pile son collisionneur depuis deux mètres rate souvent. On retombe donc sur le
-- plus proche dans un rayon court, ce qui correspond à l'intention réelle
-- (« celui-là, devant moi »).
local function TraceChest(ply)
    if not IsValid(ply) then return nil end

    local tr = util.TraceLine({
        start  = ply:GetShootPos(),
        endpos = ply:GetShootPos() + ply:GetAimVector() * 400,
        filter = ply,
    })
    if IsValid(tr.Entity) and tr.Entity:GetClass() == "ark_chest" then
        return tr.Entity
    end

    local best, bestDist
    for _, e in ipairs(ents.FindInSphere(ply:GetPos(), 200)) do
        if IsValid(e) and e:GetClass() == "ark_chest" then
            local d = e:GetPos():DistToSqr(ply:GetPos())
            if not bestDist or d < bestDist then best, bestDist = e, d end
        end
    end
    return best
end

-- Même fiche que fetchChest, mais depuis une entité posée dans le monde.
--
-- Sous ArkVault le lien entite -> coffre vit dans un registre serveur bijectif
-- (§3.5) : on le lui demande directement. C'est plus court ET plus sur que de
-- relire le triplet sur l'entite — une entite non liee (spawn AdvDupe2, menu Q)
-- rend nil, et la commande refuse au lieu de resoudre un coffre au hasard.
--
-- En legacy, on garde exactement l'ancien chemin : les getters de l'entite
-- portent le triplet, et c'est lui qui adresse la ligne de contenu.
local function fetchChestByIdentity(cType, cOwner, vID, cb)
    ArkaiaDB:ArkaiaRunQuery(string.format([[
        SELECT c.chest_db_id, c.chest_type, c.owner_identifier, c.vault_id,
               c.ryos, c.content, c.updated_at,
               m.name AS meta_name,
               (m.pin_hash IS NOT NULL AND m.pin_hash <> '') AS a_un_code,
               s.spawn_id, s.chest_name, s.min_grade,
               s.pos_x, s.pos_y, s.pos_z, s.ang_y
        FROM ark_chests c
        LEFT JOIN ark_chest_meta m ON m.chest_db_id = c.chest_db_id
        LEFT JOIN ark_chest_spawns s
               ON s.chest_type = c.chest_type
              AND s.owner_identifier = c.owner_identifier
              AND s.vault_id = c.vault_id
        WHERE c.chest_type = %s AND c.owner_identifier = %s AND c.vault_id = %s
        LIMIT 1;
    ]], q(cType), q(cOwner), q(vID)), function(rows, err)
        if err or not rows or #rows == 0 then cb(nil) return end
        cb(rows[1])
    end)
end

local function fetchChestByEntity(ent, cb)
    if not IsValid(ent) then cb(nil) return end

    if moteur() == MOTEUR_VAULT then
        local id = isfunction(ArkVault.Id) and ArkVault.Id(ent) or nil
        if not id then cb(nil) return end
        fetchChest(id, cb)
        return
    end

    fetchChestByIdentity(ent:GetChestType(), ent:GetChestOwner(), ent:GetVaultID(), cb)
end

-- Numéro du coffre visé, RENDU IMMÉDIATEMENT.
--
-- En moteur vault l'entité porte son identifiant, la question ne se pose pas.
-- En legacy, l'entité ne porte que son triplet d'identité et le numéro vit en
-- base : on le lit dans l'index bâti au dernier rafraîchissement de la liste,
-- plutôt que d'ouvrir une requête. Un rappel différé obligerait chaque commande
-- appelante à devenir asynchrone, alors qu'elles résolvent toutes leur cible
-- sur place.
--
-- Rend nil ET explique pourquoi : rien n'est plus déroutant qu'une commande qui
-- ne répond pas. Les trois causes sont distinctes et se corrigent différemment.
-- Le ciblage explique lui-meme chacun de ses echecs, avec des causes distinctes
-- qui se corrigent differemment. Les commandes, elles, enchainent un « choisis
-- un coffre dans la liste » generique. Les deux ensemble donneraient un message
-- juste suivi d'un message a cote de la plaque. Ce temoin fait taire le second.
--
-- Un seul joueur suffit : une commande resout sa cible dans le meme appel, il
-- n'y a jamais deux resolutions en vol en meme temps.
local _cibleExpliquee = nil

local function CibleExpliquee(ply)
    if _cibleExpliquee == ply then
        _cibleExpliquee = nil
        return true
    end
    return false
end

local function IdVise(ply)
    local ent = TraceChest(ply)
    if not IsValid(ent) then
        msg(ply, "[Coffres] Aucun coffre devant toi — approche-toi, ou choisis-le dans la liste.")
        _cibleExpliquee = ply
        return nil
    end

    if moteur() == MOTEUR_VAULT then
        local id = isfunction(ArkVault.Id) and ArkVault.Id(ent) or nil
        if not id then
            msg(ply, "[Coffres] Ce coffre n'est lie a aucune ligne en base.")
            _cibleExpliquee = ply
            return nil
        end
        return id
    end

    local id = IDX_IDENTITE[CleIdentite(ent:GetChestType(), ent:GetChestOwner(), ent:GetVaultID())]
    if not id then
        -- Coffre cree depuis le dernier rafraichissement, ou sans ligne en base.
        -- On relance la liste : le prochain essai aboutira si la ligne existe.
        msg(ply, "[Coffres] Ce coffre n'est pas encore dans la liste. Je la rafraichis — reessaie dans un instant.")
        if ARK_SAM_RefreshChestOptions then ARK_SAM_RefreshChestOptions(true, ply) end
        _cibleExpliquee = ply
        return nil
    end
    return id
end

-- Le point d'entree des commandes : un libelle de liste, un numero tape a la
-- main, ou « je vise ». Remplace l'ancien ResolveId au niveau des commandes.
local function ResoudreIdOuVise(ply, choix)
    if tostring(choix or "") == AIM_OPTION then
        return IdVise(ply)
    end
    return ResolveId(choix)
end

-- Résolution UNIQUE d'un choix de coffre, quelle que soit sa provenance :
-- l'option « je vise », un libellé de la liste, ou un numéro tapé à la main.
-- Rend la fiche complète, plus l'entité quand elle existe dans le monde.
local function ResoudreCoffre(ply, choix, cb)
    if tostring(choix or "") == AIM_OPTION then
        local ent = TraceChest(ply)
        if not IsValid(ent) then
            msg(ply, "[Coffres] Aucun coffre devant toi — approche-toi, ou choisis-le dans la liste.")
            cb(nil)
            return
        end
        fetchChestByEntity(ent, function(r)
            if not r then
                msg(ply, "[Coffres] Ce coffre n'a aucune ligne en base — il n'existe que le temps de la session.")
                cb(nil)
                return
            end
            r._ent = ent
            cb(r)
        end)
        return
    end

    local dbId = ResolveId(choix)
    if not dbId then
        msg(ply, "[Coffres] Choisis un coffre dans la liste, ou « " .. AIM_OPTION .. " ».")
        cb(nil)
        return
    end

    fetchChest(dbId, function(r)
        if not r then
            msg(ply, "[Coffres] Aucun coffre n°" .. dbId .. ".")
            cb(nil)
            return
        end
        cb(r)
    end)
end

if SERVER then
    util.AddNetworkString("ARK_SAM_ChestOptions")

    local lastSignature

    local function StaffReceivers()
        local out = {}
        for _, p in ipairs(player.GetAll()) do
            local staff = p:IsSuperAdmin()
                or (ARK_STAFF_SV and ARK_STAFF_SV.IsStaff and ARK_STAFF_SV.IsStaff(p))
            if staff then out[#out + 1] = p end
        end
        return out
    end

    -- Un seul emetteur, quelle que soit la provenance de la liste : la
    -- detection de changement et le cadrage reseau ne doivent exister qu'une
    -- fois, sinon les deux moteurs divergeraient sur « quand envoyer ».
    local function envoyerOptions(liste, force, only)
        local sig = table.concat(liste, "|")
        if not force and sig == lastSignature then return end
        lastSignature = sig

        local cibles = only and { only } or StaffReceivers()
        if #cibles == 0 then return end

        net.Start("ARK_SAM_ChestOptions")
        net.WriteUInt(#liste, 16)
        for _, l in ipairs(liste) do net.WriteString(l) end
        net.Send(cibles)
    end

    -- Un seul formateur de libelle, pour la meme raison : le libelle est aussi
    -- ce que ResolveId relit (« #42 · ... »), donc sa forme est porteuse.
    local function libelle(id, nom, cType, cOwner, pose)
        nom = tostring(nom or "")
        if nom == "" then nom = "sans nom" end
        -- Les coffres absents du monde sont marqués : c'est l'information qui
        -- compte le plus quand on en cherche un.
        local marque = pose and "" or "  [HORS MONDE]"
        return string.format("#%s · %s · %s/%s%s",
            tostring(id), nom, tostring(cType), tostring(cOwner), marque)
    end

    -- `force` : ignore la détection de changement (utile juste après une action
    -- du staff, où l'on veut la liste à jour immédiatement).
    function ARK_SAM_RefreshChestOptions(force, only)
        local m = moteur()
        -- Pas de message ici : cette fonction tourne sur timer, sans acteur a
        -- prevenir. Elle ne fait rien tant que le moteur n'est pas utilisable —
        -- le prochain tour de 120 s reprendra.
        if m == MOTEUR_ATTENTE then return end
        if not ArkaiaDB then return end

        if m == MOTEUR_VAULT then
            -- ArkVault.List rend exactement ce que la liste affiche (id, nom,
            -- portee, proprietaire, pose) : rien a recoder en SQL ici.
            -- Le plafond est haut mais borne : la liste part par le reseau, et
            -- un parc qui exploserait doit tronquer plutot que saturer.
            ArkVault.List({ limit = 2000 }, function(rows, err)
                if err or not rows then return end

                -- L'ordre historique est « poses d'abord, puis par numero » :
                -- List trie par id seul, on refait le premier critere ici.
                local tri = {}
                for i = 1, #rows do tri[i] = rows[i] end
                table.sort(tri, function(a, b)
                    if a.placed ~= b.placed then return a.placed end
                    return a.id < b.id
                end)

                local liste = {}
                for _, r in ipairs(tri) do
                    liste[#liste + 1] = libelle(r.id, r.name, r.scope, r.owner_ref, r.placed)
                end
                envoyerOptions(liste, force, only)
            end)
            return
        end

        ArkaiaDB:ArkaiaRunQuery([[
            SELECT c.chest_db_id AS id, c.chest_type AS type, c.owner_identifier AS owner,
                   c.vault_id AS vault,
                   COALESCE(NULLIF(m.name,''), NULLIF(s.chest_name,''), '') AS nom,
                   (s.spawn_id IS NOT NULL) AS pose,
                   c.ryos
            FROM ark_chests c
            LEFT JOIN ark_chest_meta m ON m.chest_db_id = c.chest_db_id
            LEFT JOIN ark_chest_spawns s
                   ON s.chest_type = c.chest_type
                  AND s.owner_identifier = c.owner_identifier
                  AND s.vault_id = c.vault_id
            WHERE ]] .. HORS_COMPTES_BANQUE .. [[
            ORDER BY (s.spawn_id IS NULL), c.chest_db_id;
        ]], function(rows, err)
            if err then return end
            rows = rows or {}

            local liste = {}
            local index = {}
            for _, r in ipairs(rows) do
                liste[#liste + 1] = libelle(r.id, r.nom, r.type, r.owner, tonumber(r.pose) == 1)
                -- L'index sert au ciblage : l'entite du monde porte son triplet
                -- d'identite, la base porte le numero. Sans cette table, designer
                -- le coffre qu'on a sous les yeux imposerait une requete, donc un
                -- rappel differe, donc de restructurer les neuf commandes qui
                -- resolvent leur cible de facon immediate.
                index[CleIdentite(r.type, r.owner, r.vault)] = tonumber(r.id)
            end
            IDX_IDENTITE = index

            envoyerOptions(liste, force, only)
        end)
    end

    -- Au démarrage, puis de loin en loin. La détection de changement fait que
    -- ce rythme ne coûte rien quand rien ne bouge.
    hook.Add("InitPostEntity", "ARK_SAM_ChestOptions_Boot", function()
        timer.Simple(25, function() ARK_SAM_RefreshChestOptions(true) end)
    end)

    timer.Create("ARK_SAM_ChestOptions_Tick", 120, 0, function()
        ARK_SAM_RefreshChestOptions(false)
    end)

    -- Un staff qui arrive doit avoir la liste sans attendre le prochain tour.
    hook.Add("PlayerInitialSpawn", "ARK_SAM_ChestOptions_Join", function(ply)
        timer.Simple(12, function()
            if not IsValid(ply) then return end
            local staff = ply:IsSuperAdmin()
                or (ARK_STAFF_SV and ARK_STAFF_SV.IsStaff and ARK_STAFF_SV.IsStaff(ply))
            if staff then ARK_SAM_RefreshChestOptions(true, ply) end
        end)
    end)
end

if CLIENT then
    net.Receive("ARK_SAM_ChestOptions", function()
        local n = net.ReadUInt(16)
        local liste = {}
        for _ = 1, n do liste[#liste + 1] = net.ReadString() end
        FillOptions(liste)
    end)
end

-- Catégorie à part, comme « Drapeaux ». Noyées dans « Arkaia » avec une
-- cinquantaine d'autres commandes, celles des coffres étaient introuvables.
command.set_category("Coffres")

-- ── Liste ──────────────────────────────────────────────────────────────────
command.new("coffres")
    :Aliases("arkcoffres", "chestlist")
    :SetPermission("ark_chests_list", "admin")
    :Help("Liste les coffres. Filtre optionnel : un type (world/clan/faction), un nom de clan, 'orphelins', ou 'banque' (guichets et comptes).")
    :AddArg("text", { hint = "filtre (optionnel)", optional = true, default = "" })
    :OnExecute(function(ply, filtre)
        if not dbReady(ply) then return end

        filtre = string.Trim(tostring(filtre or ""))
        local where, titre = "", "tous les coffres"
        local sql
        -- Lu UNE fois : la requete et son depouillement doivent parler du meme
        -- moteur, meme si le second s'execute une seconde plus tard.
        local m = moteur()

        if m == MOTEUR_VAULT then
            -- ark_chests ⋈ meta ⋈ spawns devient ark_vault ⋈ ark_vault_pose
            -- (contrat §7.2). Les colonnes gardent leurs noms de sortie : c'est
            -- l'affichage juste en dessous qui est le contrat, pas le SQL.
            --
            -- POURQUOI une requete et pas ArkVault.List : la liste du staff
            -- affiche une colonne CODE, et la presence d'un code n'est pas dans
            -- les lignes de List. Charger 300 coffres en cache pour lire un
            -- booleen serait payer une lecture complete par ligne affichee.
            if filtre:lower() == "orphelins" then
                -- Un coffre qui existe en base mais nulle part dans le monde.
                where = "AND p.chest_id IS NULL"
                titre = "coffres absents du monde"
            elseif filtre ~= "" then
                where = string.format("AND (v.scope = %s OR v.owner_ref = %s)", q(filtre), q(filtre))
                titre = "filtre « " .. filtre .. " »"
            end

            -- `state <> 'deleted'` : un coffre supprime garde sa ligne (l'id est
            -- l'ancre du retour arriere) mais n'existe plus pour le staff. Les
            -- archives, elles, restent listees — elles sont justement ce qu'on
            -- cherche quand on demande les orphelins.
            sql = string.format([[
                SELECT v.id AS chest_db_id, v.scope AS chest_type, v.owner_ref AS owner_identifier,
                       v.ryos, v.name AS nom,
                       (p.chest_id IS NOT NULL) AS pose,
                       (v.pin_hash IS NOT NULL AND v.pin_hash <> '') AS code
                FROM ark_vault v
                LEFT JOIN ark_vault_pose p ON p.chest_id = v.id
                WHERE v.state <> 'deleted' %s
                ORDER BY v.ryos DESC, v.id ASC
                LIMIT 400;
            ]], where)
        else
            if filtre:lower() == "orphelins" then
                -- Un coffre qui existe en base mais nulle part dans le monde.
                where = "AND s.spawn_id IS NULL AND " .. HORS_COMPTES_BANQUE
                titre = "coffres absents du monde"
            elseif filtre:lower() == "banque" then
                -- Les guichets ET les comptes des personnages, sur demande.
                where = "AND c.chest_type = 'banque'"
                titre = "banque : guichets et comptes"
            elseif filtre ~= "" then
                where = string.format("AND (c.chest_type = %s OR c.owner_identifier = %s) AND %s",
                    q(filtre), q(filtre), HORS_COMPTES_BANQUE)
                titre = "filtre « " .. filtre .. " »"
            else
                where = "AND " .. HORS_COMPTES_BANQUE
            end

            sql = string.format([[
                SELECT c.chest_db_id, c.chest_type, c.owner_identifier, c.vault_id, c.ryos,
                       COALESCE(m.name, s.chest_name, '') AS nom,
                       (s.spawn_id IS NOT NULL) AS pose,
                       (m.pin_hash IS NOT NULL AND m.pin_hash <> '') AS code,
                       LENGTH(c.content) AS taille
                FROM ark_chests c
                LEFT JOIN ark_chest_meta m ON m.chest_db_id = c.chest_db_id
                LEFT JOIN ark_chest_spawns s
                       ON s.chest_type = c.chest_type
                      AND s.owner_identifier = c.owner_identifier
                      AND s.vault_id = c.vault_id
                WHERE 1=1 %s
                ORDER BY c.ryos DESC, c.chest_db_id ASC
                LIMIT 400;
            ]], where)
        end

        ArkaiaDB:ArkaiaRunQuery(sql, function(rows, err)
            if err then msg(ply, "[Coffres] Erreur : " .. tostring(err)) return end
            rows = rows or {}

            -- Le triplet herite est un ALIAS, pas une colonne du coffre : sous
            -- ArkVault il vient de l'index en memoire, pas d'une jointure de
            -- plus. Ici la valeur ne sert QU'A l'affichage, jamais a agir, donc
            -- un « - » quand l'alias est inconnu est une reponse honnete.
            if m == MOTEUR_VAULT then
                for _, r in ipairs(rows) do
                    local _, _, vID = ArkVault.LegacyOf(tonumber(r.chest_db_id))
                    r.vault_id = vID or "-"
                end
            end

            console(ply, "")
            console(ply, "=========== COFFRES — " .. titre .. " ===========")
            console(ply, string.format("%-7s %-9s %-16s %-22s %9s %5s %5s %s",
                "N°", "TYPE", "PROPRIETAIRE", "VAULT", "RYOS", "POSE", "CODE", "NOM"))

            local totalRyos, sansPose = 0, 0
            for _, r in ipairs(rows) do
                local ryos = tonumber(r.ryos) or 0
                totalRyos = totalRyos + ryos
                local pose = tonumber(r.pose) == 1
                if not pose then sansPose = sansPose + 1 end

                console(ply, string.format("%-7s %-9s %-16s %-22s %9d %5s %5s %s",
                    "#" .. tostring(r.chest_db_id),
                    tostring(r.chest_type):sub(1, 9),
                    tostring(r.owner_identifier):sub(1, 16),
                    tostring(r.vault_id):sub(1, 22),
                    ryos,
                    pose and "oui" or "NON",
                    (tonumber(r.code) == 1) and "oui" or "-",
                    tostring(r.nom or "")))
            end

            console(ply, string.rep("-", 96))
            console(ply, string.format("%d coffre(s) · %d ryos au total · %d sans pose dans le monde",
                #rows, totalRyos, sansPose))
            if #rows >= 400 then
                console(ply, "Liste tronquee a 400 lignes — affine avec un filtre.")
            end
            console(ply, "Detail d'un coffre : coffreinfo <n°>   ·   s'y rendre : coffregoto <n°>")
            console(ply, "")

            msg(ply, string.format("[Coffres] %d resultat(s) — detail dans ta console.", #rows))
        end)
    end)
:End()

-- ── Fiche détaillée ────────────────────────────────────────────────────────
command.new("coffreinfo")
    :Aliases("arkcoffreinfo", "chestinfo")
    :SetPermission("ark_chests_list", "admin")
    :Help("Affiche la fiche complete d'un coffre.")
    :AddArg("dropdown", { hint = "coffre", options = OPT_CHESTS_AIM })
    :OnExecute(function(ply, choix)
        if not dbReady(ply) then return end
        -- Le libelle porte le numero en tete ; ResolveId accepte aussi un
        -- numero tape directement, pour qui connait deja le sien.
        local dbId = ResoudreIdOuVise(ply, choix)
        if not dbId then
            if not CibleExpliquee(ply) then msg(ply, "[Coffres] Choisis un coffre dans la liste.") end
            return
        end

        fetchChest(dbId, function(r)
            if not r then msg(ply, "[Coffres] Aucun coffre n°" .. dbId .. ".") return end

            local pose = r.spawn_id ~= nil
            console(ply, "")
            console(ply, "=========== COFFRE #" .. dbId .. " ===========")
            console(ply, "Nom          : " .. tostring(r.meta_name or r.chest_name or "(sans nom)"))
            console(ply, "Type         : " .. tostring(r.chest_type))
            console(ply, "Proprietaire : " .. tostring(r.owner_identifier))
            console(ply, "Vault        : " .. tostring(r.vault_id))
            console(ply, "Ryos         : " .. tostring(tonumber(r.ryos) or 0))
            console(ply, "Objets       : " .. countItems(r.content))
            console(ply, "Code pose    : " .. ((tonumber(r.a_un_code) == 1) and "oui" or "non"))
            console(ply, "Grade mini   : " .. (tostring(r.min_grade or "") ~= "" and tostring(r.min_grade) or "aucun"))
            console(ply, "Modifie le   : " .. tostring(r.updated_at))

            if pose then
                console(ply, string.format("Position     : %d %d %d  (pose n°%s)",
                    math.Round(tonumber(r.pos_x) or 0), math.Round(tonumber(r.pos_y) or 0),
                    math.Round(tonumber(r.pos_z) or 0), tostring(r.spawn_id)))
            else
                console(ply, "Position     : AUCUNE — ce coffre n'existe nulle part dans le monde.")
                if (tonumber(r.ryos) or 0) > 0 or countItems(r.content) > 0 then
                    console(ply, "               Il contient pourtant quelque chose : personne ne peut y acceder.")
                end
            end
            console(ply, "")

            msg(ply, "[Coffres] Fiche du coffre #" .. dbId .. " dans ta console.")
        end)
    end)
:End()

-- ── S'y rendre ─────────────────────────────────────────────────────────────
command.new("coffregoto")
    :Aliases("arkcoffregoto", "chestgoto")
    :SetPermission("ark_chests_goto", "admin")
    :Help("Te teleporte au coffre indique.")
    :AddArg("dropdown", { hint = "coffre", options = OPT_CHESTS_AIM })
    :OnExecute(function(ply, choix)
        if not IsValid(ply) then return end
        if not dbReady(ply) then return end
        -- Le libelle porte le numero en tete ; ResolveId accepte aussi un
        -- numero tape directement, pour qui connait deja le sien.
        local dbId = ResoudreIdOuVise(ply, choix)
        if not dbId then
            if not CibleExpliquee(ply) then msg(ply, "[Coffres] Choisis un coffre dans la liste.") end
            return
        end

        fetchChest(dbId, function(r)
            if not r then msg(ply, "[Coffres] Aucun coffre n°" .. dbId .. ".") return end
            if not r.spawn_id then
                msg(ply, "[Coffres] Ce coffre n'a aucune position — il n'existe pas dans le monde.")
                return
            end
            if not IsValid(ply) then return end

            local pos = Vector(tonumber(r.pos_x) or 0, tonumber(r.pos_y) or 0, tonumber(r.pos_z) or 0)

            -- On ne depose jamais quelqu'un dans un solide : on cherche un point
            -- libre autour du coffre, en remontant si besoin.
            local dest
            for _, offset in ipairs({ Vector(0, 0, 80), Vector(96, 0, 80), Vector(-96, 0, 80),
                                      Vector(0, 96, 80), Vector(0, -96, 80), Vector(0, 0, 200) }) do
                local try = pos + offset
                local hull = util.TraceHull({
                    start = try, endpos = try,
                    mins = Vector(-16, -16, 0), maxs = Vector(16, 16, 72),
                    filter = ply, mask = MASK_PLAYERSOLID,
                })
                if not hull.StartSolid then dest = try break end
            end

            if not dest then
                msg(ply, "[Coffres] Aucun emplacement libre autour de ce coffre.")
                return
            end

            ply:SetPos(dest)
            msg(ply, string.format("[Coffres] Coffre #%d — %s.", dbId,
                tostring(r.meta_name or r.chest_name or "sans nom")))
        end)
    end)
:End()

-- ── Renommer ───────────────────────────────────────────────────────────────
command.new("coffrerenommer")
    :Aliases("arkcoffrerenommer", "chestrename")
    :SetPermission("ark_chests_manage", "superadmin")
    :Help("Renomme un coffre (entite, pose et metadonnees en meme temps).")
    :AddArg("dropdown", { hint = "coffre", options = OPT_CHESTS_AIM })
    :AddArg("text", { hint = "nouveau nom" })
    :OnExecute(function(ply, choix, nom)
        if not dbReady(ply) then return end
        -- Le libelle porte le numero en tete ; ResolveId accepte aussi un
        -- numero tape directement, pour qui connait deja le sien.
        local dbId = ResoudreIdOuVise(ply, choix)
        if not dbId then
            if not CibleExpliquee(ply) then msg(ply, "[Coffres] Choisis un coffre dans la liste.") end
            return
        end
        nom = string.Trim(tostring(nom or ""))
        if nom == "" then msg(ply, "[Coffres] Nom vide.") return end

        fetchChest(dbId, function(r)
            if not r then msg(ply, "[Coffres] Aucun coffre n°" .. dbId .. ".") return end

            -- Un seul ecrivain : RenameChest tient l'entite, la pose et la meta
            -- d'un coup. Ecrire directement en base laisserait les trois en
            -- desaccord, ce qui etait deja arrive.
            --
            -- SIGNATURE : RenameChest(cType, cOwner, vID, nom, PAR_QUI) rend son
            -- resultat en RETOUR, elle n'appelle aucun callback. Passer une
            -- fonction en 5e position la faisait atterrir dans `par qui` : le
            -- coffre etait bel et bien renomme, mais la suite ne s'executait
            -- jamais — ni le message, ni la trace, ni le rafraichissement de la
            -- liste. D'ou l'impression tenace que le renommage « ne prend pas » :
            -- le menu continuait d'afficher l'ancien nom.
            if not (ArkChests and ArkChests.RenameChest) then
                msg(ply, "[Coffres] Fonction de renommage indisponible.")
                return
            end

            local ok = ArkChests.RenameChest(r.chest_type, r.owner_identifier, r.vault_id, nom, ply)
            if not ok then
                msg(ply, "[Coffres] Echec du renommage.")
                return
            end

            trace(ply, dbId, "RENAME", nom)
            -- La liste porte le nom : elle doit suivre tout de suite, sinon le
            -- staff cherche encore l'ancien.
            if ARK_SAM_RefreshChestOptions then ARK_SAM_RefreshChestOptions(true) end

            local entites = ArkChests.EntitiesFor
                and #ArkChests.EntitiesFor(r.chest_type, r.owner_identifier, r.vault_id) or 0
            msg(ply, string.format("[Coffres] Coffre #%d renomme en « %s » (%d entite(s) mise(s) a jour dans le monde).",
                dbId, nom, entites))
            if entites == 0 then
                msg(ply, "[Coffres] Attention : aucune entite dans le monde — seule la base a change.")
            end
        end)
    end)
:End()

-- ── Code : etat et reinitialisation ────────────────────────────────────────
command.new("coffrecode")
    :Aliases("arkcoffrecode", "chestcode")
    :SetPermission("ark_chests_code", "superadmin")
    :Help("Etat du code d'un coffre : pose ou non, et combien d'essais rates.")
    :AddArg("dropdown", { hint = "coffre", options = OPT_CHESTS_AIM })
    :OnExecute(function(ply, choix)
        if not dbReady(ply) then return end
        -- Le libelle porte le numero en tete ; ResolveId accepte aussi un
        -- numero tape directement, pour qui connait deja le sien.
        local dbId = ResoudreIdOuVise(ply, choix)
        if not dbId then
            if not CibleExpliquee(ply) then msg(ply, "[Coffres] Choisis un coffre dans la liste.") end
            return
        end

        fetchChest(dbId, function(r)
            if not r then msg(ply, "[Coffres] Aucun coffre n°" .. dbId .. ".") return end

            local aUnCode = tonumber(r.a_un_code) == 1

            -- L'etat du code vient de fetchChest ; SEUL le compteur d'essais
            -- rates vient du journal, dont la colonne d'ancrage change de nom a
            -- la bascule (chest_db_id -> chest_id). On la resout au lieu de la
            -- supposer, et l'affichage reste utile meme si le journal est
            -- illisible : la reponse « ce coffre a-t-il un code » ne depend pas
            -- de lui.
            local function afficher(n, dernier, panne)
                console(ply, "")
                console(ply, "=========== CODE DU COFFRE #" .. dbId .. " ===========")
                console(ply, "Nom        : " .. tostring(r.meta_name or r.chest_name or "(sans nom)"))
                console(ply, "Code pose  : " .. (aUnCode and "oui" or "non"))
                if n then
                    console(ply, "Essais rates : " .. n .. (dernier and ("  (dernier : " .. tostring(dernier) .. ")") or ""))
                else
                    console(ply, "Essais rates : NON LU — " .. tostring(panne))
                end
                if aUnCode then
                    console(ply, "")
                    console(ply, "Le code lui-meme n'est pas lisible : il est stocke sous forme")
                    console(ply, "d'empreinte, ce qui ne se lit pas a l'envers. Pour rendre l'acces")
                    console(ply, "a un joueur : coffrecodereset <n°> [nouveau code]")
                end
                console(ply, "")

                trace(ply, dbId, "CODE_CHECK", "consultation de l'etat du code")
                msg(ply, "[Coffres] Etat du code dans ta console.")
            end

            withJournalColumn(function(colJournal)
                if not colJournal then
                    -- Echec ferme : on ne construit AUCUNE requete sur un nom de
                    -- colonne devine. Une erreur SQL ici ne rendrait pas « zero
                    -- essai », elle ne rendrait rien du tout, en silence.
                    afficher(nil, nil, "colonne d'ancrage du journal introuvable")
                    return
                end

                ArkaiaDB:ArkaiaRunQuery(string.format(
                    "SELECT COUNT(*) AS n, MAX(created_at) AS dernier FROM ark_chest_logs WHERE %s = %d AND action = 'PIN_FAIL';",
                    colJournal, dbId), function(rows, err)
                    if err then
                        -- La colonne retenue ne convient plus (migration ou
                        -- retour arriere pendant la session) : on l'oublie pour
                        -- que le prochain appel la resolve a nouveau.
                        forgetJournalColumn()
                        afficher(nil, nil, tostring(err))
                        return
                    end
                    local n = rows and rows[1] and tonumber(rows[1].n) or 0
                    local dernier = rows and rows[1] and rows[1].dernier or nil
                    afficher(n, dernier, nil)
                end)
            end)
        end)
    end)
:End()

command.new("coffrecodereset")
    :Aliases("arkcoffrecodereset", "chestcodereset")
    :SetPermission("ark_chests_code", "superadmin")
    :Help("Reinitialise le code d'un coffre. Sans code fourni, le coffre n'en a plus.")
    :AddArg("dropdown", { hint = "coffre", options = OPT_CHESTS_AIM })
    :AddArg("text", { hint = "nouveau code (4 a 8 chiffres, vide = retirer)", optional = true, default = "", secret = true })
    :OnExecute(function(ply, choix, code)
        if not dbReady(ply) then return end
        -- Le libelle porte le numero en tete ; ResolveId accepte aussi un
        -- numero tape directement, pour qui connait deja le sien.
        local dbId = ResoudreIdOuVise(ply, choix)
        if not dbId then
            if not CibleExpliquee(ply) then msg(ply, "[Coffres] Choisis un coffre dans la liste.") end
            return
        end
        code = string.Trim(tostring(code or ""))

        fetchChestPasLeSien(ply, dbId, function(r)
            if not r then msg(ply, "[Coffres] Aucun coffre n°" .. dbId .. ".") return end
            if not ArkChestsV2 then msg(ply, "[Coffres] Module indisponible.") return end

            if code == "" then
                ArkChestsV2.RemovePin(dbId)
                trace(ply, dbId, "PIN_REMOVE", "retire par le staff")
                msg(ply, "[Coffres] Le coffre #" .. dbId .. " n'a plus de code.")
                return
            end

            if not code:match("^%d+$") or #code < 4 or #code > 8 then
                msg(ply, "[Coffres] Le code doit faire 4 a 8 chiffres.")
                return
            end

            if ArkChestsV2.SetPin(dbId, code) then
                -- Le code n'apparait PAS dans la trace : il finirait dans un
                -- journal que d'autres staff peuvent lire.
                trace(ply, dbId, "PIN_SET", "reinitialise par le staff")
                msg(ply, "[Coffres] Nouveau code pose sur le coffre #" .. dbId .. ".")
            else
                msg(ply, "[Coffres] Code refuse.")
            end
        end)
    end)
:End()

-- ── Ramener un coffre perdu ────────────────────────────────────────────────
-- Un coffre "orphelin" existe en base avec son contenu, mais n'a plus de
-- position : il n'existe nulle part dans le monde, et personne ne peut y
-- acceder. La production en compte plusieurs dizaines, certains charges de
-- centaines de milliers de ryos.
--
-- On les repose UN PAR UN, la ou le staff regarde. Pas de restauration en masse :
-- les reposer tous d'un coup couvrirait la map de coffres.
command.new("coffrerestaurer")
    :Aliases("arkcoffrerestaurer", "chestrestore")
    :SetPermission("ark_chests_manage", "superadmin")
    :Help("Repose dans le monde un coffre qui n'existe plus que en base, la ou tu regardes.")
    :AddArg("dropdown", { hint = "coffre", options = OPT_CHESTS_AIM })
    :OnExecute(function(ply, choix)
        if not IsValid(ply) then msg(ply, "[Coffres] A executer en jeu.") return end
        if not dbReady(ply) then return end
        -- Le libelle porte le numero en tete ; ResolveId accepte aussi un
        -- numero tape directement, pour qui connait deja le sien.
        local dbId = ResoudreIdOuVise(ply, choix)
        if not dbId then
            if not CibleExpliquee(ply) then msg(ply, "[Coffres] Choisis un coffre dans la liste.") end
            return
        end

        fetchChest(dbId, function(r)
            if not r then msg(ply, "[Coffres] Aucun coffre n°" .. dbId .. ".") return end
            if r.spawn_id then
                msg(ply, "[Coffres] Ce coffre a deja une position. Utilise coffregoto " .. dbId .. ".")
                return
            end
            if not IsValid(ply) then return end

            local tr = ply:GetEyeTrace()
            if not tr.Hit then msg(ply, "[Coffres] Vise un sol.") return end

            -- On ne pose pas dans un solide : meme controle que la
            -- teleportation, sinon le coffre finit encastre.
            local pos = tr.HitPos + Vector(0, 0, 6)
            local hull = util.TraceHull({
                start = pos, endpos = pos,
                mins = Vector(-24, -24, 0), maxs = Vector(24, 24, 40),
                filter = ply, mask = MASK_SOLID,
            })
            if hull.StartSolid then
                msg(ply, "[Coffres] Pas la place ici — vise un endroit degage.")
                return
            end

            local ang = Angle(0, (ply:GetAngles().y + 180) % 360, 0)

            local chest = ents.Create("ark_chest")
            if not IsValid(chest) then msg(ply, "[Coffres] Creation impossible.") return end

            -- L'identite d'origine, a l'identique : c'est elle qui rebranche le
            -- coffre sur SA ligne de contenu. La changer perdrait tout.
            chest:SetPos(pos)
            chest:SetAngles(ang)
            chest:SetChestType(r.chest_type)
            chest:SetChestOwner(r.owner_identifier)
            chest:SetVaultID(r.vault_id)
            chest:SetChestName(tostring(r.meta_name or r.chest_name or "Coffre"))
            if r.min_grade and r.min_grade ~= "" then
                chest:SetChestMinGrade(r.min_grade)
            end
            chest:Spawn()

            if ArkChests then
                if ArkChests.SpawnedChests then ArkChests.SpawnedChests[chest] = true end
                if ArkChests.SaveSpawn then ArkChests.SaveSpawn(chest) end
            end

            trace(ply, dbId, "RESTORE", string.format("repose a %d %d %d",
                math.Round(pos.x), math.Round(pos.y), math.Round(pos.z)))

            -- Le coffre n'est plus  HORS MONDE  : la liste doit le dire.
            if ARK_SAM_RefreshChestOptions then ARK_SAM_RefreshChestOptions(true) end

            msg(ply, string.format("[Coffres] Coffre #%d repose (%d ryos, %d objet(s)).",
                dbId, tonumber(r.ryos) or 0, countItems(r.content)))
        end)
    end)
:End()

-- ── Ce qui traine ──────────────────────────────────────────────────────────
command.new("coffresbilan")
    :Aliases("arkcoffresbilan", "chestreport")
    :SetPermission("ark_chests_list", "admin")
    :Help("Etat de sante du parc de coffres : orphelins, valeur bloquee, empilements.")
    :OnExecute(function(ply)
        if not dbReady(ply) then return end

        -- Les deux dernieres lignes (journal) sont IDENTIQUES dans les deux
        -- moteurs : elles comptent des lignes de ark_chest_logs sans nommer sa
        -- colonne d'ancrage, que la migration renomme (M8). Rien a adapter.
        local sql

        if moteur() == MOTEUR_VAULT then
            -- ark_chests ⋈ spawns devient ark_vault ⋈ ark_vault_pose.
            --
            -- `state <> 'deleted'` partout : un coffre supprime garde sa ligne
            -- (l'id est l'ancre du retour arriere), mais le compter dans « en
            -- base » ferait grossir le parc a chaque suppression.
            --
            -- L'empilement se compte encore, malgre UNIQUE(map,x,y,z) : cette
            -- contrainte interdit le MEME point, pas deux coffres a 20 unites
            -- l'un de l'autre. La comparaison de `map` est nouvelle — la table
            -- de poses porte enfin le nom de carte, et deux coffres sur des
            -- cartes differentes ne sont evidemment pas empiles.
            sql = [[
                SELECT
                  (SELECT COUNT(*) FROM ark_vault WHERE state <> 'deleted')          AS total,
                  (SELECT COUNT(*) FROM ark_vault_pose)                              AS poses,
                  (SELECT COUNT(*) FROM ark_vault v LEFT JOIN ark_vault_pose p
                     ON p.chest_id = v.id
                    WHERE p.chest_id IS NULL AND v.state <> 'deleted')               AS orphelins,
                  (SELECT COALESCE(SUM(v.ryos),0) FROM ark_vault v LEFT JOIN ark_vault_pose p
                     ON p.chest_id = v.id
                    WHERE p.chest_id IS NULL AND v.state <> 'deleted')               AS ryos_bloques,
                  (SELECT COUNT(*) FROM ark_vault_pose a JOIN ark_vault_pose b
                     ON b.chest_id > a.chest_id AND a.map = b.map
                    AND ABS(a.pos_x-b.pos_x)<32
                    AND ABS(a.pos_y-b.pos_y)<32 AND ABS(a.pos_z-b.pos_z)<32)         AS empiles,
                  (SELECT COUNT(*) FROM ark_chest_logs WHERE action='PIN_FAIL')      AS essais_code_rates,
                  (SELECT COUNT(*) FROM ark_chest_logs)                              AS lignes_journal;
            ]]
        else
            -- Les comptes de banque sont comptes a part : sans pose par nature,
            -- ils gonfleraient les orphelins et les « ryos bloques ».
            sql = [[
                SELECT
                  (SELECT COUNT(*) FROM ark_chests c WHERE ]] .. HORS_COMPTES_BANQUE .. [[) AS total,
                  (SELECT COUNT(*) FROM ark_chest_spawns)                             AS poses,
                  (SELECT COUNT(*) FROM ark_chests c LEFT JOIN ark_chest_spawns s
                     ON s.chest_type=c.chest_type AND s.owner_identifier=c.owner_identifier
                    AND s.vault_id=c.vault_id WHERE s.spawn_id IS NULL
                    AND ]] .. HORS_COMPTES_BANQUE .. [[)                             AS orphelins,
                  (SELECT COALESCE(SUM(c.ryos),0) FROM ark_chests c LEFT JOIN ark_chest_spawns s
                     ON s.chest_type=c.chest_type AND s.owner_identifier=c.owner_identifier
                    AND s.vault_id=c.vault_id WHERE s.spawn_id IS NULL
                    AND ]] .. HORS_COMPTES_BANQUE .. [[)                             AS ryos_bloques,
                  (SELECT COUNT(*) FROM ark_chests c WHERE NOT (]] .. HORS_COMPTES_BANQUE .. [[)) AS comptes_banque,
                  (SELECT COALESCE(SUM(c.ryos),0) FROM ark_chests c
                    WHERE NOT (]] .. HORS_COMPTES_BANQUE .. [[))                      AS ryos_banque,
                  (SELECT COUNT(*) FROM ark_chest_spawns a JOIN ark_chest_spawns b
                     ON b.spawn_id > a.spawn_id AND ABS(a.pos_x-b.pos_x)<32
                    AND ABS(a.pos_y-b.pos_y)<32 AND ABS(a.pos_z-b.pos_z)<32)          AS empiles,
                  (SELECT COUNT(*) FROM ark_chest_logs WHERE action='PIN_FAIL')       AS essais_code_rates,
                  (SELECT COUNT(*) FROM ark_chest_logs)                               AS lignes_journal;
            ]]
        end

        ArkaiaDB:ArkaiaRunQuery(sql, function(rows, err)
            if err or not rows or #rows == 0 then
                msg(ply, "[Coffres] Erreur : " .. tostring(err))
                return
            end
            local r = rows[1]

            console(ply, "")
            console(ply, "=========== ETAT DU PARC DE COFFRES ===========")
            console(ply, "Coffres en base          : " .. tostring(r.total))
            console(ply, "Poses dans le monde      : " .. tostring(r.poses))
            console(ply, "Absents du monde         : " .. tostring(r.orphelins))
            console(ply, "  dont ryos inaccessibles: " .. tostring(r.ryos_bloques))
            if r.comptes_banque ~= nil then
                console(ply, "Comptes de banque        : " .. tostring(r.comptes_banque)
                    .. " (" .. tostring(r.ryos_banque) .. " ryos) — les voir : coffres banque")
            end
            console(ply, "Coffres empiles (<32 u)  : " .. tostring(r.empiles) .. " paire(s)")
            console(ply, "Essais de code rates     : " .. tostring(r.essais_code_rates))
            console(ply, "Lignes de journal        : " .. tostring(r.lignes_journal))
            console(ply, "")
            console(ply, "Les voir : coffres orphelins")
            console(ply, "")

            msg(ply, string.format("[Coffres] %s coffres, %s hors du monde (%s ryos bloques). Detail en console.",
                tostring(r.total), tostring(r.orphelins), tostring(r.ryos_bloques)))
        end)
    end)
:End()

-- ── Deplacer un coffre devant soi ──────────────────────────────────────────
-- Jusqu'ici, bouger un coffre demandait le physgun puis un lacher au bon
-- endroit — impossible a viser proprement, et impossible a distance. On amene
-- le coffre au staff plutot que l'inverse.
command.new("coffredeplacer")
    :Aliases("arkcoffredeplacer", "chestmove", "coffrebouger")
    :SetPermission("ark_chests_manage", "superadmin")
    :Help("Amene un coffre devant toi et enregistre sa nouvelle position.")
    :AddArg("dropdown", { hint = "coffre", options = OPT_CHESTS_AIM })
    :OnExecute(function(ply, choix)
        if not IsValid(ply) then
            msg(ply, "[Coffres] Commande a utiliser en jeu : la destination, c'est toi.")
            return
        end
        if not dbReady(ply) then return end

        local dbId = ResoudreIdOuVise(ply, choix)
        if not dbId then if not CibleExpliquee(ply) then msg(ply, "[Coffres] Choisis un coffre dans la liste.") end return end

        fetchChest(dbId, function(r)
            if not r then msg(ply, "[Coffres] Aucun coffre n°" .. dbId .. ".") return end
            if not IsValid(ply) then return end

            local trouvees = ArkChests and ArkChests.EntitiesFor
                and ArkChests.EntitiesFor(r.chest_type, r.owner_identifier, r.vault_id) or {}

            if #trouvees == 0 then
                msg(ply, "[Coffres] Ce coffre n'existe pas dans le monde — rien a deplacer.")
                msg(ply, "[Coffres] Pour le faire apparaitre : coffrerestaurer.")
                return
            end

            -- Devant le joueur, a plat : on ignore l'inclinaison du regard, sinon
            -- viser le sol collerait le coffre dans ses pieds et viser le ciel
            -- l'enverrait en l'air.
            local avant = ply:GetAimVector()
            avant.z = 0
            if avant:LengthSqr() < 0.01 then avant = ply:GetForward() end
            avant:Normalize()

            local vise = ply:GetPos() + avant * 70

            -- Poser AU SOL : on part au-dessus du point vise et on descend. Sans
            -- ca, un coffre lache sur une pente ou une marche reste en l'air.
            local sol = util.TraceLine({
                start  = vise + Vector(0, 0, 40),
                endpos = vise - Vector(0, 0, 300),
                filter = { ply, unpack(trouvees) },
                mask   = MASK_SOLID_BRUSHONLY,
            })
            local dest = sol.Hit and (sol.HitPos + Vector(0, 0, 2)) or vise

            -- Refuser un emplacement dans un mur plutot que d'y enfermer le
            -- coffre : un coffre dans le decor n'est plus ouvrable.
            local place = util.TraceHull({
                start = dest, endpos = dest,
                mins = Vector(-18, -18, 0), maxs = Vector(18, 18, 36),
                filter = { ply, unpack(trouvees) },
                mask = MASK_SOLID,
            })
            if place.StartSolid then
                msg(ply, "[Coffres] Pas de place devant toi — recule un peu et recommence.")
                return
            end

            -- Le coffre fait face au staff.
            local versMoi = ply:GetPos() - dest
            versMoi.z = 0
            local ang = Angle(0, versMoi:Angle().y, 0)

            -- Personne ne doit avoir ce coffre ouvert pendant qu'il se deplace :
            -- l'interface resterait accrochee a une entite qui a bouge.
            if ArkChests.ForceUnlock and ArkChests.GetChestKey then
                ArkChests.ForceUnlock(ArkChests.GetChestKey(r.chest_type, r.owner_identifier, r.vault_id))
            end

            local deplaces = 0
            for _, e in ipairs(trouvees) do
                if IsValid(e) then
                    e:SetPos(dest)
                    e:SetAngles(ang)
                    -- Un coffre pose ne doit pas repartir en glissant.
                    local phys = e:GetPhysicsObject()
                    if IsValid(phys) then
                        phys:EnableMotion(false)
                        phys:Sleep()
                    end
                    -- SaveSpawn lit la position ACTUELLE de l'entite : il doit
                    -- donc passer apres le deplacement, pas avant.
                    if ArkChests.SaveSpawn then ArkChests.SaveSpawn(e) end
                    deplaces = deplaces + 1
                end
            end

            trace(ply, dbId, "RELOCATE", string.format("%d %d %d", math.Round(dest.x), math.Round(dest.y), math.Round(dest.z)))
            msg(ply, string.format("[Coffres] Coffre #%d amene devant toi (%d entite(s), position enregistree).",
                dbId, deplaces))
            if deplaces > 1 then
                msg(ply, "[Coffres] Ce coffre avait " .. deplaces .. " entites — elles portent la meme identite, c'est un doublon a nettoyer.")
            end
        end)
    end)
:End()

-- ── Transferer tout le contenu d'un coffre vers un autre ───────────────────
-- Le besoin type : un coffre part a la casse, ou un clan demenage. Vider a la
-- main objet par objet est long et perd des ryos en route.
command.new("coffretransferer")
    :Aliases("arkcoffretransferer", "chesttransfer", "coffrevider")
    :SetPermission("ark_chests_manage", "superadmin")
    :Help("Transfere TOUT le contenu (objets + ryos) d'un coffre vers un autre.")
    :AddArg("dropdown", { hint = "coffre SOURCE", options = OPT_CHESTS_AIM })
    :AddArg("dropdown", { hint = "coffre DESTINATION", options = OPT_CHESTS_AIM })
    :OnExecute(function(ply, choixSrc, choixDst)
        if not dbReady(ply) then return end

        local srcId, dstId = ResoudreIdOuVise(ply, choixSrc), ResoudreIdOuVise(ply, choixDst)
        if not srcId or not dstId then
            if not CibleExpliquee(ply) then msg(ply, "[Coffres] Choisis les deux coffres dans la liste.") end
            return
        end
        if srcId == dstId then
            msg(ply, "[Coffres] Source et destination sont le meme coffre.")
            return
        end
        if not v2Ready(ply) then return end

        fetchChestPasLeSien(ply, srcId, function(src)
            if not src then msg(ply, "[Coffres] Source n°" .. srcId .. " introuvable.") return end

            fetchChestPasLeSien(ply, dstId, function(dst)
                if not dst then msg(ply, "[Coffres] Destination n°" .. dstId .. " introuvable.") return end

                -- Personne ne doit avoir l'un des deux ouvert : son interface
                -- travaillerait sur un contenu qu'on est en train de reecrire, et
                -- son prochain depot ecraserait le transfert.
                if ArkChests.ForceUnlock and ArkChests.GetChestKey then
                    ArkChests.ForceUnlock(ArkChests.GetChestKey(src.chest_type, src.owner_identifier, src.vault_id))
                    ArkChests.ForceUnlock(ArkChests.GetChestKey(dst.chest_type, dst.owner_identifier, dst.vault_id))
                end

                -- On RELIT les deux depuis la base avant de toucher quoi que ce
                -- soit : la copie en memoire peut etre absente (coffre jamais
                -- ouvert depuis le demarrage) ou en retard.
                ArkChests.Load(src.chest_type, src.owner_identifier, src.vault_id, function(dSrc)
                    ArkChests.Load(dst.chest_type, dst.owner_identifier, dst.vault_id, function(dDst)
                        -- Une lecture ratee rend une table vide, sans `charge`, que Save refuse : vider la
                        -- source sur une destination non lue perdrait tout. Rien ne bouge sans les deux.
                        if not (istable(dSrc) and dSrc.charge and istable(dDst) and dDst.charge) then
                            msg(ply, "[Coffres] Un des deux coffres n'a pas pu etre lu : rien n'a ete deplace, reessaie.")
                            return
                        end

                        -- La taille de la destination decide de ce qui tient. Elle
                        -- vit dans les reglages, pas dans le contenu.
                        ArkChestsV2.LoadMeta(dstId, function(metaDst)
                            local places = math.max(1, tonumber(metaDst and metaDst.slot_count) or 24)

                            dSrc.items = dSrc.items or {}
                            dDst.items = dDst.items or {}

                            local occupes = {}
                            local dejaLa = 0
                            for slot in pairs(dDst.items) do
                                occupes[tonumber(slot)] = true
                                dejaLa = dejaLa + 1
                            end

                            -- Ordre stable : on transfere par numero de case
                            -- croissant, pour que deux executions donnent le meme
                            -- resultat et qu'un transfert partiel soit previsible.
                            local aBouger = {}
                            for slot, entry in pairs(dSrc.items) do
                                aBouger[#aBouger + 1] = { slot = tonumber(slot) or 0, entry = entry }
                            end
                            table.sort(aBouger, function(a, b) return a.slot < b.slot end)

                            -- UN COFFRE N'EST JAMAIS PLEIN.
                            --
                            -- Le depot normal (ArkChest_DepositAll,
                            -- sv_chest_net.lua:343) cherche la premiere case libre
                            -- SANS borne, et la grille du menu s'etend d'elle-meme
                            -- jusqu'a « case la plus haute + 10 »
                            -- (cl_chest_menu.lua:409). Le plafond slot_count lu ici
                            -- etait donc le SEUL de tout le systeme : un joueur
                            -- pouvait remplir un coffre au-dela de sa capacite
                            -- declaree, mais un transfert staff refusait de faire
                            -- la meme chose et abandonnait des objets derriere lui.
                            -- On aligne le transfert sur le reste : il pose, point.
                            local libre, deplaces, restants = 1, 0, 0
                            for _, it in ipairs(aBouger) do
                                while occupes[libre] do libre = libre + 1 end
                                dDst.items[libre] = it.entry
                                dSrc.items[it.slot] = nil
                                occupes[libre] = true
                                deplaces = deplaces + 1
                            end

                            -- La capacite declaree suit le contenu, avec de la marge.
                            -- Elle ne COMMANDE rien (aucun chemin ne la fait
                            -- respecter), mais c'est ce que le panneau de reglages
                            -- affiche : la laisser a 24 sur un coffre qui en porte
                            -- 62 ferait mentir l'ecran au staff.
                            -- Seulement si le transfert a REELLEMENT bouge quelque
                            -- chose. Sinon on annoncait « #X agrandi » sur une
                            -- source vide, alors que l'ecart venait du contenu
                            -- deja en place a la destination : le staff lisait un
                            -- effet de son geste la ou il n'y en avait aucun.
                            if deplaces > 0 then
                                local plusHaute = 0
                                for slot in pairs(dDst.items) do
                                    local n = tonumber(slot) or 0
                                    if n > plusHaute then plusHaute = n end
                                end
                                local MARGE = 6
                                local cible = math.min(96, plusHaute + MARGE)
                                if cible > places and ArkChestsV2.SetSlotCount then
                                    ArkChestsV2.SetSlotCount(dstId, cible)
                                    msg(ply, string.format("[Coffres] #%d agrandi : %d -> %d cases.",
                                        dstId, places, cible))
                                end
                            end

                            local ryos = tonumber(dSrc.ryos) or 0
                            dDst.ryos = (tonumber(dDst.ryos) or 0) + ryos
                            dSrc.ryos = 0

                            -- AUTEUR DECLARE (contrat 7.2, defaut M8).
                            --
                            -- Sans ce 4e argument, le transfert n'etait attribue a
                            -- PERSONNE, dans les deux moteurs et pour deux raisons
                            -- differentes :
                            --   * legacy : sv_chest_v2_integration DEVINE l'auteur
                            --     en cherchant un joueur qui a le coffre OUVERT —
                            --     or on vient justement de forcer la fermeture des
                            --     deux. Sans auteur declare ni nom de systeme, il
                            --     n'ecrit aucune ligne de journal du tout ;
                            --   * vault : le shim retombe sur le libelle « Compat »
                            --     (sv_vault_compat.lua, ArkChests.Save).
                            --
                            -- POURQUOI UNE CHAINE et pas l'entite du staff : c'est
                            -- la seule forme acceptee par les DEUX moteurs. Legacy
                            -- accepte un Player ou une chaine ; le shim vault ne
                            -- prend qu'une chaine (un Player y serait inscrit tel
                            -- que tostring le rend, « Player [3][Nom] »).
                            --
                            -- LIMITE ASSUMEE : le shim fige actor.kind a 'system'.
                            -- Un veritable acteur 'staff' passerait par
                            -- ArkVault.Mutate / ArkVault.Transfer, que le contrat
                            -- reserve au panneau ark_staff — et Transfer ne porte
                            -- pas les ryos, ce transfert resterait donc en deux
                            -- transactions. L'identite du staff n'est pas perdue
                            -- pour autant : elle est dans le libelle, et trace()
                            -- juste en dessous inscrit son SteamID des deux cotes.
                            local nom = IsValid(ply) and ply:Nick() or "console"
                            -- On ne garde que de l'ASCII simple : ce libelle finit
                            -- dans une colonne utf8mb4, et une troncature au milieu
                            -- d'un caractere multi-octets donnerait une chaine
                            -- invalide — donc un INSERT de journal en erreur, qui
                            -- cote vault se produit DANS la transaction du
                            -- mouvement et la ferait echouer.
                            nom = string.gsub(nom, "[^%w %-_%.]", "")
                            nom = string.sub(nom, 1, 40)
                            if nom == "" then nom = "staff" end
                            local auteur = "SAM transfert " .. nom

                            -- 5e argument : le shim vault rend le resultat REEL de
                            -- la transaction, qui est asynchrone. Le moteur legacy
                            -- ignore cet argument (sa fonction Save en prend
                            -- quatre) : rien ne change en production.
                            local function prevenirEchec(cote, id)
                                return function(ok, err)
                                    if ok then return end
                                    local texte = string.format(
                                        "[Coffres] ATTENTION : ecriture %s (coffre #%d) REFUSEE : %s. Le transfert est INCOMPLET — relis les deux coffres avant de recommencer.",
                                        cote, id, tostring(err))
                                    if IsValid(ply) then msg(ply, texte) else print(texte) end
                                end
                            end

                            -- On ecrit la SOURCE en premier. Si la seconde
                            -- ecriture echouait, on prefere un objet perdu de vue
                            -- cote source qu'un objet duplique des deux cotes.
                            ArkChests.Save(src.chest_type, src.owner_identifier, src.vault_id,
                                auteur, prevenirEchec("source", srcId))
                            ArkChests.Save(dst.chest_type, dst.owner_identifier, dst.vault_id,
                                auteur, prevenirEchec("destination", dstId))

                            if ArkChests.SyncChest then
                                ArkChests.SyncChest(src.chest_type, src.owner_identifier, src.vault_id)
                                ArkChests.SyncChest(dst.chest_type, dst.owner_identifier, dst.vault_id)
                            end

                            -- Trace des DEUX cotes : chercher dans le journal de
                            -- l'un ou de l'autre doit raconter la meme histoire.
                            local detail = string.format("%d objet(s) + %d ryos vers #%d", deplaces, ryos, dstId)
                            trace(ply, srcId, "TRANSFER", detail)
                            trace(ply, dstId, "TRANSFER", string.format("%d objet(s) + %d ryos recus de #%d", deplaces, ryos, srcId))

                            if ARK_SAM_RefreshChestOptions then ARK_SAM_RefreshChestOptions(true) end

                            msg(ply, string.format("[Coffres] #%d -> #%d : %d objet(s) et %d ryos transferes.",
                                srcId, dstId, deplaces, ryos))
                            -- `restants` vaut desormais toujours 0 : plus rien ne
                            -- peut rester en arriere. La branche est conservee comme
                            -- filet — si une revision future reintroduisait une
                            -- borne, le staff serait prevenu au lieu de perdre des
                            -- objets en silence.
                            if restants > 0 then
                                msg(ply, string.format("[Coffres] ANOMALIE : %d objet(s) sont restes dans le #%d alors que le transfert ne borne plus rien. A signaler.",
                                    restants, srcId))
                            end
                        end)
                    end)
                end)
            end)
        end)
    end)
:End()

-- ── Reprendre des objets precis dans le sac d'un perso ─────────────────────
-- Besoin du 21/12/2026 (vol d'un coffre de clan) : rendre a un coffre ce qu'un
-- perso y a pris et garde dans son SAC. `wipeinv` vide tout ; aucun outil ne
-- retirait un objet precis.
--
-- Regles :
--   * superadmin ou console serveur, rien d'autre (la permission SAM seule ne
--     suffit pas : elle peut etre donnee a un rang plus bas par la config) ;
--   * ne CREE rien : si le sac n'a pas N exemplaires de la classe, refus sans
--     rien toucher ; chaque exemplaire garde sa table d'objet (qualite, tier,
--     donnees), seule la quantite est decoupee ;
--   * sac seulement : ni l'equipement ni l'arme en main ;
--   * `--essai` en tete du motif montre le mouvement sans rien ecrire.
--
-- Perso EN LIGNE : on agit sur son sac vivant (marque modifie, renvoye a son
-- ecran) ; sa deconnexion ecrit donc le sac deja allege, rien n'est ecrase.
-- Perso HORS LIGNE : le sac est lu en base, modifie, puis ecrit et decharge.
--
-- Le sac et le coffre sont LUS tous les deux avant la moindre ecriture ; le
-- retrait et l'ajout se font ensuite dans le meme tick. Le sac s'ecrit en
-- premier : si l'ecriture du coffre echouait, mieux vaut un objet a reposer
-- (la ligne de journal donne la liste exacte) qu'un objet double.
--
-- « --main » en tete du motif (22/12, vol du coffre Chinoike #8816 : armes
-- volees tenues EN MAIN) : prend l'arme tenue en main (colonne `main`) au lieu
-- du sac. Quantite 1, classe exacte exigee. La main ne porte que la classe
-- (une chaine), l'objet pose au coffre est donc { item, qty = 1 }. Perso en
-- ligne : la main vivante est videe et l'arme dessinee / lue par les regles
-- (ArkMainItem) suit, comme quand le joueur range son arme lui-meme
-- (sv_inventory_net.lua, deplacement depuis la main) ; sa deconnexion ecrit
-- donc la main deja vide.
ARK_SAM_REPRISE = ARK_SAM_REPRISE or {}
local REPRISE = ARK_SAM_REPRISE
local REPRISE_MAX = 500

-- Depuis la console, la reponse s'imprime : `msg` passerait par
-- sam.player.send_message, qui DIFFUSE a tout le serveur quand il n'a pas de
-- destinataire, et le motif comme le n° du perso n'ont pas a etre lus par tous.
local function dire(ply, texte)
    if IsValid(ply) then msg(ply, texte) else print(texte) end
end

--- Cases du sac a vider pour prendre `n` exemplaires de `classe`, par numero
--- de case croissant. Rend (parts, total) ; parts = nil si le sac en a moins.
function REPRISE.Parts(bag, classe, n)
    local cases = {}
    for slot, e in pairs(bag or {}) do
        -- Le sac est indexe par numero (ArkInventory.Load convertit les clefs).
        if istable(e) and e.item == classe and isnumber(slot) then cases[#cases + 1] = slot end
    end
    table.sort(cases)

    local total = 0
    for _, s in ipairs(cases) do total = total + math.max(1, math.floor(tonumber(bag[s].qty) or 1)) end
    if total < n then return nil, total end

    local parts, reste = {}, n
    for _, s in ipairs(cases) do
        if reste <= 0 then break end
        local q = math.max(1, math.floor(tonumber(bag[s].qty) or 1))
        local prise = math.min(q, reste)
        parts[#parts + 1] = { slot = s, qty = prise, total = q }
        reste = reste - prise
    end
    return parts, total
end

--- Applique les parts : retire du sac, pose au coffre (premieres cases libres).
--- Rend la liste des cases du coffre remplies.
function REPRISE.Appliquer(bag, items, parts)
    local poses = {}
    local libre = 1
    for _, p in ipairs(parts) do
        local entree = bag[p.slot]
        local copie = table.Copy(entree)
        copie.qty = p.qty
        if p.qty >= p.total then
            bag[p.slot] = nil
        else
            entree.qty = p.total - p.qty
        end
        while items[libre] and items[libre].item and items[libre].item ~= "" do libre = libre + 1 end
        items[libre] = copie
        poses[#poses + 1] = libre
    end
    return poses
end

--- Drapeaux en tete du motif, dans n'importe quel ordre : --essai, --main.
function REPRISE.Drapeaux(motif)
    motif = string.Trim(tostring(motif or ""))
    local d = {}
    while true do
        local mot = string.match(motif, "^(%-%-%a+)")
        if mot == "--essai" and not d.essai then d.essai = true
        elseif mot == "--main" and not d.main then d.main = true
        else break end
        motif = string.Trim(string.sub(motif, #mot + 1))
    end
    return d, motif
end

--- Mode main : verifie que la main tient exactement `classe`. Rend true, ou
--- false + ce que la main tient (chaine vide si rien).
function REPRISE.MainTient(inv, classe)
    local m = istable(inv) and inv.main
    if not isstring(m) or m == "" then return false, "" end
    return m == classe, m
end

--- Mode main : vide la main, pose l'arme au coffre. Rend la case du coffre.
function REPRISE.AppliquerMain(inv, items)
    local classe = inv.main
    inv.main = nil
    local libre = 1
    while items[libre] and items[libre].item and items[libre].item ~= "" do libre = libre + 1 end
    items[libre] = { item = classe, qty = 1 }
    return libre
end

local function repriseAuteur(ply)
    local nom = IsValid(ply) and ply:Nick() or "console"
    nom = string.gsub(nom, "[^%w %-_%.]", "")
    nom = string.sub(nom, 1, 40)
    if nom == "" then nom = "staff" end
    return "SAM reprise " .. nom
end

local function repriseJoueur(cid)
    local p = ArkInventory.CharToPlayer and ArkInventory.CharToPlayer[cid]
    if IsValid(p) then return p end
    for _, pl in ipairs(player.GetAll()) do
        if pl:GetNWInt("CharacterId", 0) == cid then return pl end
    end
    return nil
end

command.new("coffrereprendre")
    :Aliases("arkcoffrereprendre", "chestreclaim")
    :SetPermission("ark_chests_manage", "superadmin")
    :Help("Retire N exemplaires d'un objet du SAC d'un perso (en ligne ou non) et les pose dans un coffre. En tete du motif : « --essai » = apercu, « --main » = l'arme tenue EN MAIN (quantite 1).")
    :AddArg("number", { hint = "n° du perso", round = true, min = 1 })
    :AddArg("dropdown", { hint = "coffre DESTINATION", options = OPT_CHESTS_AIM })
    :AddArg("text", { hint = "classe de l'objet" })
    :AddArg("number", { hint = "quantite", round = true, min = 1, max = REPRISE_MAX })
    :AddArg("text", { hint = "motif (--essai = apercu, --main = arme en main)", optional = true, default = "" })
    :GetRestArgs()
    :OnExecute(function(ply, charId, choixDst, classe, quantite, motif)
        if IsValid(ply) and not ply:IsSuperAdmin() then
            dire(ply, "[Coffres] Reprise reservee au superadmin.")
            return
        end
        if not dbReady(ply) then return end
        if not (ArkInventory and ArkInventory.Get and ArkInventory.Load and ArkInventory.Save
            and ArkInventory.Unload and ArkInventory.Loaded and ArkChests and ArkChests.Load and ArkChests.Save) then
            dire(ply, "[Coffres] Inventaire ou coffres indisponibles.")
            return
        end

        local cid = math.floor(tonumber(charId) or 0)
        quantite = math.floor(tonumber(quantite) or 0)
        classe = string.Trim(tostring(classe or ""))
        local drapeaux
        drapeaux, motif = REPRISE.Drapeaux(motif)
        local essai, modeMain = drapeaux.essai == true, drapeaux.main == true

        if cid <= 0 then dire(ply, "[Coffres] N° de perso invalide.") return end
        if quantite < 1 or quantite > REPRISE_MAX then dire(ply, "[Coffres] Quantite entre 1 et " .. REPRISE_MAX .. ".") return end
        if modeMain and quantite ~= 1 then dire(ply, "[Coffres] --main : la main ne tient qu'une arme, quantite 1.") return end
        if classe == "" or #classe > 100 or not string.match(classe, "^[%w_%-%.]+$") then
            dire(ply, "[Coffres] Classe d'objet invalide.")
            return
        end
        if not essai then
            if #motif < 10 then dire(ply, "[Coffres] Motif obligatoire (10 caracteres au moins).") return end
            if ARK_STAFF_SV and ARK_STAFF_SV.ValidateMotif then
                local ok
                -- Depuis la console, SAM passe un `ply` non nil mais invalide, que
                -- ValidateMotif refuse : la console se presente donc comme nil.
                motif, ok = ARK_STAFF_SV.ValidateMotif(IsValid(ply) and ply or nil,
                    modeMain and "reprendre une arme tenue en main" or "reprendre des objets dans un sac", motif, 10)
                if not ok then dire(ply, "[Coffres] Motif invalide.") return end
            end
        end

        local dstId = ResoudreIdOuVise(ply, choixDst)
        if not dstId then
            if not CibleExpliquee(ply) then dire(ply, "[Coffres] Choisis le coffre de destination.") end
            return
        end

        ArkaiaDB:ArkaiaRunQuery(string.format(
            "SELECT ark_char_id FROM ark_characters WHERE ark_char_id = %d LIMIT 1;", cid), function(rows, err)
            if err or not istable(rows) or not rows[1] then
                dire(ply, "[Coffres] Perso #" .. cid .. " introuvable en base.")
                return
            end

            fetchChest(dstId, function(dst)
                if not dst or not dst.vault_id then dire(ply, "[Coffres] Coffre n°" .. dstId .. " introuvable.") return end

                -- 1. Le sac : vivant s'il est en memoire, sinon lu en base.
                local function avecSac(cb)
                    if ArkInventory.Loaded[cid] and ArkInventory.Get(cid) then return cb(false) end
                    ArkInventory.Load(cid, function() cb(true) end)
                end

                avecSac(function(chargeIci)
                    local function relacher()
                        -- On ne decharge que ce qu'on a charge, et jamais le sac
                        -- d'un perso qui s'est connecte entre-temps.
                        if chargeIci and not IsValid(repriseJoueur(cid)) then ArkInventory.Unload(cid) end
                    end

                    if not ArkInventory.Loaded[cid] or not ArkInventory.Get(cid) then
                        dire(ply, "[Coffres] Sac du perso #" .. cid .. " illisible : rien n'a bouge.")
                        return
                    end
                    if not essai and ArkInventory.SaveHeld and ArkInventory.SaveHeld(cid) then
                        relacher()
                        dire(ply, "[Coffres] Un echange est en cours sur ce sac : reessaie dans quelques secondes.")
                        return
                    end

                    -- 2. Le coffre, lu avant toute ecriture.
                    if not essai and ArkChests.ForceUnlock and ArkChests.GetChestKey then
                        ArkChests.ForceUnlock(ArkChests.GetChestKey(dst.chest_type, dst.owner_identifier, dst.vault_id))
                    end
                    ArkChests.Load(dst.chest_type, dst.owner_identifier, dst.vault_id, function(d)
                        if not (istable(d) and d.charge) then
                            relacher()
                            dire(ply, "[Coffres] Coffre n°" .. dstId .. " illisible : rien n'a bouge.")
                            return
                        end

                        -- 3. Tout se decide ici, sur l'etat du moment.
                        local inv = ArkInventory.Get(cid)
                        if not (istable(inv) and ArkInventory.Loaded[cid]) then
                            dire(ply, "[Coffres] Sac du perso #" .. cid .. " decharge entre-temps : rien n'a bouge.")
                            return
                        end
                        inv.bag = inv.bag or {}
                        local parts, total, tient
                        if modeMain then
                            local bon
                            bon, tient = REPRISE.MainTient(inv, classe)
                            if not bon then
                                relacher()
                                dire(ply, string.format("[Coffres] Refus : la main du perso #%d tient %s, pas %s. Rien n'a bouge.",
                                    cid, tient == "" and "rien" or tient, classe))
                                return
                            end
                        else
                            parts, total = REPRISE.Parts(inv.bag, classe, quantite)
                        end
                        if not modeMain and not parts then
                            relacher()
                            dire(ply, string.format("[Coffres] Refus : le sac du perso #%d a %d x %s, pas %d. Rien n'a bouge.",
                                cid, total or 0, classe, quantite))
                            return
                        end

                        local detail
                        if modeMain then
                            detail = string.format("REPRISE %s x1 de la MAIN du perso #%d vers #%d — %s", classe, cid, dstId, motif)
                        else
                            local cases = {}
                            for _, p in ipairs(parts) do cases[#cases + 1] = string.format("case %s x%d", tostring(p.slot), p.qty) end
                            detail = string.format("REPRISE %s x%d du sac du perso #%d (%s) vers #%d — %s",
                                classe, quantite, cid, table.concat(cases, ", "), dstId, motif)
                        end

                        if essai then
                            relacher()
                            dire(ply, "[Coffres] ESSAI, rien d'ecrit : " .. detail
                                .. (modeMain and " (la main tient bien cette arme)" or string.format(" (le sac en a %d)", total)))
                            return
                        end

                        d.items = d.items or {}
                        local poses
                        local cibleMain = modeMain and repriseJoueur(cid) or nil
                        if modeMain and IsValid(cibleMain) then
                            -- Lame SORTIE (mode kenjutsu) : la vraie arme lui a ete
                            -- donnee, et ARK_ExitKenjutsu retrouve laquelle retirer en
                            -- relisant inv.main. Sortie AVANT de vider la main, sinon
                            -- il garde la lame et plus rien ne la lui reprend (Audit,
                            -- 22/12). Refus seulement si un lancer Fuma est en vol.
                            if ARK_ExitKenjutsu and ARK_ExitKenjutsu(cibleMain) == false then
                                relacher()
                                dire(ply, "[Coffres] Refus : sa lame est en plein lancer, reessayer dans quelques secondes. Rien n'a bouge.")
                                return
                            end
                        end
                        if modeMain then
                            poses = { REPRISE.AppliquerMain(inv, d.items) }
                            -- Filet : la lame de cette arme ne reste pas en main.
                            local cfgMain = ArkItemConfig and ArkItemConfig[classe]
                            local sw = cfgMain and cfgMain.swordSWEP
                            if sw and IsValid(cibleMain) and cibleMain:HasWeapon(sw) then cibleMain:StripWeapon(sw) end
                        else
                            poses = REPRISE.Appliquer(inv.bag, d.items, parts)
                        end

                        -- Sac (et main) d'abord.
                        ArkInventory.Dirty[cid] = true
                        local cible = repriseJoueur(cid)
                        if IsValid(cible) then
                            if modeMain then
                                -- Comme un rangement par le joueur : arme dessinee et lue
                                -- par les regles (ArkMainItem), ecran complet, stats de lame.
                                if ArkInventory.ApplyVisualState then ArkInventory.ApplyVisualState(cible, inv)
                                else cible:SetNWString("ArkMainItem", "") end
                                if ArkInventory.SendFullInventory then ArkInventory.SendFullInventory(cible, cid)
                                elseif ArkInventory.SendBagUpdate then ArkInventory.SendBagUpdate(cible, cid) end
                                hook.Run("ArkInventory_OnEquipUpdated", cible, inv.equipment or {})
                            elseif ArkInventory.SendBagUpdate then
                                ArkInventory.SendBagUpdate(cible, cid)
                            end
                            if ArkInventory.UpdateWeightSpeed then ArkInventory.UpdateWeightSpeed(cible, cid) end
                            ArkInventory.Save(cid, true)
                        elseif chargeIci then
                            ArkInventory.Unload(cid)   -- ecrit le sac (Dirty + Loaded) puis libere la memoire
                        else
                            ArkInventory.Save(cid, true)
                        end

                        -- Coffre ensuite.
                        ArkChests.Save(dst.chest_type, dst.owner_identifier, dst.vault_id, repriseAuteur(ply), function(ok, e)
                            if ok then return end
                            local texte = string.format("[Coffres] ATTENTION : ecriture du coffre #%d REFUSEE (%s). A reposer a la main : %s",
                                dstId, tostring(e), detail)
                            if IsValid(ply) then dire(ply, texte) end
                            print(texte)
                        end)
                        if ArkChests.SyncChest then ArkChests.SyncChest(dst.chest_type, dst.owner_identifier, dst.vault_id) end

                        -- Taille affichee au panneau : suit le contenu, comme
                        -- apres un transfert staff (elle ne borne rien).
                        if ArkChestsV2 and ArkChestsV2.LoadMeta and ArkChestsV2.SetSlotCount then
                            local plusHaute = 0
                            for slot in pairs(d.items) do
                                local n = tonumber(slot) or 0
                                if n > plusHaute then plusHaute = n end
                            end
                            ArkChestsV2.LoadMeta(dstId, function(meta)
                                local places = math.max(1, tonumber(meta and meta.slot_count) or 24)
                                local cible = math.min(96, plusHaute + 6)
                                if cible > places then ArkChestsV2.SetSlotCount(dstId, cible) end
                            end)
                        end

                        trace(ply, dstId, "REPRISE", detail .. " | cases du coffre " .. table.concat(poses, ","))
                        dire(ply, string.format("[Coffres] %d x %s repris %sau perso #%d et poses dans le coffre #%d.",
                            quantite, classe, modeMain and "(arme en main) " or "", cid, dstId))
                    end)
                end)
            end)
        end)
    end)
:End()

-- ── Nommer un gerant ───────────────────────────────────────────────────────
-- L'acces ne depend plus du clan (cf. HasNativeAccess) : sans cette commande,
-- un coffre commun n'aurait litteralement PERSONNE pour le gerer en dehors du
-- staff, puisque la gestion exige le drapeau MANAGE dans la liste des membres.
command.new("coffregerant")
    :Aliases("arkcoffregerant", "chestmanager", "coffrechef")
    :SetPermission("ark_chests_manage", "superadmin")
    :Help("Nomme ou revoque le gerant d'un coffre (il peut alors tout faire dessus).")
    :AddArg("dropdown", { hint = "coffre", options = OPT_CHESTS_AIM })
    :AddArg("player", { single_target = true })
    :AddArg("dropdown", { hint = "etat", options = { "nommer", "revoquer" } })
    :OnExecute(function(ply, choix, cibles, etat)
        if not dbReady(ply) then return end

        if not v2Ready(ply) then return end

        local dbId = ResoudreIdOuVise(ply, choix)
        if not dbId then if not CibleExpliquee(ply) then msg(ply, "[Coffres] Choisis un coffre dans la liste.") end return end

        local cible = cibles and cibles[1]
        if not IsValid(cible) then msg(ply, "[Coffres] Joueur introuvable.") return end

        local charId = tonumber(cible.ark_char_id)
        if not charId then
            msg(ply, "[Coffres] Ce joueur n'a aucun personnage charge — il doit en selectionner un.")
            return
        end

        local nom = cible:GetNWString("CharacterName", cible:Nick())

        if etat == "revoquer" then
            ArkChestsV2.RemoveMember(dbId, charId)
            trace(ply, dbId, "MEMBER_CLEAR", "gerant revoque : " .. nom .. " (char " .. charId .. ")")
            msg(ply, string.format("[Coffres] %s n'est plus gerant du coffre #%d.", nom, dbId))
            return
        end

        -- Un staff ne se nomme pas gerant lui-meme, ni l'un de ses autres
        -- personnages : seuls le superadmin et la console le peuvent. Lu a
        -- l'execution, jamais au chargement (ordre des modules SAM) ; absent,
        -- on refuse au staff ordinaire.
        local pasPourSoi = ARK_SAM_PLAYER and ARK_SAM_PLAYER.PasPourSoi
        if not pasPourSoi then
            if IsValid(ply) and not ply:IsSuperAdmin() then
                msg(ply, "[Coffres] Controle indisponible, demande a un autre membre du staff.")
                return
            end
            pasPourSoi = function(_, _, suite) suite(true) end
        end

        pasPourSoi(ply, charId, function(autorise, why)
            if not autorise then msg(ply, "[Coffres] " .. tostring(why)) return end

            -- CO_MANAGER = usage complet + gestion. C'est bien « il peut tout
            -- faire » : ouvrir, deposer, retirer, les ryos, et regler le coffre.
            ArkChestsV2.SetMemberPerms(dbId, charId, ArkChestsV2.Perms.CO_MANAGER,
                "gerant nomme par " .. (IsValid(ply) and ply:Nick() or "console"),
                IsValid(ply) and tonumber(ply.ark_char_id) or nil)

            trace(ply, dbId, "MEMBER_SET", "gerant : " .. nom .. " (char " .. charId .. ")")
            msg(ply, string.format("[Coffres] %s est gerant du coffre #%d — il peut tout y faire.", nom, dbId))
            if IsValid(cible) and cible ~= ply then
                cible:ChatPrint("Tu es desormais gerant d'un coffre.")
            end
        end)
    end)
:End()

-- ── Supprimer un coffre ────────────────────────────────────────────────────
-- Il n'existait AUCUN moyen de supprimer un coffre en dehors du panneau staff.
--
-- Trois modes, parce qu'une suppression ne se rattrape pas d'un clic :
--   verifier  (defaut) ne touche a rien, dit exactement ce qui partirait ;
--   supprimer REFUSE si le coffre contient quoi que ce soit ;
--   forcer    supprime malgre le contenu.
--
-- Ce que DeleteChest garantit, et qu'il faut savoir avant de s'inquieter :
-- une sauvegarde est prise AVANT la purge, le journal et les snapshots sont
-- conserves, et la ligne de contenu est VIDEE plutot que supprimee — cela
-- preserve le chest_db_id, qui est la seule ancre du retour arriere.
command.new("coffresupprimer")
    :Aliases("arkcoffresupprimer", "chestdelete", "coffredelete")
    :SetPermission("ark_chests_delete", "superadmin")
    :Help("Supprime un coffre. Par defaut ne fait que verifier ; refuse un coffre non vide sauf en mode forcer.")
    :AddArg("dropdown", { hint = "coffre", options = OPT_CHESTS_AIM })
    :AddArg("dropdown", { hint = "mode", options = { "verifier", "supprimer", "forcer" } })
    :OnExecute(function(ply, choix, mode)
        if not dbReady(ply) then return end
        mode = string.lower(string.Trim(tostring(mode or "verifier")))

        ResoudreCoffre(ply, choix, function(r)
            if not r then return end

            local dbId   = tonumber(r.chest_db_id)
            local ryos   = tonumber(r.ryos) or 0
            local objets = countItems(r.content)
            local nom    = tostring(r.meta_name or r.chest_name or "(sans nom)")
            local vide   = (ryos == 0 and objets == 0)

            local entites = ArkChests and ArkChests.EntitiesFor
                and #ArkChests.EntitiesFor(r.chest_type, r.owner_identifier, r.vault_id) or 0

            -- Etat des lieux, affiche dans les TROIS modes : on ne supprime
            -- jamais sans avoir dit ce qu'on supprime.
            console(ply, "")
            console(ply, "=========== SUPPRESSION — COFFRE #" .. tostring(dbId) .. " ===========")
            console(ply, "Nom          : " .. nom)
            console(ply, "Identite     : " .. tostring(r.chest_type) .. " / " .. tostring(r.owner_identifier)
                                            .. " / " .. tostring(r.vault_id))
            console(ply, "Contenu      : " .. objets .. " objet(s), " .. ryos .. " ryos")
            console(ply, "Entites      : " .. entites .. " dans le monde")
            console(ply, "Code pose    : " .. ((tonumber(r.a_un_code) == 1) and "oui" or "non"))
            console(ply, "Conserve     : journal, snapshots, et le numero #" .. tostring(dbId)
                                          .. " (ancre du retour arriere)")
            console(ply, "")

            if mode == "verifier" then
                msg(ply, string.format("[Coffres] #%s « %s » : %d objet(s), %d ryos, %d entite(s). Rien supprime — detail en console.",
                    tostring(dbId), nom, objets, ryos, entites))
                msg(ply, "[Coffres] Pour supprimer : relance en mode « supprimer »"
                    .. (vide and "." or ", ou « forcer » puisqu'il n'est pas vide."))
                return
            end

            if not vide and mode ~= "forcer" then
                msg(ply, string.format("[Coffres] REFUS : #%s contient %d objet(s) et %d ryos.",
                    tostring(dbId), objets, ryos))
                msg(ply, "[Coffres] Vide-le d'abord (coffretransferer), ou relance en mode « forcer ».")
                return
            end

            if not (ArkChests and ArkChests.DeleteChest) then
                msg(ply, "[Coffres] Fonction de suppression indisponible.")
                return
            end

            -- La trace part AVANT : si la suppression casse en route, on veut
            -- quand meme savoir qui l'a demandee et sur quoi.
            trace(ply, dbId, "DELETE", string.format("%s — %d objet(s), %d ryos, mode %s",
                nom, objets, ryos, mode))

            ArkChests.DeleteChest({
                cType  = r.chest_type,
                cOwner = r.owner_identifier,
                vID    = r.vault_id,
                by     = ply,
                reason = "SAM coffresupprimer (" .. mode .. ") par "
                       .. (IsValid(ply) and ply:Nick() or "console"),
            }, function(ok, rapport)
                if not ok then
                    msg(ply, "[Coffres] Echec : " .. tostring(rapport))
                    return
                end

                if ARK_SAM_RefreshChestOptions then ARK_SAM_RefreshChestOptions(true) end

                msg(ply, string.format("[Coffres] Coffre #%s « %s » supprime (%s entite(s) retiree(s)).",
                    tostring(dbId), nom,
                    tostring(istable(rapport) and rapport.entities or entites)))
                if not vide then
                    msg(ply, string.format("[Coffres] Il contenait %d objet(s) et %d ryos — recuperables via le journal du coffre #%s.",
                        objets, ryos, tostring(dbId)))
                end
            end)
        end)
    end)
:End()

-- ── Inspecter le contenu d'un coffre, SANS l'ouvrir ────────────────────────
-- Diagnostiquer un coffre demandait jusqu'ici soit d'en connaitre le code, soit
-- de le reinitialiser — ce qui MODIFIE l'etat qu'on essaie justement d'observer,
-- et fait perdre son code au proprietaire.
--
-- Cette commande lit la base et n'ecrit rien : ni ouverture, ni session, ni
-- changement de code. Elle repond a « qu'y a-t-il vraiment dedans » sans rien
-- deranger, ce qui est exactement ce qu'il faut pour chasser un contenu qui
-- disparait ou une statistique fausse.
--
-- Elle est volontairement plus utile qu'un contournement de code : elle montre
-- aussi le journal recent et l'ecart entre ce que dit la base et ce que porte
-- l'entite en jeu — deux choses qu'ouvrir le coffre ne montrerait pas.
command.new("coffrecontenu")
    :Aliases("arkcoffrecontenu", "chestdump", "coffreinspect")
    :SetPermission("ark_chests_list", "admin")
    :Help("Affiche le contenu reel d'un coffre en LECTURE SEULE, sans l'ouvrir ni toucher a son code.")
    :AddArg("dropdown", { hint = "coffre", options = OPT_CHESTS_AIM })
    :OnExecute(function(ply, choix)
        if not dbReady(ply) then return end

        ResoudreCoffre(ply, choix, function(r)
            if not r then return end
            local dbId = tonumber(r.chest_db_id)

            console(ply, "")
            console(ply, "=========== CONTENU DU COFFRE #" .. tostring(dbId) .. " ===========")
            console(ply, "Nom        : " .. tostring(r.meta_name or r.chest_name or "(sans nom)"))
            console(ply, "Identite   : " .. tostring(r.chest_type) .. " / " .. tostring(r.owner_identifier)
                                          .. " / " .. tostring(r.vault_id))
            console(ply, "Ryos       : " .. tostring(tonumber(r.ryos) or 0))
            console(ply, "Code pose  : " .. ((tonumber(r.a_un_code) == 1) and "oui" or "non")
                                          .. "   (non consulte, non modifie)")
            console(ply, "Modifie le : " .. tostring(r.updated_at))
            console(ply, "")

            -- Le contenu brut, case par case. C'est LA donnee qu'on cherche
            -- quand un joueur dit « mes objets ont disparu ».
            local ok, contenu = pcall(util.JSONToTable, r.content or "{}")
            if not ok or not istable(contenu) then
                console(ply, "CONTENU ILLISIBLE — le JSON stocke est corrompu.")
                console(ply, "brut : " .. string.sub(tostring(r.content or ""), 1, 400))
            else
                local cases = {}
                for slot in pairs(contenu) do cases[#cases + 1] = tonumber(slot) or slot end
                table.sort(cases, function(a, b) return tostring(a) < tostring(b) end)

                console(ply, string.format("%d case(s) occupee(s) :", #cases))
                for _, slot in ipairs(cases) do
                    local e = contenu[tostring(slot)] or contenu[slot]
                    if istable(e) then
                        console(ply, string.format("  case %-4s  %-40s x%s",
                            tostring(slot), tostring(e.item or e.id or "?"), tostring(e.qty or e.amount or 1)))
                    else
                        console(ply, string.format("  case %-4s  (entree non standard : %s)", tostring(slot), type(e)))
                    end
                end
            end

            -- Ecart base / monde : une entite qui n'existe pas, ou plusieurs qui
            -- portent la meme identite, expliquent a elles seules la moitie des
            -- symptomes constates.
            local entites = (ArkChests and ArkChests.EntitiesFor)
                and ArkChests.EntitiesFor(r.chest_type, r.owner_identifier, r.vault_id) or {}
            console(ply, "")
            console(ply, "Entites portant cette identite dans le monde : " .. #entites
                .. (#entites == 0 and "   <-- HORS MONDE" or (#entites > 1 and "   <-- DOUBLON" or "")))

            -- La colonne d'ancrage du journal change de nom a la bascule
            -- (chest_db_id -> chest_id) : on la resout au lieu de la supposer.
            withJournalColumn(function(colJournal)
                if not colJournal then
                    -- Refus, pas de repli au hasard : une requete sur la
                    -- mauvaise colonne ne rend pas « aucune ligne », elle rend
                    -- une erreur SQL que personne ne voit passer.
                    console(ply, "")
                    console(ply, "--- 15 dernieres lignes du journal ---")
                    console(ply, "  JOURNAL ILLISIBLE : ark_chest_logs n'expose ni `chest_id` ni `chest_db_id`,")
                    console(ply, "  ou information_schema est inaccessible. Le contenu ci-dessus reste valable.")
                    console(ply, "")
                    msg(ply, "[Coffres] Contenu du coffre #" .. tostring(dbId) .. " dans ta console (journal non lu, rien n'a ete modifie).")
                    return
                end

                ArkaiaDB:ArkaiaRunQuery(string.format(
                    "SELECT action, char_name, item_id, qty, ryos_delta, created_at FROM ark_chest_logs WHERE %s = %d ORDER BY created_at DESC LIMIT 15;",
                    colJournal, dbId), function(rows, err)
                    console(ply, "")
                    console(ply, "--- 15 dernieres lignes du journal ---")
                    if err then
                        -- La colonne retenue ne convient plus (migration ou
                        -- retour arriere pendant la session) : on l'oublie pour
                        -- que le prochain appel la resolve a nouveau.
                        forgetJournalColumn()
                        console(ply, "  ERREUR DE LECTURE DU JOURNAL : " .. tostring(err))
                    elseif not rows or #rows == 0 then
                        console(ply, "  (aucune : ce coffre n'a jamais servi)")
                    else
                        for _, l in ipairs(rows) do
                            console(ply, string.format("  %s  %-14s %-18s %s%s",
                                tostring(l.created_at), tostring(l.action),
                                tostring(l.char_name or "(systeme)"),
                                l.item_id and (tostring(l.item_id) .. " x" .. tostring(l.qty or 1)) or "",
                                l.ryos_delta and (" " .. tostring(l.ryos_delta) .. " ryos") or ""))
                        end
                    end
                    console(ply, "")
                    msg(ply, "[Coffres] Contenu du coffre #" .. tostring(dbId) .. " dans ta console (rien n'a ete modifie).")
                end)
            end)
        end)
    end)
:End()

-- ── Guichet de banque ──────────────────────────────────────────────────────
--
-- Un coffre de type « banque » ouvre a chacun SON compte, le meme derriere tous
-- les guichets (ark_inventory, sv_chest_core.lua). On en pose un comme un coffre
-- ordinaire, depuis le menu, puis on le vise avec cette commande.
--
-- Un coffre qui contient deja quelque chose est refuse : Reconfigure ferait
-- suivre son contenu sous l'identite du guichet, que personne n'ouvre jamais
-- (chacun n'y voit que son compte). Il faut le vider, ou poser un coffre neuf.
-- Retour a un coffre ordinaire : ark_chest_setup world public.
command.new("coffrebanque")
    :Aliases("arkcoffrebanque", "chestbank")
    :SetPermission("ark_chests_manage", "superadmin")
    :Help("Fait du coffre vise un guichet de banque : chacun y ouvre son propre compte (un par personnage).")
    :AddArg("text", { hint = "nom affiche (optionnel)", optional = true, default = "Banque" })
    :OnExecute(function(ply, nom)
        if not dbReady(ply) then return end
        if not IsValid(ply) then msg(ply, "[Coffres] A executer en jeu, en visant un coffre.") return end
        if not (ArkChests and ArkChests.EstBanque and ArkChests.Reconfigure and ArkChests.Load) then
            msg(ply, "[Coffres] La banque n'existe pas dans ce moteur de coffres.")
            return
        end

        local ent = ply:GetEyeTrace().Entity
        if not IsValid(ent) or ent:GetClass() ~= "ark_chest" then
            msg(ply, "[Coffres] Vise un coffre (pose-en un depuis le menu).")
            return
        end
        if ArkChests.EstBanque(ent) then
            msg(ply, "[Coffres] Ce coffre est deja un guichet de banque.")
            return
        end

        nom = string.Trim(tostring(nom or ""))
        if nom == "" then nom = "Banque" end
        nom = string.Left(nom, 32)

        local cType, cOwner, vID = ent:GetChestType(), ent:GetChestOwner(), ent:GetVaultID()
        ArkChests.Load(cType, cOwner, vID, function(data)
            if not IsValid(ent) or not IsValid(ply) then return end
            -- Lecture ratee : le coffre paraitrait vide et deviendrait un guichet par-dessus son contenu.
            if not (istable(data) and data.charge) then
                msg(ply, "[Coffres] Contenu du coffre illisible pour l'instant : rien n'a change, reessaie.")
                return
            end
            local objets = 0
            for _ in pairs((data and data.items) or {}) do objets = objets + 1 end
            local ryos = tonumber(data and data.ryos) or 0
            if objets > 0 or ryos > 0 then
                msg(ply, string.format("[Coffres] Ce coffre contient %d objet(s) et %d ryos : vide-le d'abord, ou pose un coffre neuf.",
                    objets, ryos))
                return
            end

            ArkChests.Reconfigure(ent, ArkChests.TYPE_BANQUE, "public", nil, nom)
            if ARK_SAM_RefreshChestOptions then ARK_SAM_RefreshChestOptions(true) end
            msg(ply, string.format("[Coffres] Guichet « %s » pose : chacun y ouvre son compte personnel (%d cases, reglable au panel).",
                nom, ArkChests.CasesBanque and ArkChests.CasesBanque() or 0))
        end)
    end)
:End()

print("[ARK] Module SAM coffres charge.")

