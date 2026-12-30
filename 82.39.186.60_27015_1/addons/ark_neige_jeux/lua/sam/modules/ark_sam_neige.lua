-- oink.industries
-- lua source: addons/ark_neige_jeux/lua/sam/modules/ark_sam_neige.lua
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
--  ARK_NEIGE — LES COMMANDES DU STAFF (menu F11, catégorie « Ambiance »)
--
--  `neige_nettoyer` : retire tous les bonshommes de neige et les boules.
--  `neige_jeux`     : permet ou coupe les jeux de neige (pendant un événement).
--  Un bonhomme seul se retire en jeu : accroupi + E maintenu dessus.

if SAM_LOADED then return end

local sam, command = sam, sam.command

local function Dire(ply, msg)
    if not IsValid(ply) then print("[ark_neige] " .. msg) return end
    if ARK_SendNotification then
        ARK_SendNotification(ply, "Neige", msg, "info", 6)
    else
        ply:ChatPrint("[Neige] " .. msg)
    end
end

command.set_category("Arkaia Météo")

command.new("neige_nettoyer")
    :SetPermission("ark_meteo", "admin")
    :Help("Retire tous les bonshommes de neige et les boules en main.")
    :OnExecute(function(ply)
        if not SERVER then return end
        if not (ARK_NEIGE and ARK_NEIGE.Nettoyer) then return end
        local n = ARK_NEIGE.Nettoyer()
        Dire(ply, n .. " bonhomme(s) de neige retiré(s).")
    end)
:End()

command.new("neige_jeux")
    :SetPermission("ark_meteo", "admin")
    :Help("Permet (1) ou coupe (0) les boules de neige et les bonshommes.")
    :AddArg("dropdown", { hint = "etat", options = { "1", "0" } })
    :OnExecute(function(ply, etat)
        if not SERVER then return end
        etat = tostring(etat or "") == "0" and "0" or "1"
        RunConsoleCommand("ark_neige_jeux", etat)
        if etat == "0" and ARK_NEIGE and ARK_NEIGE.Nettoyer then ARK_NEIGE.Nettoyer() end
        sam.player.send_message(nil, "{A} a {V} les jeux de neige",
            { A = ply, V = etat == "1" and "permis" or "coupé" })
    end)
:End()

