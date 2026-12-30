-- oink.industries
-- lua source: addons/ark_meteo/lua/sam/modules/ark_sam_meteo.lua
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
--  ARK_METEO — LA CATÉGORIE DU MENU STAFF (F11)
--
--  Deux commandes : lancer un temps (partout), tout arrêter. Les commandes
--  console `ark_meteo` / `ark_meteo_stop` appellent la même fonction.
--
--  LES CLÉS SONT RECOPIÉES ICI, ET C'EST DÉLIBÉRÉ. SAM fige les options d'une
--  liste déroulante au chargement du module, et `ARK_METEO.Temps` vit dans un
--  fichier qui peut être chargé après lui : lire la table donnerait une liste
--  vide, en silence. Un temps ajouté à la config doit l'être ici aussi.

if SAM_LOADED then return end

local sam, command = sam, sam.command

local TEMPS = { "neige_legere", "neige", "tempete_neige",
                "pluie_legere", "pluie_forte", "pluie_diluvienne", "brouillard" }

local function Dire(ply, msg)
    if not IsValid(ply) then print("[ark_meteo] " .. msg) return end
    if ARK_SendNotification then
        ARK_SendNotification(ply, "Météo", msg, "info", 6)
    else
        ply:ChatPrint("[Météo] " .. msg)
    end
end

command.set_category("Arkaia Météo")

command.new("meteo")
    :SetPermission("ark_meteo", "admin")
    :Help("Lance un temps sur TOUTE la map (jusqu'au prochain redemarrage).")
    :AddArg("dropdown", { hint = "temps", options = TEMPS })
    :OnExecute(function(ply, temps)
        if not SERVER then return end
        temps = string.Trim(tostring(temps or ""))
        -- La liste déroulante ne valide rien : on revérifie ici.
        if not (ARK_METEO and ARK_METEO.Temps and ARK_METEO.Temps[temps]) then
            Dire(ply, "Temps inconnu. Au choix : " .. table.concat(TEMPS, ", "))
            return
        end
        local ok, msg = ARK_METEO.Poser(temps)
        if not ok then Dire(ply, msg) return end
        sam.player.send_message(nil, "{A} a lance la meteo : {V}",
            { A = ply, V = ARK_METEO.Temps[temps].nom })
    end)
:End()

command.new("meteo_stop")
    :SetPermission("ark_meteo", "admin")
    :Help("Arrete la meteo partout.")
    :OnExecute(function(ply)
        if not SERVER then return end
        local _, msg = ARK_METEO.Poser("")
        Dire(ply, msg)
    end)
:End()

