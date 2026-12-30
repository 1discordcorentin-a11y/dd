-- oink.industries
-- lua source: addons/ark_luge/lua/sam/modules/ark_sam_luge.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- Course de luge, commandes de secours. L'usage normal passe par le panneau (/luge).
-- Ce module est lu avant l'addon : ARK_LUGE se lit à l'exécution, jamais au chargement.

if SAM_LOADED then return end

local sam, command = sam, sam.command

local function Dire(ply, msg)
    if IsValid(ply) and sam.player and sam.player.send_message then sam.player.send_message(ply, msg)
    else print("[LUGE] " .. msg) end
end

local function Pret(ply)
    if not SERVER then return nil end
    if not (ARK_LUGE and ARK_LUGE.Ouvrir) then Dire(ply, "Course de luge indisponible.") return nil end
    return ARK_LUGE
end

command.set_category("Course de luge")

command.new("luge_actif")
    :SetPermission("luge_actif", "superadmin")
    :Help("1 allume la course de luge (comptoir ouvert), 0 l'éteint : mises rendues, chacun remis à sa place.")
    :AddArg("number", { hint = "0 ou 1", min = 0, max = 1, round = true, default = 1 })
    :OnExecute(function(ply, v)
        if not Pret(ply) then return end
        RunConsoleCommand("ark_luge_actif", v >= 1 and "1" or "0")
        if v >= 1 then ARK_LUGE.AutoReprendre() end
        Dire(ply, v >= 1 and "Course de luge allumée." or "Course de luge éteinte.")
    end)
:End()

command.new("luge_patins")
    :SetPermission("luge_patins", "superadmin")
    :Help("1 met les patins à glace au présentoir du lac, 0 les reprend à tout le monde.")
    :AddArg("number", { hint = "0 ou 1", min = 0, max = 1, round = true, default = 1 })
    :OnExecute(function(ply, v)
        if not Pret(ply) then return end
        RunConsoleCommand("ark_luge_patins", v >= 1 and "1" or "0")
        Dire(ply, v >= 1 and "Patins à glace en place." or "Patins à glace repris.")
    end)
:End()

command.new("luge_mises")
    :SetPermission("luge_mises", "superadmin")
    :Help("La plus forte mise qu'un animateur peut demander, de 0 à 5000 ryos. 0 = courses gratuites. Gardé au redémarrage.")
    :AddArg("number", { hint = "plafond en ryos", min = 0, max = 5000, round = true, default = 0 })
    :OnExecute(function(ply, v)
        local L = Pret(ply)
        if not L then return end
        v = math.Clamp(math.floor(tonumber(v) or 0), 0, L.COURSE.MISE_MAX)
        RunConsoleCommand("ark_luge_mise_max", tostring(v))
        L.Argent.Journal("mj", "plafond des mises à " .. v .. " par " .. (IsValid(ply) and ply:SteamID64() or "la console"))
        Dire(ply, v > 0 and "Mises ouvertes jusqu'à " .. L.Ryos(v) .. " ryos." or "Mises fermées : les prochaines courses sont gratuites.")
    end)
:End()

command.new("luge_ouvrir")
    :SetPermission("luge_ouvrir", "superadmin")
    :Help("Ouvre les inscriptions : mise, places, délai avant le départ.")
    :AddArg("number", { hint = "mise", min = 0, max = 5000, round = true, default = 0 })
    :AddArg("number", { hint = "places", min = 2, max = 16, round = true, default = 8 })
    :AddArg("number", { hint = "secondes avant le départ", min = 30, max = 900, round = true, default = 180 })
    :OnExecute(function(ply, mise, places, delai)
        local L = Pret(ply)
        if not L then return end
        local ok, texte = L.Ouvrir(ply, mise, places, delai)
        Dire(ply, ok and "Inscriptions ouvertes." or texte)
    end)
:End()

command.new("luge_lancer")
    :SetPermission("luge_lancer", "superadmin")
    :Help("Lance la course tout de suite avec les inscrits.")
    :OnExecute(function(ply)
        local L = Pret(ply)
        if not L then return end
        local ok, texte = L.Lancer()
        Dire(ply, ok and "Départ dans un instant." or texte)
    end)
:End()

command.new("luge_annuler")
    :SetPermission("luge_annuler", "superadmin")
    :Help("Annule la course : mises rendues, chacun remis à sa place.")
    :OnExecute(function(ply)
        local L = Pret(ply)
        if not L then return end
        Dire(ply, L.Annuler("commande") and "Course annulée." or "Aucune course.")
    end)
:End()

command.new("luge_robots")
    :SetPermission("luge_robots", "superadmin")
    :Help("Essai : inscrit des robots à la course ouverte. Ils ne misent pas et partent à la fin.")
    :AddArg("number", { hint = "combien", min = 1, max = 15, round = true, default = 5 })
    :OnExecute(function(ply, n)
        local L = Pret(ply)
        if not L then return end
        if not L.Course then Dire(ply, "Ouvre d'abord une course.") return end
        local poses, plafond = L.PoserRobots(n)
        Dire(ply, poses .. " robots inscrits." .. (plafond and poses < n and (" " .. plafond .. " au plus avec des joueurs connectés.") or ""))
    end)
:End()

command.new("luge_auto")
    :SetPermission("luge_auto", "superadmin")
    :Help("1 : une course gratuite s'ouvre seule quand aucune ne tourne, jusqu'à 22:30 ou trois courses vides. 0 : arrêt.")
    :AddArg("number", { hint = "0 ou 1", min = 0, max = 1, round = true, default = 1 })
    :OnExecute(function(ply, v)
        local L = Pret(ply)
        if not L then return end
        local ok, texte = L.AutoRegler(v >= 1)
        Dire(ply, texte)
    end)
:End()

