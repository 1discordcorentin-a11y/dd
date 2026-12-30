-- oink.industries
-- lua source: addons/ark_convoi/lua/sam/modules/ark_sam_convoi.lua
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

-- Module SAM « Convoi » : l'outil de tracé, le lancement de l'événement, les
-- essais du staff. Tout s'exécute côté serveur (sv_convoi_moteur.lua).
--
-- Rien ne se lance tout seul : c'est le staff qui choisit l'heure du convoi.

if SAM_LOADED then return end

local sam, command = sam, sam.command

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    end
end

--- Le convoi visé : le nom tapé, ou le seul convoi sauvé si on n'a rien tapé.
local function Route(ply, nom)
    local C = ARK_CONVOI
    nom = string.Trim(tostring(nom or ""))
    if nom ~= "" then return nom end
    local noms = C.NomsRoutes and C.NomsRoutes() or {}
    if #noms == 1 then return noms[1] end
    arkMsg(ply, "[CONVOI] Précisez le convoi : " .. (#noms > 0 and table.concat(noms, ", ") or "aucun convoi sauvé") .. ".")
    return nil
end

local function Pret(ply)
    if not SERVER then return false end
    if not (ARK_CONVOI and ARK_CONVOI.Lancer) then arkMsg(ply, "[CONVOI] Système indisponible.") return false end
    return true
end

command.set_category("Convoi")

command.new("convoi_traceur")
    :SetPermission("ark_convoi_admin", "superadmin")
    :Help("Donne le traceur de convoi (clic gauche, puis marchez le chemin). Relancée, la commande le range.")
    :OnExecute(function(ply)
        if not SERVER or not IsValid(ply) then return end
        -- deuxième fois : on le range (et un enregistrement en cours s'arrête)
        if ply:HasWeapon("ark_convoi_traceur") then
            local b = ARK_CONVOI and ARK_CONVOI.Brouillons and ARK_CONVOI.Brouillons[ply]
            if b then b.enreg = false end
            ply:StripWeapon("ark_convoi_traceur")
            arkMsg(ply, "[CONVOI] Traceur rangé. Le tracé en cours est gardé tant que vous êtes connecté.")
            return
        end
        ply:Give("ark_convoi_traceur")
        ply:SelectWeapon("ark_convoi_traceur")
        arkMsg(ply, "[CONVOI] Traceur en main : clic gauche, puis marchez. Clic droit : le menu.")
    end)
:End()

command.new("convoi_lancer")
    :SetPermission("ark_convoi_admin", "superadmin")
    :Help("Lance le convoi officiel : heure du convoi (pas de NLR, pas de perte d'équipement ni de blessures) jusqu'à la fin.")
    :AddArg("text", { hint = "convoi (vide = le seul sauvé)", optional = true })
    :OnExecute(function(ply, nom)
        if not Pret(ply) then return end
        nom = Route(ply, nom)
        if not nom then return end
        local _, msg = ARK_CONVOI.Lancer(nom, ply, nil)
        arkMsg(ply, "[CONVOI] " .. tostring(msg))
    end)
:End()

command.new("convoi_essai")
    :SetPermission("ark_convoi_admin", "superadmin")
    :Help("Essai à blanc, 4 fois plus vite : vous seul comptez, pour le village choisi. Rien de réel (ni ryos, ni NLR, ni annonce aux joueurs).")
    :AddArg("dropdown", { hint = "village", options = { "Konoha", "Kiri" } })
    :AddArg("text", { hint = "convoi (vide = le seul sauvé)", optional = true })
    :OnExecute(function(ply, village, nom)
        if not Pret(ply) then return end
        nom = Route(ply, nom)
        if not nom then return end
        local _, msg = ARK_CONVOI.Lancer(nom, ply, village)
        arkMsg(ply, "[CONVOI] " .. tostring(msg))
    end)
:End()

command.new("convoi_essai_village")
    :SetPermission("ark_convoi_essai", "admin")
    :Help("Essai : compter pour l'autre village (tester le détournement à l'embranchement).")
    :AddArg("dropdown", { hint = "village", options = { "Konoha", "Kiri" } })
    :OnExecute(function(ply, village)
        if not Pret(ply) then return end
        local _, msg = ARK_CONVOI.EssaiVillage(ply, village)
        arkMsg(ply, "[CONVOI] " .. tostring(msg))
    end)
:End()

command.new("convoi_essai_rejoindre")
    :SetPermission("ark_convoi_essai", "admin")
    :Help("Rejoindre l'essai de convoi en cours, pour un village : tester à plusieurs (escorte, contestation, chutes), sans rien de réel.")
    :AddArg("dropdown", { hint = "village", options = { "Konoha", "Kiri" } })
    :OnExecute(function(ply, village)
        if not Pret(ply) then return end
        local _, msg = ARK_CONVOI.EssaiRejoindre(ply, village)
        arkMsg(ply, "[CONVOI] " .. tostring(msg))
    end)
:End()

command.new("convoi_essai_quitter")
    :SetPermission("ark_convoi_essai", "admin")
    :Help("Quitter l'essai de convoi que vous avez rejoint.")
    :OnExecute(function(ply)
        if not Pret(ply) then return end
        local _, msg = ARK_CONVOI.EssaiQuitter(ply)
        arkMsg(ply, "[CONVOI] " .. tostring(msg))
    end)
:End()

command.new("convoi_essai_sauter")
    :SetPermission("ark_convoi_admin", "superadmin")
    :Help("Essai : place le convoi à un pourcentage de la partie où il se trouve.")
    :AddArg("number", { hint = "pourcent", round = true, min = 0, max = 100 })
    :OnExecute(function(ply, pourcent)
        if not Pret(ply) then return end
        local _, msg = ARK_CONVOI.EssaiSauter(pourcent)
        arkMsg(ply, "[CONVOI] " .. tostring(msg))
    end)
:End()

command.new("convoi_essai_vitesse")
    :SetPermission("ark_convoi_admin", "superadmin")
    :Help("Essai : vitesse du convoi (x1 = réelle, x4 par défaut en essai, jusqu'à x20).")
    :AddArg("number", { hint = "multiplicateur", round = true, min = 1, max = 20 })
    :OnExecute(function(ply, mult)
        if not Pret(ply) then return end
        local _, msg = ARK_CONVOI.EssaiVitesse(mult)
        arkMsg(ply, "[CONVOI] " .. tostring(msg))
    end)
:End()

command.new("convoi_arreter")
    :SetPermission("ark_convoi_admin", "superadmin")
    :Help("Arrête le convoi : « terminer » verse les récompenses comme à la fin du temps, « annuler » n'en verse aucune.")
    :AddArg("dropdown", { hint = "mode", options = { "terminer", "annuler" } })
    :OnExecute(function(ply, mode)
        if not Pret(ply) then return end
        local _, msg = ARK_CONVOI.Arreter(mode)
        arkMsg(ply, "[CONVOI] " .. tostring(msg))
    end)
:End()

command.new("convoi_statut")
    :SetPermission("ark_convoi_statut", "admin")
    :Help("Où en est le convoi, et les convois sauvés.")
    :OnExecute(function(ply)
        if not Pret(ply) then return end
        arkMsg(ply, "[CONVOI] " .. ARK_CONVOI.Statut())
        local noms = ARK_CONVOI.NomsRoutes and ARK_CONVOI.NomsRoutes() or {}
        arkMsg(ply, "[CONVOI] Convois sauvés : " .. (#noms > 0 and table.concat(noms, ", ") or "aucun"))
    end)
:End()

