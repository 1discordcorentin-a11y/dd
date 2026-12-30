-- oink.industries
-- lua source: addons/ark_flag_capture/lua/sam/modules/ark_sam_flags.lua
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

-- Module SAM « Drapeaux » : capture / reset / generation / statut, avec la LISTE des
-- drapeaux de la map en dropdown. Remplace les anciennes concommands ark_flag_*.
-- L'execution reste 100% serveur-autoritaire (helpers ARK_FLAG_Admin* de
-- sv_flag_economy.lua) ; ce fichier ne fait que router le menu SAM vers ces helpers.
-- ───────────────────────────────────────────────────────────────

if SAM_LOADED then return end

local sam, command = sam, sam.command

local FACTIONS  = { "Konoha", "Kiri" }
local ALL_LABEL = "Tous les drapeaux"

local function flagPoints()
    if ARK_COORDS and ARK_COORDS.FlagPoints then
        return ARK_COORDS.FlagPoints[game.GetMap()] or {}
    end
    return {}
end

-- Construit le mapping label unique -> flagId. Deterministe (tri par id) => identique
-- cote client (rendu du menu) et serveur (execution), donc le label choisi resout au
-- bon id. Les doublons de nom sont desambigues par « (#id) ».
local function buildLabelMap()
    local pts = flagPoints()
    local ids = {}
    for id in pairs(pts) do ids[#ids + 1] = id end
    table.sort(ids, function(a, b) return tostring(a) < tostring(b) end)

    local map, labels, seen = {}, {}, {}
    for _, id in ipairs(ids) do
        local pt    = pts[id]
        local base  = (pt and pt.name) or ("Drapeau " .. tostring(id))
        local label = base
        if seen[base] or map[label] then label = base .. " (#" .. tostring(id) .. ")" end
        seen[base]  = true
        map[label]  = id
        labels[#labels + 1] = label
    end
    return map, labels
end

-- Tables d'options PERSISTANTES passees a AddArg (SAM stocke la reference et lit
-- arg.options en direct au clic). Le module SAM charge AVANT sh_ark_core, donc
-- ARK_COORDS.FlagPoints est encore nil au moment du AddArg -> on ne fige rien, on
-- remplit ces tables EN PLACE une fois ARK_COORDS pret (InitPostEntity).
local OPT_FLAGS     = {}   -- flag_capturer : liste des drapeaux (sans "Tous")
local OPT_FLAGS_ALL = {}   -- flag_reset / flag_generer : "Tous" + liste
local OPT_TP        = {}   -- flag_essai_tp : coffre, trésorier, cloche + drapeaux

-- Cibles de téléportation qui ne sont pas des drapeaux.
local TP_SPECIAUX = { ["Coffre de guerre"] = "coffre", ["Mon trésorier"] = "tresorier", ["Carte des territoires"] = "cloche" }
local TP_ORDRE = { "Coffre de guerre", "Mon trésorier", "Carte des territoires" }

local function refillOptions()
    local _, labels = buildLabelMap()

    for i = #OPT_FLAGS, 1, -1     do OPT_FLAGS[i]     = nil end
    for i = #OPT_FLAGS_ALL, 1, -1 do OPT_FLAGS_ALL[i] = nil end
    for i = #OPT_TP, 1, -1        do OPT_TP[i]        = nil end

    OPT_FLAGS_ALL[1] = ALL_LABEL
    for _, l in ipairs(TP_ORDRE) do OPT_TP[#OPT_TP + 1] = l end
    for _, l in ipairs(labels) do
        OPT_FLAGS[#OPT_FLAGS + 1]         = l
        OPT_FLAGS_ALL[#OPT_FLAGS_ALL + 1] = l
        OPT_TP[#OPT_TP + 1]               = l
    end
end

local function resolveFlagId(label)
    local map = buildLabelMap()
    return map[label]
end

-- Remplissage : maintenant (si ARK_COORDS deja pret) puis a InitPostEntity (garanti pret).
refillOptions()
hook.Add("InitPostEntity", "ARK_Flag_SAM_FillOptions", refillOptions)

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    end
end

command.set_category("Drapeaux")

-- Capture instantanee ----------------------------------------------------------------
command.new("flag_capturer")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Capture instantanement un drapeau pour une faction (bypass grade/temps) : recompense + persistance + generation periodique.")
    :AddArg("dropdown", { hint = "drapeau", options = OPT_FLAGS })
    :AddArg("dropdown", { hint = "faction", options = FACTIONS })
    :OnExecute(function(ply, flagLabel, faction)
        if not SERVER then return end
        if not ARK_FLAG_AdminCapture then arkMsg(ply, "[FLAG] Systeme drapeaux indisponible.") return end
        local id = resolveFlagId(flagLabel)
        if not id then arkMsg(ply, "[FLAG] Drapeau inconnu : " .. tostring(flagLabel)) return end
        local ok, msg = ARK_FLAG_AdminCapture(id, faction)
        arkMsg(ply, "[FLAG] " .. (msg or (ok and "OK" or "Echec.")))
    end)
:End()

-- Reset (neutre) ---------------------------------------------------------------------
command.new("flag_reset")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Remet un drapeau (ou tous) a neutre : efface la propriete persistee et stoppe le farm.")
    :AddArg("dropdown", { hint = "drapeau", options = OPT_FLAGS_ALL })
    :OnExecute(function(ply, flagLabel)
        if not SERVER then return end
        if not ARK_FLAG_AdminReset then arkMsg(ply, "[FLAG] Systeme drapeaux indisponible.") return end
        local id
        if flagLabel ~= ALL_LABEL then
            id = resolveFlagId(flagLabel)
            if not id then arkMsg(ply, "[FLAG] Drapeau inconnu : " .. tostring(flagLabel)) return end
        end
        local ok, msg = ARK_FLAG_AdminReset(id)   -- id == nil => tous
        arkMsg(ply, "[FLAG] " .. (msg or (ok and "OK" or "Echec.")))
    end)
:End()

-- Forcer une generation periodique ---------------------------------------------------
command.new("flag_generer")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Force une generation periodique immediate (depot dans le coffre du Kage), un drapeau ou tous.")
    :AddArg("dropdown", { hint = "drapeau", options = OPT_FLAGS_ALL })
    :OnExecute(function(ply, flagLabel)
        if not SERVER then return end
        if not ARK_FLAG_AdminTick then arkMsg(ply, "[FLAG] Systeme drapeaux indisponible.") return end
        local id
        if flagLabel ~= ALL_LABEL then
            id = resolveFlagId(flagLabel)
            if not id then arkMsg(ply, "[FLAG] Drapeau inconnu : " .. tostring(flagLabel)) return end
        end
        local ok, msg = ARK_FLAG_AdminTick(id)   -- id == nil => tous
        arkMsg(ply, "[FLAG] " .. (msg or (ok and "OK" or "Echec.")))
    end)
:End()

-- Opérations ------------------------------------------------------------------------
command.new("flag_operation_annuler")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Annule l'opération en cours sur un drapeau (le délai réglementaire est posé).")
    :AddArg("dropdown", { hint = "drapeau", options = OPT_FLAGS })
    :OnExecute(function(ply, flagLabel)
        if not SERVER then return end
        if not (ARK_FLAGOPS and ARK_FLAGOPS.AdminAnnuler) then arkMsg(ply, "[FLAG] Operations indisponibles.") return end
        local id = resolveFlagId(flagLabel)
        if not id then arkMsg(ply, "[FLAG] Drapeau inconnu : " .. tostring(flagLabel)) return end
        local ok, msg = ARK_FLAGOPS.AdminAnnuler(id)
        arkMsg(ply, "[FLAG] " .. (msg or (ok and "OK" or "Echec.")))
    end)
:End()

command.new("flag_operation_delai")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Lève le délai entre deux tentatives sur un drapeau (ou tous).")
    :AddArg("dropdown", { hint = "drapeau", options = OPT_FLAGS_ALL })
    :OnExecute(function(ply, flagLabel)
        if not SERVER then return end
        if not (ARK_FLAGOPS and ARK_FLAGOPS.AdminLeverDelai) then arkMsg(ply, "[FLAG] Operations indisponibles.") return end
        local id
        if flagLabel ~= ALL_LABEL then
            id = resolveFlagId(flagLabel)
            if not id then arkMsg(ply, "[FLAG] Drapeau inconnu : " .. tostring(flagLabel)) return end
        end
        local ok, msg = ARK_FLAGOPS.AdminLeverDelai(id)
        arkMsg(ply, "[FLAG] " .. (msg or (ok and "OK" or "Echec.")))
    end)
:End()

-- Gel : le soir, quand un village n'a plus personne pour défendre, on fige
-- toutes les captures dans leur état jusqu'à la reprise (redémarrage compris).
command.new("flag_gel")
    :SetPermission("ark_flag_gel", "admin")
    :Help("Fige toutes les captures de drapeaux dans leur état actuel (capture libre, lancements, contestations, opérations en cours), ou les rouvre. Tient au redémarrage.")
    :AddArg("dropdown", { hint = "etat", options = { "figer", "rouvrir" } })
    :OnExecute(function(ply, choix)
        if not SERVER then return end
        if not (ARK_FLAGOPS and ARK_FLAGOPS.Geler) then arkMsg(ply, "[FLAG] Operations indisponibles.") return end
        local ok, msg = ARK_FLAGOPS.Geler(choix == "figer")
        arkMsg(ply, "[FLAG] " .. tostring(msg))
        if ok then
            print(("[FLAGOPS] gel %s par %s"):format(choix == "figer" and "pose" or "leve",
                IsValid(ply) and (ply:Nick() .. " " .. ply:SteamID()) or "la console"))
        end
    end)
:End()

command.new("flag_operations")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Liste les opérations de drapeau en cours.")
    :OnExecute(function(ply)
        if not SERVER then return end
        if not (ARK_FLAGOPS and ARK_FLAGOPS.AdminStatut) then arkMsg(ply, "[FLAG] Operations indisponibles.") return end
        local _, msg = ARK_FLAGOPS.AdminStatut()
        arkMsg(ply, "[FLAG] " .. tostring(msg))
    end)
:End()


-- Mode essai -------------------------------------------------------------------------
-- Une opération demande une escouade de 3 à 5 et un adversaire. En mode essai, un
-- membre du staff mène seul des opérations À BLANC : même chemin (cloche, carte,
-- préparation, capture, coffre, trésorier), durées courtes, escouade ignorée (le
-- verdict réel s'affiche), et rien de réel ne change : drapeau, délai, base, prime.
-- Un panneau de diagnostic s'affiche à gauche de l'écran tant que le mode est actif.
local function essai(ply, nom, ...)
    if not SERVER then return end
    local O = ARK_FLAGOPS
    if not (O and O[nom]) then arkMsg(ply, "[FLAG] Operations indisponibles.") return end
    local ok, msg = O[nom](ply, ...)
    arkMsg(ply, "[FLAG] " .. tostring(msg or (ok and "OK" or "Echec.")))
end

local function drapeau(ply, label)
    local id = resolveFlagId(label)
    if not id then arkMsg(ply, "[FLAG] Drapeau inconnu : " .. tostring(label)) end
    return id
end

command.new("flag_essai")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Active/coupe le mode essai : opérations à blanc, seul, sans effet réel, avec panneau de diagnostic.")
    :OnExecute(function(ply) essai(ply, "EssaiBasculer") end)
:End()

command.new("flag_essai_village")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Mode essai : jouer Konoha ou Kiri (contester, voler un coffre, livrer à l'autre trésorier).")
    :AddArg("dropdown", { hint = "village", options = { "Konoha", "Kiri", "Mon village" } })
    :OnExecute(function(ply, v) essai(ply, "EssaiVillage", v) end)
:End()

command.new("flag_essai_lancer")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Mode essai : lance une opération d'essai sur un drapeau, sans passer par la carte des territoires.")
    :AddArg("dropdown", { hint = "drapeau", options = OPT_FLAGS })
    :OnExecute(function(ply, label)
        local id = SERVER and drapeau(ply, label)
        if id then essai(ply, "EssaiLancer", id) end
    end)
:End()

command.new("flag_essai_contester")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Mode essai : contestation simulée de votre essai, au nom du village joué.")
    :OnExecute(function(ply) essai(ply, "EssaiContester") end)
:End()

command.new("flag_essai_sauter")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Mode essai : saute la préparation, ou finit la capture (jauge à 100 %).")
    :OnExecute(function(ply) essai(ply, "EssaiSauter") end)
:End()

command.new("flag_essai_jauge")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Mode essai : met la jauge de capture à une valeur.")
    :AddArg("number", { hint = "pourcent", round = true, min = 0, max = 100 })
    :OnExecute(function(ply, v) essai(ply, "EssaiProgression", v) end)
:End()

command.new("flag_essai_zone")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Mode essai : force le nombre d'attaquants et de défenseurs sur la zone (-1 = réel).")
    :AddArg("number", { hint = "attaquants", round = true, min = -1, max = 5 })
    :AddArg("number", { hint = "defenseurs", round = true, min = -1, max = 5 })
    :OnExecute(function(ply, a, d) essai(ply, "EssaiZone", a, d) end)
:End()

command.new("flag_essai_echec")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Mode essai : clôt votre essai sur un échec (temps écoulé, escouade éliminée ou incomplète).")
    :AddArg("dropdown", { hint = "echec", options = { "temps", "elimines", "incomplete" } })
    :OnExecute(function(ply, genre) essai(ply, "EssaiEchec", genre) end)
:End()

command.new("flag_essai_coffre")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Mode essai : pose un coffre d'essai sur un drapeau (transport et livraison, sans opération).")
    :AddArg("dropdown", { hint = "drapeau", options = OPT_FLAGS })
    :OnExecute(function(ply, label)
        local id = SERVER and drapeau(ply, label)
        if id then essai(ply, "EssaiCoffre", id) end
    end)
:End()

command.new("flag_essai_stop")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Mode essai : arrête votre essai et retire les coffres d'essai.")
    :OnExecute(function(ply) essai(ply, "EssaiStop") end)
:End()

command.new("flag_essai_tp")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Téléporte (place libre, au sol) vers un drapeau, le coffre, votre trésorier ou la carte des territoires la plus proche.")
    :AddArg("dropdown", { hint = "cible", options = OPT_TP })
    :OnExecute(function(ply, label)
        if not SERVER then return end
        local cible = TP_SPECIAUX[label] or drapeau(ply, label)
        if cible then essai(ply, "EssaiTp", cible) end
    end)
:End()

command.new("flag_essai_etat")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Affiche tout l'état des opérations, délais, coffres, cartes et trésoriers (aussi hors mode essai).")
    :OnExecute(function(ply)
        if not SERVER then return end
        local O = ARK_FLAGOPS
        if not (O and O.EssaiEtat) then arkMsg(ply, "[FLAG] Operations indisponibles.") return end
        for _, ligne in ipairs(O.EssaiEtat(ply)) do arkMsg(ply, "[FLAG] " .. ligne) end
    end)
:End()

-- Statut -----------------------------------------------------------------------------
command.new("flag_statut")
    :SetPermission("ark_flag_admin", "superadmin")
    :Help("Affiche les drapeaux possedes et l'etat de leur generation periodique.")
    :OnExecute(function(ply)
        if not SERVER then return end
        if not ARK_FLAG_AdminStatus then arkMsg(ply, "[FLAG] Systeme drapeaux indisponible.") return end
        local lines = ARK_FLAG_AdminStatus()
        if #lines == 0 then arkMsg(ply, "[FLAG] Aucun drapeau possede actuellement.") return end
        arkMsg(ply, "[FLAG] === Drapeaux possedes ===")
        for _, l in ipairs(lines) do arkMsg(ply, "  " .. l) end
    end)
:End()

