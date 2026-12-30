-- oink.industries
-- lua source: addons/ark_barriere/lua/ark_barriere/sh_barriere_config.lua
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

-- Barriere de village : constantes et helpers partages.
-- Les ZONES ne sont pas ici : elles vivent dans ARK_COORDS.BarrierZones
-- (ark_core/sh_ark_coordinates.lua), indexees par map puis par village, comme
-- ReviveZones / LawlessZones. Ajouter un village = ajouter une entree la-bas.

ARK_BARRIERE = ARK_BARRIERE or {}

-- ─── Reglages ──────────────────────────────────────────────────────────────────────
-- Detection PERIODIQUE : un balayage par seconde suffit tres largement pour franchir
-- une barriere (un joueur en course fait ~350 unites/s, la boite fait des milliers
-- d'unites de cote). Aucun hook par frame, c'est un serveur de guerre.
ARK_BARRIERE.CHECK_INTERVAL = 1.0

-- Anti-spam #1 : cooldown d'alerte par INTRUS et par VILLAGE. Un joueur qui fait des
-- allers-retours sur la frontiere ne peut declencher qu'une alerte par periode.
ARK_BARRIERE.ALERT_COOLDOWN = 120

-- Duree de conservation de l'etat d'un joueur DECONNECTE (voir sv_barriere.lua) :
-- l'etat "deja dedans" et le cooldown survivent a une deconnexion pour qu'un
-- deconnexion/reconnexion en boucle ne serve pas a repasser la porte d'alerte.
-- Doit rester > ALERT_COOLDOWN.
ARK_BARRIERE.STATE_RETENTION = 900

-- Purge des etats des joueurs partis depuis longtemps (memoire).
ARK_BARRIERE.PURGE_INTERVAL = 30

-- Grade minimum pour recevoir l'alerte (cle de ARK_GRADES_ORDERED).
-- Surchargeable par zone via zone.alert_min_grade, et surtout PAR VILLAGE depuis
-- le bureau des Kages (categorie Barriere) — voir MinGrades juste en dessous.
ARK_BARRIERE.MIN_GRADE = "jonin"

-- Grade choisi par le village lui-meme : [village] = cle de grade.
-- Rempli par le serveur (persiste), repliqué au client qui ouvre le bureau.
-- Priorite : choix du village > zone.alert_min_grade > MIN_GRADE.
ARK_BARRIERE.MinGrades = ARK_BARRIERE.MinGrades or {}

function ARK_BARRIERE.GetMinGrade(village, zone)
    local chosen = ARK_BARRIERE.MinGrades[village or ""]
    if chosen and chosen ~= "" then return chosen end
    if zone and zone.alert_min_grade then return zone.alert_min_grade end
    return ARK_BARRIERE.MIN_GRADE
end

-- Un grade propose au bureau doit exister dans ARK_GRADES_ORDERED : sinon
-- GradeAtLeast ne trouve jamais l'indice et PERSONNE ne recoit plus l'alerte.
function ARK_BARRIERE.IsValidGrade(gradeKey)
    if not gradeKey or gradeKey == "" then return false end
    for _, g in ipairs(ARK_GRADES_ORDERED or {}) do
        if g == gradeKey then return true end
    end
    return false
end

-- Notification a l'ecran (ARK_SendNotification).
ARK_BARRIERE.ALERT_TITLE_DEFAULT = "Barriere"
-- %s = label de la barriere, %s = nom du personnage intrus.
-- Le nom EST divulgue (demande des MJ) : sans lui les defenseurs recevaient des
-- alertes anonymes qu'ils ne pouvaient rattacher a personne, dans une zone de
-- plusieurs milliers d'unites.
ARK_BARRIERE.ALERT_MSG_FORMAT    = "La barriere %s signale une intrusion : %s vient de franchir la barriere."
ARK_BARRIERE.ALERT_MSG_NOLABEL   = "Intrusion signalee : %s vient de franchir la barriere."
ARK_BARRIERE.ALERT_MSG_FALLBACK  = "Un intrus vient de franchir la barriere."
ARK_BARRIERE.ALERT_TYPE          = "error"
ARK_BARRIERE.ALERT_DURATION      = 8

-- Regroupement des intrusions rapprochees.
--
-- Une escouade qui franchit la barriere ensemble produisait une alerte PAR
-- personne : autant de feuilles empilees a l'ecran, jusqu'a le recouvrir en
-- entier. Une barriere qui sonne pour un groupe doit sonner UNE fois, et
-- nommer le groupe.
ARK_BARRIERE.ALERT_GROUP_WINDOW = 4     -- secondes d'attente avant d'annoncer
ARK_BARRIERE.ALERT_NAMES_MAX    = 3     -- noms cites, le reste devient "et N autres"

ARK_BARRIERE.ALERT_MSG_GROUP         = "La barriere %s signale plusieurs intrusions : %s viennent de franchir la barriere."
ARK_BARRIERE.ALERT_MSG_GROUP_NOLABEL = "Intrusions signalees : %s viennent de franchir la barriere."

-- ─── Zones ─────────────────────────────────────────────────────────────────────────

-- Toutes les zones de la map courante : { [village] = zone }.
function ARK_BARRIERE.GetZones()
    local all = ARK_COORDS and ARK_COORDS.BarrierZones
    if not all then return {} end
    return all[game.GetMap()] or all[ARK_MAP] or {}
end

function ARK_BARRIERE.GetZone(village)
    if not village or village == "" then return nil end
    return ARK_BARRIERE.GetZones()[village]
end

-- Liste triee des villages qui possedent une barriere sur cette map. Sert de source
-- au dropdown SAM : aucune liste de villages ecrite en dur.
function ARK_BARRIERE.GetVillages()
    local list = {}
    for village in pairs(ARK_BARRIERE.GetZones()) do
        list[#list + 1] = village
    end
    table.sort(list)
    return list
end

-- Remet deux coins dans l'ordre attendu par WithinAABox (min <= max sur chaque axe).
-- Indispensable : les boites du projet ne sont pas toujours ecrites dans l'ordre, par
-- exemple "Zone Staff" dans zoneentrainement/sv_training_zones_defaults.lua a son min
-- et son max inverses en X et en Y. Une boite non normalisee est vide en SILENCE.
local function NormalizeBox(a, b)
    return Vector(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z)),
           Vector(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z))
end

-- Boite AABB effective d'une zone, calculee une fois puis mise en cache sur la zone.
-- X/Y : le rectangle brut des deux coins. Z : la tranche brute ELARGIE par les marges
-- (voir le calibrage detaille et chiffre dans sh_ark_coordinates.lua) — les coins ayant
-- ete releves depuis une camera en vol, le sol est sous la tranche d'origine.
function ARK_BARRIERE.GetBounds(zone)
    if not zone then return nil end
    if zone._boundsMin and zone._boundsMax then
        return zone._boundsMin, zone._boundsMax
    end

    local a, b = zone.corner_a, zone.corner_b
    -- Compatibilite : une zone peut aussi etre declaree en min/max direct.
    if not (a and b) then a, b = zone.min, zone.max end
    if not (a and b) then return nil end

    local min, max = NormalizeBox(a, b)
    min.z = min.z - (zone.z_margin_down or 0)
    max.z = max.z + (zone.z_margin_up or 0)

    zone._boundsMin, zone._boundsMax = min, max
    return min, max
end

-- Trous de la zone (zone.exclude) : boites AABB dans lesquelles on n'est JAMAIS
-- considere comme dans la barriere. Elles servent aux strates ETRANGERES qui tombent
-- dans le rectangle X/Y de la zone et que la seule bande Z ne peut pas separer — la
-- map etant empilee verticalement, certaines se trouvent a une altitude trop proche du
-- sol du village proprietaire pour qu'un plancher existe (demonstration chiffree dans
-- sh_ark_coordinates.lua). Normalisees et mises en cache comme les bornes principales.
function ARK_BARRIERE.GetExclusions(zone)
    if not zone then return {} end
    if zone._exclusions then return zone._exclusions end

    local out = {}
    if istable(zone.exclude) then
        for _, box in ipairs(zone.exclude) do
            if box.min and box.max then
                local min, max = NormalizeBox(box.min, box.max)
                out[#out + 1] = { name = box.name, min = min, max = max }
            end
        end
    end

    zone._exclusions = out
    return out
end

-- Dans la zone = dans la boite ET dans aucun trou.
function ARK_BARRIERE.IsInside(pos, zone)
    if not pos then return false end

    local min, max = ARK_BARRIERE.GetBounds(zone)
    if not min then return false end
    if not pos:WithinAABox(min, max) then return false end

    for _, box in ipairs(ARK_BARRIERE.GetExclusions(zone)) do
        if pos:WithinAABox(box.min, box.max) then return false end
    end

    return true
end

-- ─── Joueurs ───────────────────────────────────────────────────────────────────────

-- Village du personnage. Le champ reellement pose par le core est CharacterFaction ;
-- CharacterVillage est garde en repli au cas ou un module l'utiliserait encore.
function ARK_BARRIERE.GetVillage(ply)
    if not IsValid(ply) then return "" end
    local v = ply:GetNWString("CharacterFaction", "")
    if v == "" then v = ply:GetNWString("CharacterVillage", "") end
    return v or ""
end

-- Le grade du joueur atteint-il gradeKey (ordre de ARK_GRADES_ORDERED) ?
function ARK_BARRIERE.GradeAtLeast(ply, gradeKey)
    if not IsValid(ply) then return false end
    local ordered = ARK_GRADES_ORDERED
    if not ordered then return false end

    local grade = ply:GetNWString("CharacterGrade", "")
    if grade == "" then return false end

    local mine, needed = 0, 0
    for i, g in ipairs(ordered) do
        if g == grade then mine = i end
        if g == gradeKey then needed = i end
    end
    if mine == 0 or needed == 0 then return false end
    return mine >= needed
end

-- Un joueur de `village` est-il un intrus pour la zone de `ownerVillage` ?
-- Sans village => rien. Proprietaire => rien. Allie declare => rien.
-- Les Sannin ne declenchent aucune barriere : ce sont des figures reconnues
-- partout, leur circulation ne constitue pas une intrusion.
function ARK_BARRIERE.IsSannin(ply)
    if not IsValid(ply) then return false end
    return ply:GetNWString("CharacterGrade", "") == "sannin"
end

function ARK_BARRIERE.IsHostile(village, ownerVillage, zone)
    if not village or village == "" then return false end
    if village == ownerVillage then return false end

    local allies = zone and zone.allies
    if allies then
        for _, a in ipairs(allies) do
            if a == village then return false end
        end
    end

    return true
end

-- Message d'alerte d'une zone : "La barriere <label> signale un intrus ...".
-- `intruder` est le NOM DE PERSONNAGE de l'intrus (jamais son pseudo Steam :
-- l'alerte est un element de RP, elle nomme le shinobi, pas le compte).
-- Absent -> on retombe sur le message anonyme, jamais sur un trou dans le texte.
-- "A, B et C" / "A, B, C et 4 autres". Enumere sans jamais s'allonger sans fin.
function ARK_BARRIERE.JoinNames(names)
    local maxN = ARK_BARRIERE.ALERT_NAMES_MAX or 3
    local n    = #names

    if n == 0 then return "" end
    if n == 1 then return names[1] end

    if n <= maxN then
        return table.concat(names, ", ", 1, n - 1) .. " et " .. names[n]
    end

    local rest = n - maxN
    return table.concat(names, ", ", 1, maxN) .. " et " .. rest
        .. (rest > 1 and " autres" or " autre")
end

-- Message pour PLUSIEURS intrus arrives ensemble.
function ARK_BARRIERE.BuildGroupMessage(zone, names)
    if #names <= 1 then
        return ARK_BARRIERE.BuildMessage(zone, names[1])
    end

    if zone and zone.alert_message then return zone.alert_message end

    local who   = ARK_BARRIERE.JoinNames(names)
    local label = zone and zone.alert_label

    if label and label ~= "" then
        return string.format(ARK_BARRIERE.ALERT_MSG_GROUP, label, who)
    end
    return string.format(ARK_BARRIERE.ALERT_MSG_GROUP_NOLABEL, who)
end

function ARK_BARRIERE.BuildMessage(zone, intruder)
    if zone and zone.alert_message then return zone.alert_message end

    local label = zone and zone.alert_label

    if intruder and intruder ~= "" then
        if label and label ~= "" then
            return string.format(ARK_BARRIERE.ALERT_MSG_FORMAT, label, intruder)
        end
        return string.format(ARK_BARRIERE.ALERT_MSG_NOLABEL, intruder)
    end

    return ARK_BARRIERE.ALERT_MSG_FALLBACK
end

