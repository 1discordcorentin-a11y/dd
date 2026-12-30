-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_liename.lua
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

local SLOT_OFF = "Jumeau 1 (Offensif)"
local SLOT_DEF = "Jumeau 2 (Defensif)"

command.set_category("Arkaia")

command.new("liename")
    :Aliases("arkliename", "setliename")
    :SetPermission("ark_lien_ame", "superadmin")
    :Help("Definit un jumeau du Lien d'Ame = SteamID du joueur cible. Slot 1 = offensif, slot 2 = defensif.")
    :AddArg("player", { single_target = true })
    :AddArg("dropdown", { hint = "slot", options = { SLOT_OFF, SLOT_DEF } })
    :OnExecute(function(ply, targets, slotLabel)
        if not ARK_SetLienAme then arkMsg(ply, "[ARK] Module Lien d'Ame indisponible.") return end
        local tgt = istable(targets) and targets[1] or targets
        if not IsValid(tgt) or not tgt:IsPlayer() then arkMsg(ply, "[ARK] Cible invalide.") return end
        local slot = (slotLabel == SLOT_DEF) and 2 or 1
        ARK_SetLienAme(slot, tgt:SteamID())
        arkMsg(ply, string.format("[ARK] Lien d'Ame — jumeau %d = %s (%s)", slot, tgt:Nick(), tgt:SteamID()))
    end)
:End()

command.new("lienameclear")
    :Aliases("arklienameclear")
    :SetPermission("ark_lien_ame", "superadmin")
    :Help("Retire les deux jumeaux du Lien d'Ame (desactive le spell).")
    :OnExecute(function(ply)
        if not ARK_SetLienAme then arkMsg(ply, "[ARK] Module Lien d'Ame indisponible.") return end
        ARK_SetLienAme(1, "")
        ARK_SetLienAme(2, "")
        arkMsg(ply, "[ARK] Lien d'Ame reinitialise (aucun jumeau).")
    end)
:End()

command.new("lienamestatus")
    :Aliases("arklienamestatus")
    :SetPermission("ark_lien_ame", "superadmin")
    :Help("Affiche les SteamID des jumeaux du Lien d'Ame.")
    :OnExecute(function(ply)
        local a = ARK_LIEN_AME or {}
        local s1 = (a.sid1 and a.sid1 ~= "") and a.sid1 or "aucun"
        local s2 = (a.sid2 and a.sid2 ~= "") and a.sid2 or "aucun"
        arkMsg(ply, string.format("[ARK] Lien d'Ame — Jumeau 1: %s | Jumeau 2: %s", s1, s2))
    end)
:End()

