-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_unstuck.lua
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

-- ───────────────────────────────────────────────────────────────

-- Commande SAM : !unstuck <player|all|@|*>
-- Wrap la fonction _G.ARK_UnstuckPlayer (definie dans
-- autorun/server/sv_unstuck_all.lua) pour qu'elle soit accessible
-- depuis le menu SAM + le chat avec les selecteurs SAM standards.
-- ───────────────────────────────────────────────────────────────

if SAM_LOADED then return end

local sam, command = sam, sam.command

command.set_category("Arkaia")

command.new("unstuck")
    :Aliases("ark_unstuck", "unstuckplayer")
    :SetPermission("ark_unstuck", "admin")
    :Help("Force-clear stun/freeze/CC sur les joueurs cibles (! unstuck @ pour soi, * pour tous).")
    :AddArg("player", { single_target = false })
    :OnExecute(function(ply, targets)
        if not SERVER then return end
        if not _G.ARK_UnstuckPlayer then
            sam.player.send_message(ply, "[Arkaia] ARK_UnstuckPlayer indisponible (script unstuck non charge).")
            return
        end

        local count = 0
        for _, target in ipairs(targets) do
            if IsValid(target) and _G.ARK_UnstuckPlayer(target) then
                count = count + 1
                target:ChatPrint("[Arkaia] Vous avez ete unstuck par le staff.")
            end
        end

        sam.player.send_message(nil,
            "{A} a unstuck {T} ({Vcount} joueurs)",
            { A = ply, T = targets, Vcount = count }
        )
    end)
:End()

