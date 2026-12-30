-- oink.industries
-- lua source: addons/ark_natures_v2/lua/sam/modules/ark_sam_natures_v2.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if SAM_LOADED then return end

-- NATURES V2 : LISTE BLANCHE DU MODE DEV (Slayn, 04/12/2026).
--   !nv2ajouter <joueur>   toutes les techniques V2, a tous les niveaux, sur tous ses personnages
--   !nv2retirer <joueur>   retour a la V1 seule
--   !nv2liste              les comptes de la liste
-- Effet en mode 1 seulement (ark_nv2/sv_liste_blanche.lua) ; les autres joueurs
-- restent sur la V1. Rien n'est ecrit sur les personnages.

local sam, command = sam, sam.command

local PERMISSION = "ark_natures_v2_liste"

local function Dire(ply, texte)
    if sam and sam.player and sam.player.send_message then sam.player.send_message(ply, texte)
    elseif IsValid(ply) then ply:ChatPrint(texte)
    else print(texte) end
end

local function Journal(admin, action, details)
    if ARK_STAFF_LOGS and ARK_STAFF_LOGS.Add then
        ARK_STAFF_LOGS.Add(IsValid(admin) and admin or nil, action, {}, tostring(details or ""))
    end
    print(string.format("[Natures V2] %s par %s : %s", action,
        IsValid(admin) and (admin:Nick() .. " " .. admin:SteamID64()) or "console", tostring(details or "")))
end

local function Pret(ply)
    local N = ARK_NV2
    if not N or not N.ListeAjouter then Dire(ply, "[Natures V2] Liste blanche indisponible.") return nil end
    return N
end

local function NoteMode(N)
    if N.MODE == 1 then return "" end
    return " (enregistre ; sans effet tant que l'interrupteur n'est pas en mode 1 : il est en mode " .. tostring(N.MODE) .. ")"
end

command.set_category("Arkaia")

command.new("nv2ajouter")
    :Aliases("naturesv2ajouter")
    :SetPermission(PERMISSION, "superadmin")
    :Help("Natures V2 (mode dev) : donne a ce joueur toutes les techniques V2, a tous les niveaux, sur tous ses personnages. Les autres joueurs restent sur la V1.")
    :AddArg("ark_steamid64", { hint = "joueur", allow_higher_target = true })
    :OnExecute(function(ply, sid)
        local N = Pret(ply) if not N then return end
        local ok, deja = N.ListeAjouter(sid, IsValid(ply) and ply:SteamID64() or "console")
        if not ok then Dire(ply, "[Natures V2] SteamID64 invalide.") return end
        if deja then Dire(ply, "[Natures V2] " .. sid .. " est deja sur la liste." .. NoteMode(N)) return end
        Journal(ply, "Natures V2 : ajout a la liste blanche", sid)
        Dire(ply, "[Natures V2] " .. sid .. " ajoute : techniques V2 dans son menu de combat." .. NoteMode(N))
    end)
:End()

command.new("nv2retirer")
    :Aliases("naturesv2retirer")
    :SetPermission(PERMISSION, "superadmin")
    :Help("Natures V2 (mode dev) : retire ce joueur de la liste blanche ; il revient a la V1 seule.")
    :AddArg("ark_steamid64", { hint = "joueur", allow_higher_target = true })
    :OnExecute(function(ply, sid)
        local N = Pret(ply) if not N then return end
        if not N.ListeRetirer(sid) then Dire(ply, "[Natures V2] " .. tostring(sid) .. " n'est pas sur la liste.") return end
        Journal(ply, "Natures V2 : retrait de la liste blanche", sid)
        Dire(ply, "[Natures V2] " .. sid .. " retire de la liste : V1 seule.")
    end)
:End()

command.new("nv2liste")
    :Aliases("naturesv2liste")
    :SetPermission(PERMISSION, "superadmin")
    :Help("Natures V2 (mode dev) : les comptes de la liste blanche.")
    :OnExecute(function(ply)
        local N = Pret(ply) if not N then return end
        local lignes = {}
        for sid, r in pairs(N.Liste or {}) do
            local enLigne = player.GetBySteamID64 and player.GetBySteamID64(sid)
            local nom = IsValid(enLigne) and enLigne:Nick() or (r.nom ~= "" and r.nom or "?")
            lignes[#lignes + 1] = string.format("%s  %s  (ajoute le %s)", sid, nom, tostring(r.date or "?"))
        end
        table.sort(lignes)
        Dire(ply, "[Natures V2] Liste blanche : " .. #lignes .. " compte(s)." .. NoteMode(N))
        for _, l in ipairs(lignes) do Dire(ply, "  " .. l) end
    end)
:End()

