-- oink.industries
-- lua source: addons/ark_cycle_jour_nuit/lua/sam/modules/ark_sam_jour_nuit.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

--
--  ARK_JOUR_NUIT — LES COMMANDES DU STAFF (menu F11, « Ambiance »)
--
--  Bloquer le jour, bloquer la nuit, reprendre le cycle, ou sauter au début du
--  jour / de la nuit en restant en cycle automatique. Même permission que la
--  météo (ark_meteo) : celui qui règle le ciel règle aussi l'heure.

if SAM_LOADED then return end

local sam, command = sam, sam.command

local function Dire(ply, msg)
    if not IsValid(ply) then print("[jour_nuit] " .. msg) return end
    if ARK_SendNotification then
        ARK_SendNotification(ply, "Jour / nuit", msg, "info", 6)
    else
        ply:ChatPrint("[Jour / nuit] " .. msg)
    end
end

local function Pret(ply)
    if ARK_JOUR_NUIT and ARK_JOUR_NUIT.Mode then return true end
    Dire(ply, "Horloge jour / nuit absente.")
    return false
end

command.set_category("Arkaia Météo")

command.new("jour_nuit_jour")
    :SetPermission("ark_meteo", "admin")
    :Help("Bloque le JOUR (jusqu'à jour_nuit_auto).")
    :OnExecute(function(ply)
        if not SERVER or not Pret(ply) then return end
        ARK_JOUR_NUIT.Mode(1)
        sam.player.send_message(nil, "{A} a bloqué le jour", { A = ply })
    end)
:End()

command.new("jour_nuit_nuit")
    :SetPermission("ark_meteo", "admin")
    :Help("Bloque la NUIT (jusqu'à jour_nuit_auto).")
    :OnExecute(function(ply)
        if not SERVER or not Pret(ply) then return end
        ARK_JOUR_NUIT.Mode(2)
        sam.player.send_message(nil, "{A} a bloqué la nuit", { A = ply })
    end)
:End()

command.new("jour_nuit_auto")
    :SetPermission("ark_meteo", "admin")
    :Help("Reprend le cycle automatique (1 h de jour, 30 min de nuit) là où il en est.")
    :OnExecute(function(ply)
        if not SERVER or not Pret(ply) then return end
        ARK_JOUR_NUIT.Mode(0)
        sam.player.send_message(nil, "{A} a relancé le cycle jour / nuit", { A = ply })
    end)
:End()

command.new("jour_nuit_passer_jour")
    :SetPermission("ark_meteo", "admin")
    :Help("Cycle automatique, en sautant au lever du jour.")
    :OnExecute(function(ply)
        if not SERVER or not Pret(ply) then return end
        ARK_JOUR_NUIT.Caler(ARK_JOUR_NUIT.DEBUT_JOUR)
        sam.player.send_message(nil, "{A} a fait lever le jour", { A = ply })
    end)
:End()

command.new("jour_nuit_passer_nuit")
    :SetPermission("ark_meteo", "admin")
    :Help("Cycle automatique, en sautant à la tombée de la nuit.")
    :OnExecute(function(ply)
        if not SERVER or not Pret(ply) then return end
        ARK_JOUR_NUIT.Caler(ARK_JOUR_NUIT.DEBUT_NUIT)
        sam.player.send_message(nil, "{A} a fait tomber la nuit", { A = ply })
    end)
:End()

