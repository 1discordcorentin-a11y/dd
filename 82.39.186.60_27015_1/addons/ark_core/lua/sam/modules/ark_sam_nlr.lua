-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_nlr.lua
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

command.set_category("Arkaia")

command.new("antinlr")
    :Aliases("arknlr", "nlr")
    :SetPermission("ark_antinlr", "superadmin")
    :Help("Active ou desactive le systeme anti-NLR (bulle grise a la mort qui bloque le mode combat).")
    :AddArg("dropdown", { hint = "etat", options = { "on", "off" } })
    :OnExecute(function(ply, state)
        if not SERVER then return end

        if not (ARK_NLR and ARK_NLR.SetEnabled) then
            arkMsg(ply, "[ARK] Systeme anti-NLR indisponible (pas encore charge ?).")
            return
        end

        local on = (state == "on")
        ARK_NLR.SetEnabled(on)
        arkMsg(ply, "[ARK] Anti-NLR " .. (on and "ACTIVE" or "DESACTIVE (zones existantes retirees)") .. ".")
    end)
:End()

