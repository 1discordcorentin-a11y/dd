-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_cmd.lua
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

if SAM_LOADED then return end

local sam, command = sam, sam.command

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    end
end

local function checkActions(ply)
    if not ARK_SAM_PLAYER then
        arkMsg(ply, "[ARK] Actions staff indisponibles.")
        return false
    end
    return true
end

local COLOR_PRESETS = {
    ["Blanc"]  = { 255, 255, 255 },
    ["Orange"] = { 255, 120, 40 },
    ["Rouge"]  = { 255, 70, 80 },
    ["Vert"]   = { 80, 210, 120 },
    ["Bleu"]   = { 70, 160, 255 },
    ["Jaune"]  = { 255, 200, 60 },
}

local function colorOptions()
    local t = {}
    for k in pairs(COLOR_PRESETS) do t[#t + 1] = k end
    table.sort(t)
    return t
end

local function logSAMAction(admin, action, details, logsLabel)
    if not SERVER then return end
    if ARK_STAFF_SV and ARK_STAFF_SV.LogAction then
        ARK_STAFF_SV.LogAction(admin, action, details, {})
    end
    if ARK_STAFF_LOGS and ARK_STAFF_LOGS.Add then
        ARK_STAFF_LOGS.Add(admin, logsLabel or action, {}, tostring(details or ""))
    end
end

command.set_category("Arkaia")

command.new("goto")
    :Aliases("arkgoto")
    :SetPermission("ark_goto", "admin")
    :Help("Se teleporte vers un joueur.")
    :AddArg("player", { single_target = true })
    :OnExecute(function(ply, targets)
        if not checkActions(ply) then return end
        local target = targets[1]
        if not IsValid(target) then return end
        local ok, msg = ARK_SAM_PLAYER.Goto(ply, target)
        arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
    end)
:End()

command.new("bring")
    :Aliases("arkbring")
    :SetPermission("ark_bring", "admin")
    :Help("Teleporte un joueur vers vous.")
    :AddArg("player", { single_target = true })
    :OnExecute(function(ply, targets)
        if not checkActions(ply) then return end
        local target = targets[1]
        if not IsValid(target) then return end
        local ok, msg = ARK_SAM_PLAYER.Bring(ply, target)
        arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
    end)
:End()

command.new("sethp")
    :Aliases("arkhp", "arkhealth", "setarkhp")
    :SetPermission("ark_hp", "admin")
    :Help("Modifie les HP actuels (et optionnellement HP max) Arkaia d'un joueur.")
    :AddArg("player", { single_target = true })
    :AddArg("number", { hint = "HP actuels", round = true, min = 0, max = 1000000 })
    :AddArg("number", { hint = "HP max (optionnel)", round = true, min = 0, max = 1000000, optional = true, default = 0 })
    :OnExecute(function(ply, targets, hp, maxHP)
        if not checkActions(ply) then return end
        if not ARK_SAM_PLAYER.SetHP then arkMsg(ply, "[ARK] Systeme HP indisponible.") return end
        local target = targets[1]
        if not IsValid(target) then return end

        local ok, msg = ARK_SAM_PLAYER.SetHP(ply, target, hp, (maxHP and maxHP > 0) and maxHP or nil)
        if ok then
            local cur = ARK_GetHP and ARK_GetHP(target) or target:GetNWInt("Ark_HP", 0)
            local maxVal = target:GetNWInt("Ark_MaxHP", 100)
            sam.player.send_message(nil, "{A} a regle les HP Arkaia de {T} a {V} / {M}.", {
                A = ply, T = targets, V = cur, M = maxVal,
            })
        else
            arkMsg(ply, "[ARK] " .. (msg or "Echec."))
        end
    end)
:End()

command.new("kick")
    :Aliases("arkkick")
    :SetPermission("ark_kick", "admin")
    :Help("Expulse un joueur du serveur.")
    :AddArg("player", { single_target = true })
    :AddArg("text", { hint = "motif", optional = true, default = "" })
    :GetRestArgs()
    :OnExecute(function(ply, targets, reason)
        if not checkActions(ply) then return end
        local target = targets[1]
        if not IsValid(target) then return end
        local ok, msg = ARK_SAM_PLAYER.Kick(ply, target, reason)
        arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
    end)
:End()

-- LES GEMMES NE SE DONNENT PLUS EN JEU. Elles arrivent par le hub (boutique web)
-- ou par le bot Discord, jamais par une commande de staff : un don manuel etait
-- une monnaie creee a la main, hors de toute trace d'achat.

command.new("giveitem")
    :Aliases("arkgiveitem", "arkitem", "idgiveitem", "arkidgiveitem")
    :SetPermission("ark_give_item", "admin")
    :Help("Donne un item au personnage choisi — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("ark_item", { hint = "item" })
    :AddArg("number", { hint = "quantite", round = true, min = 1, max = 50, optional = true, default = 1 })
    :AddArg("text", { hint = "motif", optional = true, default = "Commande SAM" })
    :GetRestArgs()
    :OnExecute(function(ply, steamID, charId, itemID, quantity, motif)
        -- Depuis le 16/09/2026 le give est ferme, sauf superadmin ou personnage
        -- d'animation (decision du 17/09) : c'est GiveItemByChar qui tranche.
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.GiveItemByChar(ply, charId, itemID, quantity, motif, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("setanimator")
    :Aliases("arksetanimator", "arkanim", "idanim", "arkidanim")
    :SetPermission("ark_set_animator", "admin")
    :Help("Active ou desactive le flag animateur d'un joueur — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("dropdown", { hint = "etat", options = { "1", "0" } })
    :OnExecute(function(ply, steamID, state)
        if not checkActions(ply) then return end
        ARK_SAM_PLAYER.SetPlayerFlagBySteamID(ply, steamID, "is_animator", tonumber(state) == 1, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("setgerantanim")
    :Aliases("arksetgerantanim", "arkgerant", "idgerant", "arkidgerant")
    :SetPermission("ark_set_gerant_anim", "admin")
    :Help("Active ou desactive le flag gerant animateur d'un joueur — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("dropdown", { hint = "etat", options = { "1", "0" } })
    :OnExecute(function(ply, steamID, state)
        if not checkActions(ply) then return end
        ARK_SAM_PLAYER.SetPlayerFlagBySteamID(ply, steamID, "is_gerant_animateur", tonumber(state) == 1, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("resetkeybinds")
    :Aliases("arkresetkeybinds", "arkresetkb")
    :SetPermission("ark_reset_keybinds", "admin")
    :Help("Reinitialise les raccourcis clavier d'un joueur.")
    :AddArg("player", { single_target = true })
    :OnExecute(function(ply, targets)
        if not checkActions(ply) then return end
        local target = targets[1]
        if not IsValid(target) then return end
        local ok, msg = ARK_SAM_PLAYER.ResetKeybinds(ply, target)
        arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
    end)
:End()

command.new("wipeinv")
    :Aliases("arkwipeinv", "arkwipeinventory", "idwipeinv", "arkidwipeinv")
    :SetPermission("ark_wipe_inv", "admin")
    :Help("Vide l'inventaire du personnage choisi — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("text", { hint = "motif", optional = true, default = "Commande SAM" })
    :GetRestArgs()
    :OnExecute(function(ply, steamID, charId, motif)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.WipeInventoryByChar(ply, charId, motif, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("rpk")
    :Aliases("arkrpk", "arksetdead", "arkkillchar", "idrpk", "arkidrpk")
    :SetPermission("ark_rpk", "admin")
    :Help("Marque un personnage comme mort (RPK) — annuaire: fonctionne aussi sur les joueurs hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("text", { hint = "motif (10 char min)", optional = true, default = "Commande SAM" })
    :GetRestArgs()
    :OnExecute(function(ply, steamID, charId, motif)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end

        ARK_SAM_PLAYER.SetCharacterDead(ply, charId, motif, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("revive")
    :Aliases("arkrevive", "arkrevivechar", "idrevive", "arkidrevive")
    :SetPermission("ark_revive", "admin")
    :Help("Ressuscite un personnage — annuaire: fonctionne aussi sur les joueurs hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("text", { hint = "motif", optional = true, default = "Commande SAM" })
    :GetRestArgs()
    :OnExecute(function(ply, steamID, charId, motif)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end

        ARK_SAM_PLAYER.ReviveCharacter(ply, charId, motif, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("voirinv")
    :Aliases("arkvoirinv", "arkinv", "idvoirinv", "arkidvoirinv", "idinv")
    :SetPermission("ark_voir_inv", "admin")
    :Help("Ouvre le visualiseur d'inventaire pour le personnage choisi — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)", allow_higher_target = true })
    :AddArg("ark_id_character", { hint = "personnage", allow_higher_target = true })
    :OnExecute(function(ply, steamID, charId)
        if not IsValid(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        if not ARK_SAM_INV_VIEW or not ARK_SAM_INV_VIEW.Open then
            arkMsg(ply, "[ARK] Visualiseur indisponible.")
            return
        end
        ARK_SAM_INV_VIEW.Open(ply, charId, function(ok, err)
            if not ok then arkMsg(ply, "[ARK] " .. (err or "Echec ouverture du visualiseur.")) end
        end)
    end)
:End()

local function staffRecipients()
    local t = {}
    if not ARK_STAFF_SV or not ARK_STAFF_SV.IsStaff then return t end
    for _, p in ipairs(player.GetAll()) do
        if ARK_STAFF_SV.IsStaff(p) then t[#t + 1] = p end
    end
    return t
end

command.new("annonce")
    :Aliases("arkannonce", "arkbroadcast")
    :SetPermission("ark_broadcast", "admin")
    :Help("Diffuse une annonce a tous les joueurs.")
    :AddArg("dropdown", { hint = "couleur", options = colorOptions() })
    :AddArg("number", { hint = "duree (s)", round = true, min = 5, max = 300 })
    :AddArg("text", { hint = "message" })
    :GetRestArgs()
    :OnExecute(function(ply, color, duration, message)
        message = tostring(message or ""):Trim()
        if message == "" or #message > 256 then arkMsg(ply, "[ARK] Message invalide (1-256 chars).") return end
        local rgb = COLOR_PRESETS[color] or COLOR_PRESETS["Blanc"]

        net.Start("ARK_STAFF_ReceiveAnnounce")
            net.WriteString(message)
            net.WriteUInt(rgb[1], 8) net.WriteUInt(rgb[2], 8) net.WriteUInt(rgb[3], 8)
            net.WriteUInt(duration, 16)
        net.Broadcast()

        logSAMAction(ply, "BROADCAST", string.format("couleur: %s | duree: %ds | message: %s", color, duration, message), "Annonce Globale")
        sam.player.send_message(nil, "{A} diffuse une annonce: {V}", { A = ply, V = message })
    end)
:End()

command.new("annoncestaff")
    :Aliases("arkannoncestaff", "arkbroadcaststaff")
    :SetPermission("ark_broadcast_staff", "admin")
    :Help("Diffuse une annonce visible uniquement par le staff.")
    :AddArg("dropdown", { hint = "couleur", options = colorOptions() })
    :AddArg("number", { hint = "duree (s)", round = true, min = 5, max = 300 })
    :AddArg("text", { hint = "message" })
    :GetRestArgs()
    :OnExecute(function(ply, color, duration, message)
        message = tostring(message or ""):Trim()
        if message == "" or #message > 256 then arkMsg(ply, "[ARK] Message invalide (1-256 chars).") return end
        local rgb = COLOR_PRESETS[color] or COLOR_PRESETS["Blanc"]

        local recipients = staffRecipients()
        if #recipients < 1 then arkMsg(ply, "[ARK] Aucun staff connecte.") return end

        net.Start("ARK_STAFF_ReceiveAnnounceStaff")
            net.WriteString(message)
            net.WriteUInt(rgb[1], 8) net.WriteUInt(rgb[2], 8) net.WriteUInt(rgb[3], 8)
            net.WriteUInt(duration, 16)
        net.Send(recipients)

        logSAMAction(ply, "BROADCAST_STAFF", string.format("couleur: %s | duree: %ds | message: %s", color, duration, message), "Annonce Staff")
        arkMsg(ply, "[ARK] Annonce staff diffusee (" .. #recipients .. " staff).")
    end)
:End()

command.new("blackscreen")
    :Aliases("arkblackscreen")
    :SetPermission("ark_blackscreen", "admin")
    :Help("Affiche un ecran noir avec un texte centre sur la victime et masque tout son HUD.")
    :AddArg("player", { single_target = true })
    :AddArg("number", { hint = "duree (s)", round = true, min = 1, max = 600 })
    :AddArg("text", { hint = "texte" })
    :GetRestArgs()
    :OnExecute(function(ply, targets, duration, text)
        if not checkActions(ply) then return end
        local target = targets and targets[1]
        if not IsValid(target) then arkMsg(ply, "[ARK] Cible invalide.") return end
        if not (ARK_BlackScreen and ARK_BlackScreen.Start) then
            arkMsg(ply, "[ARK] Module blackscreen indisponible.") return
        end

        text = tostring(text or ""):Trim()
        ARK_BlackScreen.Start(target, duration, text)

        logSAMAction(ply, "BLACKSCREEN",
            string.format("cible: %s | duree: %ds | texte: %s", target:Nick(), duration, text),
            "Black Screen")
        arkMsg(ply, string.format("[ARK] Ecran noir applique a %s (%ds).", target:Nick(), duration))
    end)
:End()

command.new("clearblackscreen")
    :Aliases("arkclearblackscreen")
    :SetPermission("ark_blackscreen", "admin")
    :Help("Retire l'ecran noir en cours sur un joueur.")
    :AddArg("player", { single_target = true })
    :OnExecute(function(ply, targets)
        if not checkActions(ply) then return end
        local target = targets and targets[1]
        if not IsValid(target) then arkMsg(ply, "[ARK] Cible invalide.") return end
        if not (ARK_BlackScreen and ARK_BlackScreen.Stop) then
            arkMsg(ply, "[ARK] Module blackscreen indisponible.") return
        end
        ARK_BlackScreen.Stop(target)
        logSAMAction(ply, "BLACKSCREEN_CLEAR", string.format("cible: %s", target:Nick()), "Black Screen Clear")
        arkMsg(ply, string.format("[ARK] Ecran noir retire pour %s.", target:Nick()))
    end)
:End()

command.new("clearannonce")
    :Aliases("arkclearannonce")
    :SetPermission("ark_broadcast", "admin")
    :Help("Supprime l'annonce globale en cours.")
    :OnExecute(function(ply)
        net.Start("ARK_STAFF_ReceiveAnnounce")
            net.WriteString("")
            net.WriteUInt(0, 8) net.WriteUInt(0, 8) net.WriteUInt(0, 8) net.WriteUInt(0, 16)
        net.Broadcast()
        logSAMAction(ply, "CLEAR_BROADCAST", "", "Clear Annonce Globale")
        arkMsg(ply, "[ARK] Annonce globale supprimee.")
    end)
:End()

command.new("clearannoncestaff")
    :Aliases("arkclearannoncestaff")
    :SetPermission("ark_broadcast_staff", "admin")
    :Help("Supprime l'annonce staff en cours.")
    :OnExecute(function(ply)
        local recipients = staffRecipients()
        if #recipients < 1 then arkMsg(ply, "[ARK] Aucun staff connecte.") return end
        net.Start("ARK_STAFF_ReceiveAnnounceStaff")
            net.WriteString("")
            net.WriteUInt(0, 8) net.WriteUInt(0, 8) net.WriteUInt(0, 8) net.WriteUInt(0, 16)
        net.Send(recipients)
        logSAMAction(ply, "CLEAR_BROADCAST_STAFF", "", "Clear Annonce Staff")
        arkMsg(ply, "[ARK] Annonce staff supprimee.")
    end)
:End()

command.new("countdown")
    :Aliases("arkcountdown")
    :SetPermission("ark_countdown", "admin")
    :Help("Demarre un compte a rebours visible par tous.")
    :AddArg("number", { hint = "secondes", round = true, min = 1, max = 7200 })
    :AddArg("text", { hint = "label" })
    :GetRestArgs()
    :OnExecute(function(ply, seconds, label)
        label = tostring(label or ""):Trim()
        if label == "" or #label > 128 then arkMsg(ply, "[ARK] Label invalide.") return end

        net.Start("ARK_STAFF_ReceiveCountdown")
            net.WriteString(label)
            net.WriteUInt(seconds, 16)
            net.WriteFloat(CurTime() + seconds)
        net.Broadcast()

        logSAMAction(ply, "COUNTDOWN", string.format("label: %s | duree: %ds", label, seconds), "Countdown")
        sam.player.send_message(nil, "{A} demarre un compte a rebours: {V} ({M}s)", {
            A = ply, V = label, M = seconds,
        })
    end)
:End()

command.new("clearcountdown")
    :Aliases("arkclearcountdown")
    :SetPermission("ark_countdown", "admin")
    :Help("Supprime le compte a rebours en cours.")
    :OnExecute(function(ply)
        net.Start("ARK_STAFF_ReceiveCountdown")
            net.WriteString("")
            net.WriteUInt(0, 16)
            net.WriteFloat(0)
        net.Broadcast()
        logSAMAction(ply, "CLEAR_COUNTDOWN", "", "Clear Countdown")
        arkMsg(ply, "[ARK] Compte a rebours supprime.")
    end)
:End()

command.new("setclan")
    :Aliases("arksetclan", "arkclan")
    :SetPermission("ark_set_clan", "admin")
    :Help("Change le clan du personnage selectionne (vide = aucun clan) — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("ark_clan", { hint = "clan", optional = true, default = "" })
    :OnExecute(function(ply, steamID, charId, clan)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.SetClan(ply, charId, clan, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

-- LE METIER D'ARTISANAT : LE CHANGER, OU LE RETIRER.
--
--  Un personnage choisit son metier une fois, et le choix l'enferme : les
--  recettes des deux autres postes lui restent fermees. Il fallait jusqu'ici
--  passer par la console du serveur (`ark_metier_definir`) pour revenir
--  dessus, ce que personne ne fait en pleine soiree.
--
--  Laisser le metier VIDE remet a zero : le personnage pourra rechoisir.
--
--  Fonctionne hors ligne comme `setclan` : l'ecriture va en base, et le cache
--  du joueur n'est rafraichi que s'il est connecte.
command.new("setmetier")
    :Aliases("arksetmetier", "arkmetier", "resetmetier")
    :SetPermission("ark_set_metier", "admin")
    :Help("Change ou retire le metier d'artisanat du personnage selectionne (vide = aucun metier, il pourra rechoisir).")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("ark_metier", { hint = "metier", optional = true, default = "" })
    :OnExecute(function(ply, steamID, charId, poste)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end

        -- L'ARTISANAT PEUT NE PAS ETRE LA. Son addon se charge apres ce module,
        -- et un serveur qui tourne sans lui ne doit pas voir une erreur Lua : il
        -- doit voir un refus lisible.
        local CH = ARK_CRAFT and ARK_CRAFT.Choix
        if not CH or not isfunction(CH.Imposer) then
            arkMsg(ply, "[ARK] Le systeme d'artisanat n'est pas charge.")
            return
        end

        CH.Imposer(charId, poste or "", IsValid(ply) and ply:Nick() or "console",
            function(ok, motif, accordees)
                if not ok then
                    arkMsg(ply, "[ARK] " .. (motif or "Echec."))
                    return
                end

                if poste == "" then
                    arkMsg(ply, string.format("[ARK] Metier retire au personnage #%d. Il pourra en rechoisir un.", charId))
                    logSAMAction(ply, "SET_METIER", tostring(charId), "Reset metier")
                else
                    arkMsg(ply, string.format("[ARK] Personnage #%d : metier '%s' (%d recette(s) accordee(s)).",
                        charId, poste, accordees or 0))
                    logSAMAction(ply, "SET_METIER", tostring(charId) .. " -> " .. poste, "Set metier")
                end
            end)
    end)
:End()

command.new("setms")
    :Aliases("arksetms", "arkms")
    :SetPermission("ark_set_ms", "admin")
    :Help("Definit le type de Mangekyou Sharingan du personnage (vide = aucun).")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("ark_ms", { hint = "type MS", optional = true, default = "" })
    :OnExecute(function(ply, steamID, charId, msType)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.SetMS(ply, charId, msType, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("setpersoanim")
    :Aliases("arksetpersoanim", "arkpersoanim")
    :SetPermission("ark_set_anim_char", "admin")
    :Help("Passe le personnage selectionne en perso anim (max 3 persos anim par joueur) — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, steamID, charId)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.SetAnimationCharacter(ply, charId, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("unsetpersoanim")
    :Aliases("arkunsetpersoanim", "removepersoanim", "arkremovepersoanim", "delpersoanim")
    :SetPermission("ark_set_anim_char", "admin")
    :Help("Retire le statut perso anim du personnage selectionne (retour en perso classique, superadmin uniquement) — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, steamID, charId)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.UnsetAnimationCharacter(ply, charId, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("setnature")
    :Aliases("arksetnature", "arknature")
    :SetPermission("ark_set_nature", "admin")
    :Help("Change les natures chakra du personnage (nature 2 et 3 optionnelles) — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("ark_nature", { hint = "nature 1" })
    :AddArg("ark_nature", { hint = "nature 2", optional = true, default = "" })
    :AddArg("ark_nature", { hint = "nature 3", optional = true, default = "" })
    :OnExecute(function(ply, steamID, charId, n1, n2, n3)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.SetNature(ply, charId, n1 or "", n2 or "", n3 or "", function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("resetnature")
    :Aliases("arkresetnature")
    :SetPermission("ark_set_nature", "admin")
    :Help("Reinitialise toutes les natures chakra du personnage — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, steamID, charId)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.ResetNature(ply, charId, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("setclasse")
    :Aliases("arksetclasse", "arkclasse")
    :SetPermission("ark_set_classe", "admin")
    :Help("Change la classe du personnage selectionne — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("ark_classe", { hint = "classe" })
    :OnExecute(function(ply, steamID, charId, classId)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.SetClasse(ply, charId, classId, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

-- ── LA VOIE DE L'EXPERT EN TAIJUTSU ───────────────────────────────────────
--
-- Sept techniques de l'arbre — Bourrasque Exaltante, Tornade de Jade, Appel du
-- Combat, Pied Devastateur, Berserker, Charge Guerriere, Focalisation — ne
-- s'affichent et ne s'apprennent que pour les personnages a qui la voie est
-- ouverte. Le reste du taijutsu n'est pas touche.
--
-- Meme selecteur que les autres : annuaire de joueurs puis choix du personnage,
-- donc ca marche AUSSI hors ligne — l'ecriture va en base, et la fiche en
-- memoire suit quand le joueur est la.
command.new("taiexpert")
    :Aliases("arktaiexpert")
    :SetPermission("ark_tai_expert", "admin")
    :Help("Ouvre ou ferme la voie de l'expert en taijutsu (sept techniques reservees) — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("number", { hint = "1 pour ouvrir, 0 pour fermer", optional = true, default = 1, min = 0, max = 1 })
    :OnExecute(function(ply, steamID, charId, val)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        if not (ARK_TAI_EXPERT and ARK_TAI_EXPERT.Definir) then
            arkMsg(ply, "[ARK] Module taijutsu indisponible.")
            return
        end
        ARK_SAM_PLAYER.PasPourSoi(ply, charId, function(autorise, why)
            if not autorise then arkMsg(ply, "[ARK] " .. why) return end
            ARK_TAI_EXPERT.Definir(charId, tonumber(val) ~= 0, function(ok, msg)
                arkMsg(ply, "[ARK] Perso #" .. charId .. " : " .. (msg or (ok and "OK" or "Echec.")))
            end)
        end)
    end)
:End()

-- ── LA VOIE DE L'EXPERT EN KENJUTSU ───────────────────────────────────────
--
-- Les techniques de l'arbre expert du kenjutsu ne s'apprennent que pour les
-- personnages a qui la voie est ouverte. Meme selecteur que taiexpert, donc ca
-- marche aussi hors ligne. Le joueur choisi est transmis : le personnage doit
-- lui appartenir, sinon rien n'est ecrit et la reponse le dit.
command.new("kenexpert")
    :Aliases("arkkenexpert")
    :SetPermission("ark_ken_expert", "admin")
    :Help("Ouvre ou ferme la voie de l'expert en kenjutsu (techniques reservees). Fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("number", { hint = "1 pour ouvrir, 0 pour fermer", optional = true, default = 1, min = 0, max = 1 })
    :OnExecute(function(ply, steamID, charId, val)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        if not (ARK_KEN_EXPERT and ARK_KEN_EXPERT.Definir) then
            arkMsg(ply, "[ARK] Module kenjutsu indisponible.")
            return
        end
        ARK_SAM_PLAYER.PasPourSoi(ply, charId, function(autorise, why)
            if not autorise then arkMsg(ply, "[ARK] " .. why) return end
            ARK_KEN_EXPERT.Definir(charId, tonumber(val) ~= 0, function(ok, msg)
                arkMsg(ply, "[ARK] Perso #" .. charId .. " : " .. (msg or (ok and "OK" or "Echec.")))
            end, steamID)
        end)
    end)
:End()

command.new("resetclasse")
    :Aliases("arkresetclasse")
    :SetPermission("ark_set_classe", "admin")
    :Help("Reinitialise la classe et les niveaux de jutsu de classe du personnage — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, steamID, charId)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.ResetClasse(ply, charId, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("resetall")
    :Aliases("arkresetall", "arkresetjutsu")
    :SetPermission("ark_reset_all", "admin")
    :Help("Reinitialise TOUS les jutsu (hors subjutsu) du personnage choisi et rembourse les points. Le personnage doit etre celui actuellement joue (le remboursement se calcule sur les donnees chargees).")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, steamID, charId)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end

        -- Meme selecteur que setclan (annuaire + choix du perso). Le reset lui-meme
        -- reste sur le chemin eprouve : il calcule le remboursement des points a partir
        -- des donnees CHARGEES du personnage. On exige donc que le perso choisi soit
        -- bien celui joue actuellement, et on le dit clairement au lieu d'echouer.
        local target
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and p:SteamID64() == steamID then target = p break end
        end

        if not IsValid(target) then
            arkMsg(ply, "[ARK] Ce joueur est hors ligne. Le reset complet a besoin de ses donnees chargees : demande-lui de se connecter sur ce personnage.")
            return
        end

        local activeChar = tonumber(target.ark_char_id) or target:GetNWInt("CharacterId", 0)
        if tonumber(activeChar) ~= tonumber(charId) then
            arkMsg(ply, string.format("[ARK] Ce joueur joue actuellement le perso #%s, pas le #%s. Il doit selectionner ce personnage pour pouvoir le reset.",
                tostring(activeChar), tostring(charId)))
            return
        end

        ARK_SAM_PLAYER.ResetAllJutsu(ply, target, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("addlevel")
    :Aliases("arkaddlevel", "setlevel", "arksetlevel")
    :SetPermission("ark_add_level", "admin")
    :Help("Ajoute (valeur positive) ou retire (valeur negative) des niveaux au perso actif.")
    :AddArg("player", { single_target = true })
    :AddArg("number", { hint = "niveaux (+/-)", round = true, min = -300, max = 300 })
    :OnExecute(function(ply, targets, delta)
        if not checkActions(ply) then return end
        local target = targets and targets[1]
        if not IsValid(target) then arkMsg(ply, "[ARK] Cible invalide.") return end
        ARK_SAM_PLAYER.AddLevels(ply, target, delta, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("rename")
    :Aliases("arkchangenom", "arknom", "arkrenamechara")
    :SetPermission("ark_change_nom", "admin")
    :Help("Change le prenom RP du personnage selectionne — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("text", { hint = "nouveau prenom" })
    :GetRestArgs()
    :OnExecute(function(ply, steamID, charId, newName)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.ChangeNomRP(ply, charId, newName, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

-- PLUS DE SETGRADE (retire le 16/10/2026, decision de Slayn).
--
-- La commande levait le delai entre deux promotions contre un simple motif, et
-- elle servait a tort et a travers. Le grade ne change plus que par :
--   - le bureau des Kages (un superadmin y gere tous les villages), delai compris ;
--   - les ordres signes du hub : effectifs du Kage et examens (delai compris), et
--     missions de passation, seule exception au delai (sv_village_logic.lua).
-- Ne pas la remettre : la regle vit dans ark_core/grades/sv_grade_staff_override.lua.

command.new("addmaxhp")
    :Aliases("arkaddmaxhp", "bonushp", "arkbonushp")
    :SetPermission("ark_bonus_stats", "superadmin")
    :Help("Ajoute (montant negatif pour retirer) un bonus PERMANENT de PV max au personnage — par-dessus la base de grade, conserve au changement de grade. Hors ligne compris.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("number", { hint = "montant (+/-)", round = true, min = -100000, max = 100000 })
    :OnExecute(function(ply, steamID, charId, amount)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.AddBonusStat(ply, charId, "hp", amount, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("addmaxchakra")
    :Aliases("arkaddmaxchakra", "bonuschakra", "arkbonuschakra")
    :SetPermission("ark_bonus_stats", "superadmin")
    :Help("Ajoute (montant negatif pour retirer) un bonus PERMANENT de chakra max au personnage — par-dessus la base de grade, conserve au changement de grade. Hors ligne compris.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("number", { hint = "montant (+/-)", round = true, min = -100000, max = 100000 })
    :OnExecute(function(ply, steamID, charId, amount)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.AddBonusStat(ply, charId, "chakra", amount, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

local function factionStatusOptions()
    local t = {}
    if ARK_CHAR_WHITELIST and ARK_CHAR_WHITELIST.FACTIONS then
        for fac in pairs(ARK_CHAR_WHITELIST.FACTIONS) do t[#t + 1] = fac end
    end
    if #t == 0 then
        t = { "Konoha", "Kiri", "Suna", "Nukenin", "Akatsuki", "Vagabond" }
    end
    table.sort(t)
    return t
end

command.new("setfactionstatus")
    :Aliases("arkfactionstatus", "fermerfaction", "arkfermerfaction")
    :SetPermission("ark_faction_status", "superadmin")
    :Help("Ouvre ou ferme une faction a la creation de personnage.")
    :AddArg("dropdown", { hint = "faction", options = factionStatusOptions() })
    :AddArg("dropdown", { hint = "etat", options = { "ouverte", "fermee" } })
    :OnExecute(function(ply, faction, etat)
        if not ARK_CHAR_SetFactionOpen then
            arkMsg(ply, "[ARK] Module factions indisponible.")
            return
        end
        local isOpen = (etat == "ouverte")
        if not ARK_CHAR_SetFactionOpen(faction, isOpen) then
            arkMsg(ply, "[ARK] Faction inconnue: " .. tostring(faction))
            return
        end
        logSAMAction(ply, "FACTION_STATUS",
            string.format("faction: %s | etat: %s", faction, etat), "Statut Faction")
        arkMsg(ply, string.format("[ARK] La faction %s est maintenant %s a la creation.",
            string.upper(tostring(faction)), isOpen and "OUVERTE" or "FERMEE"))
    end)
:End()

command.new("keepequip")
    :Aliases("arkkeepequip", "equipmort", "protectionequip")
    :SetPermission("ark_keep_equip", "superadmin")
    :Help("Active/desactive la protection d'equipement a la mort en combat (tous les ninjas).")
    :AddArg("dropdown", { hint = "etat", options = { "activer", "desactiver" } })
    :OnExecute(function(ply, etat)
        local on = (etat == "activer")
        local cv = GetConVar("ark_keep_equip_on_death")
        if cv then
            cv:SetBool(on)
        else
            RunConsoleCommand("ark_keep_equip_on_death", on and "1" or "0")
        end
        logSAMAction(ply, "KEEP_EQUIP",
            "protection: " .. (on and "activee" or "desactivee"), "Protection Equipement Mort")
        arkMsg(ply, string.format("[ARK] Protection d'equipement a la mort en combat : %s.",
            on and "ACTIVEE (plus de perte)" or "DESACTIVEE (destruction normale)"))
    end)
:End()

command.new("setvillage")
    :Aliases("arksetvillage", "arkvillage", "arkfaction")
    :SetPermission("ark_set_village", "admin")
    :Help("Change le village (faction) du personnage selectionne — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("ark_faction", { hint = "village" })
    :OnExecute(function(ply, steamID, charId, faction)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.SetVillage(ply, charId, faction, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

if SERVER then
    util.AddNetworkString("ARK_SAM_SendPlayerInfo")
end

if CLIENT then
    net.Receive("ARK_SAM_SendPlayerInfo", function()
        local data = net.ReadTable()
        if ARK_SAM_INFO and ARK_SAM_INFO.Open then
            ARK_SAM_INFO.Open(data)
        end
    end)
end

command.new("info")
    :Aliases("arkinfo", "arkplayerinfo", "arkinfos")
    :SetPermission("ark_info", "admin")
    :Help("Affiche les informations completes d'un joueur (lecture seule) — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)", allow_higher_target = true })
    :OnExecute(function(ply, steamID)
        if not IsValid(ply) then return end
        if not checkActions(ply) then return end

        ARK_SAM_PLAYER.GetPlayerInfoById(ply, steamID, function(data)
            if not IsValid(ply) then return end
            if not data then
                arkMsg(ply, "[ARK] Aucun joueur trouve pour ce SteamID.")
                return
            end
            net.Start("ARK_SAM_SendPlayerInfo")
                net.WriteTable(data)
            net.Send(ply)
        end)
    end)
:End()

command.new("infobycharid")
    :Aliases("infobycid", "charinfo", "cidinfo")
    :SetPermission("ark_info", "admin")
    :Help("Affiche les infos du joueur possedant le personnage avec l'ID donne.")
    :AddArg("number", { help = "ID du personnage (ark_char_id)" })
    :OnExecute(function(ply, charId)
        if not IsValid(ply) then return end
        if not checkActions(ply) then return end
        charId = tonumber(charId) or 0
        if charId <= 0 then
            ply:ChatPrint("[SAM] ID de personnage invalide.")
            return
        end

        ARK_SAM_PLAYER.GetPlayerInfoByCharId(ply, charId, function(data)
            if not IsValid(ply) then return end
            if not data then
                ply:ChatPrint("[SAM] Aucun joueur trouvé pour le personnage ID " .. charId .. ".")
                return
            end
            net.Start("ARK_SAM_SendPlayerInfo")
                net.WriteTable(data)
            net.Send(ply)
        end)
    end)
:End()

-- ── Parchemins vs attribution directe ────────────────────────────────────────
-- La voie NORMALE d'acquisition d'une technique est le PARCHEMIN : le staff remet
-- le rouleau `ark_scroll_<key>`, le joueur l'ouvre et entre la combinaison de mudras.
-- `givesubjutsu` court-circuite tout ça. On la GARDE (dépannage : joueur bloqué,
-- rollback, technique sans parchemin) mais on la rend VOLONTAIRE :
--   1) rappel systématique de la voie parchemin ;
--   2) double confirmation (retaper la même commande dans les 60 s) ;
--   3) journalisation dédiée dans ARK_SAM_PLAYER.GiveSubJutsu ([JUTSU BYPASS]).
local GIVESUB_CONFIRM_WINDOW = 60
local giveSubPending = {}   -- [steamid64] = { key = "<charId>|<jutsu>|<lvl>", expires = <os.time> }

local function giveSubNeedsConfirm(ply, charId, jutsuKey, level)
    local sid = IsValid(ply) and ply:SteamID64() or "console"
    local key = table.concat({ tostring(math.floor(tonumber(charId) or 0)), tostring(jutsuKey), tostring(tonumber(level) or 1) }, "|")
    local pending = giveSubPending[sid]

    if pending and pending.key == key and pending.expires > os.time() then
        giveSubPending[sid] = nil
        return false
    end

    giveSubPending[sid] = { key = key, expires = os.time() + GIVESUB_CONFIRM_WINDOW }
    return true
end

command.new("givescroll")
    :Aliases("arkgivescroll", "giveparchemin", "arkgiveparchemin", "giverouleau")
    :SetPermission("ark_add_jutsu", "admin")
    :Help("VOIE NORMALE : remet le PARCHEMIN d'une technique au personnage (il devra faire les mudras) — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("ark_subjutsu_key", { hint = "technique (parchemin)" })
    :AddArg("text", { hint = "motif", optional = true, default = "Remise de parchemin" })
    :GetRestArgs()
    :OnExecute(function(ply, steamID, charId, jutsuKey, motif)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        if not ARK_SAM_PLAYER.GiveScroll then
            arkMsg(ply, "[ARK] Systeme de parchemins indisponible (ark_jutsu_subs non charge ?).")
            return
        end
        ARK_SAM_PLAYER.GiveScroll(ply, charId, jutsuKey, motif, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("givesubjutsu")
    :Aliases("arkgivesubjutsu", "idgivesubjutsu", "arkidgivesubjutsu")
    :SetPermission("ark_add_jutsu", "admin")
    :Help("[DEPANNAGE] Donne DIRECTEMENT un subjutsu/taijutsu, SANS parchemin ni mudras. Prefere « givescroll ». Journalise + double confirmation.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("ark_subjutsu_key", { hint = "subjutsu / taijutsu" })
    :AddArg("number", { hint = "niveau (1-5)", round = true, min = 1, max = 5, optional = true, default = 1 })
    :OnExecute(function(ply, steamID, charId, jutsuKey, level)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end

        level = level or 1

        -- Module d'un Mangekyou : le MS se pose avec /setms ; ici on ne regle que son NIVEAU (1 a 5, 08/12/2026),
        -- et GiveSubJutsu refuse si le personnage ne porte pas ce MS.

        -- EXCEPTION : personnage d ANIMATION = outil staff pour les events. Aucune
        -- confirmation, aucun quota, aucune alerte « contournement » : le staff doit
        -- pouvoir equiper un perso d animation instantanement (demande Slayn 01/08/2026).
        ARK_SAM_PLAYER.IsAnimationChar(charId, function(isAnim)
        if isAnim then
            ARK_SAM_PLAYER.GiveSubJutsu(ply, charId, jutsuKey, level, function(ok, msg)
                arkMsg(ply, "[ARK] " .. (msg or (ok and "OK (perso animation)" or "Echec.")))
            end)
            return
        end

        if giveSubNeedsConfirm(ply, charId, jutsuKey, level) then
            arkMsg(ply, "[ARK] ATTENTION : « givesubjutsu » donne la technique SANS parchemin ni mudras.")
            arkMsg(ply, "[ARK] Voie normale = givescroll (remet le rouleau, le joueur fait les mudras).")
            arkMsg(ply, "[ARK] Si c'est bien du DEPANNAGE, retape exactement la meme commande dans les "
                .. GIVESUB_CONFIRM_WINDOW .. "s pour confirmer. L'action sera journalisee a ton nom.")
            return
        end

        ARK_SAM_PLAYER.GiveSubJutsu(ply, charId, jutsuKey, level, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
        end)   -- fin IsAnimationChar
    end)
:End()

command.new("removesubjutsu")
    :Aliases("arkremovesubjutsu", "idremovesubjutsu", "arkidremovesubjutsu")
    :SetPermission("ark_add_jutsu", "admin")
    :Help("Retire un subjutsu ou un taijutsu (portes incluses) du personnage choisi — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("ark_char_subjutsu_key", { hint = "subjutsu / taijutsu à retirer" })
    :OnExecute(function(ply, steamID, charId, jutsuKey)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.RemoveSubJutsu(ply, charId, jutsuKey, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

