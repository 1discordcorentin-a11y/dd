-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_sword_special.lua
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

-- Commandes SAM du DEBLOCAGE DES COUPS SPECIAUX D'ARME.
--
--   swordspe        : donne / retire le coup special d'une arme A UN PERSONNAGE
--   swordspecontrol : declare qu'une arme exige un deblocage (ou la relache)
--   swordspelist    : montre l'etat — armes controlees, et ce qu'un personnage possede
--
-- Le deblocage se pose par PERSONNAGE (`ark_char_id`), pas par compte : c'est ce qui
-- permet a un joueur d'avoir gagne le coup special sur un perso et pas sur un autre,
-- et c'est ce qui le lui retire quand ce perso meurt.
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

local function logAction(admin, action, details)
    if not SERVER then return end
    if ARK_STAFF_SV and ARK_STAFF_SV.LogAction then ARK_STAFF_SV.LogAction(admin, action, details, {}) end
    if ARK_STAFF_LOGS and ARK_STAFF_LOGS.Add then ARK_STAFF_LOGS.Add(admin, "Coup special", {}, tostring(details or "")) end
end

local function nomCourt(class)
    local cfg = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig(class)
    return (cfg and cfg.name) or class
end

command.set_category("Arkaia")

-- ── Donner / retirer le coup special d'une arme a un personnage ─────────────
command.new("swordspe")
    :Aliases("arkswordspe", "coupspecial", "swordspecial")
    :SetPermission("ark_sword_special", "superadmin")
    :Help("Debloque (1) ou retire (0) le coup special d'UNE arme pour UN personnage. Fonctionne hors ligne.")
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("ark_sword", { hint = "arme" })
    :AddArg("dropdown", { hint = "etat", options = { "1", "0" } })
    :OnExecute(function(ply, charId, class, etat)
        if not SERVER then return end
        if not ARK_SWORD_SPECIAL then
            return arkMsg(ply, "[ARK] Module des coups speciaux indisponible.")
        end
        local id = tonumber(charId)
        if not id then return arkMsg(ply, "[ARK] Personnage invalide.") end

        local donner = tostring(etat) == "1"
        local par = IsValid(ply) and ply:SteamID64() or "console"
        local suite = function(ok)
            if not ok then return arkMsg(ply, "[ARK] Echec : base injoignable ?") end
            arkMsg(ply, "[ARK] " .. nomCourt(class) .. " : coup special "
                .. (donner and "DEBLOQUE" or "RETIRE") .. " pour le personnage #" .. id .. ".")
            logAction(ply, "SWORD_SPECIAL", class .. " | perso " .. id .. " = " .. (donner and "1" or "0"))
        end
        if donner then ARK_SWORD_SPECIAL.Debloquer(id, class, par, suite)
        else ARK_SWORD_SPECIAL.Retirer(id, class, par, suite) end
    end)
:End()

-- ── Declarer qu'une arme exige un deblocage ─────────────────────────────────
command.new("swordspecontrol")
    :Aliases("arkswordspecontrol", "coupspecialcontrol")
    :SetPermission("ark_sword_special", "superadmin")
    :Help("Soumet une arme au deblocage (1) ou la relache pour tous (0).")
    :AddArg("ark_sword", { hint = "arme" })
    :AddArg("dropdown", { hint = "etat", options = { "1", "0" } })
    :OnExecute(function(ply, class, etat)
        if not SERVER then return end
        if not ARK_SWORD_SPECIAL then
            return arkMsg(ply, "[ARK] Module des coups speciaux indisponible.")
        end
        local controlee = tostring(etat) == "1"
        local par = IsValid(ply) and ply:SteamID64() or "console"
        if not ARK_SWORD_SPECIAL.PoserControle(class, controlee, par) then
            return arkMsg(ply, "[ARK] Arme invalide.")
        end
        arkMsg(ply, "[ARK] " .. nomCourt(class) .. " : coup special "
            .. (controlee and "SOUMIS AU DEBLOCAGE" or "OUVERT A TOUS") .. ".")
        logAction(ply, "SWORD_SPECIAL_CONTROL", class .. " = " .. (controlee and "controle" or "libre"))
    end)
:End()

-- ── Voir l'etat ─────────────────────────────────────────────────────────────
command.new("swordspelist")
    :Aliases("arkswordspelist", "coupspeciallist")
    :SetPermission("ark_sword_special", "admin")
    :Help("Liste les armes soumises au deblocage, et ce que possede le personnage vise.")
    :AddArg("player", { single_target = true, optional = true })
    :OnExecute(function(ply, cibles)
        if not SERVER then return end
        if not ARK_SWORD_SPECIAL then
            return arkMsg(ply, "[ARK] Module des coups speciaux indisponible.")
        end
        local controlees = {}
        for class in pairs(ARK_SWORD_SPECIAL.Controle or {}) do controlees[#controlees + 1] = class end
        table.sort(controlees)

        if #controlees == 0 then
            arkMsg(ply, "[ARK] Aucune arme n'exige de deblocage : tous les coups speciaux sont ouverts.")
        else
            arkMsg(ply, "[ARK] " .. #controlees .. " arme(s) sous deblocage :")
            for _, class in ipairs(controlees) do arkMsg(ply, "   - " .. nomCourt(class) .. "  (" .. class .. ")") end
        end

        local cible = cibles and cibles[1]
        if not IsValid(cible) then return end
        local possede = cible.Ark_SwordSpecial
        if possede == nil then
            return arkMsg(ply, "[ARK] " .. cible:Nick() .. " : deblocages pas encore charges (changement de perso en cours ?).")
        end
        local a = {}
        for class in pairs(possede) do a[#a + 1] = nomCourt(class) end
        table.sort(a)
        arkMsg(ply, "[ARK] " .. cible:Nick() .. " (perso #" .. tostring(cible.ark_char_id or "?") .. ") a debloque : "
            .. (#a > 0 and table.concat(a, ", ") or "rien"))
    end)
:End()

