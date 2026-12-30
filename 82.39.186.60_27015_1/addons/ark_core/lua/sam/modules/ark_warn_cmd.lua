-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_warn_cmd.lua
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
    else
        print(msg)
    end
end

command.set_category("Warns")

command.new("warn")
    :Aliases("warns", "casier")
    :SetPermission("ark_warn", "admin")
    :Help("Ouvre le panel de gestion des avertissements.")
    :DisallowConsole()
    :OnExecute(function(ply)
        if not IsValid(ply) then return end
        if ARK_WARN and ARK_WARN.OpenMenu then
            ARK_WARN.OpenMenu(ply)
        else
            arkMsg(ply, "[Warn] Système d'avertissements indisponible.")
        end
    end)
:End()

if sam.permissions and sam.permissions.add then
    sam.permissions.add("ark_warn_add", "Warns", "admin")
    sam.permissions.add("ark_warn_del", "Warns", "admin")
end

