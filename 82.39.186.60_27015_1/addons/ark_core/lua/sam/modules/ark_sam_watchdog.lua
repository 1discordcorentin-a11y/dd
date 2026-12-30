-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_watchdog.lua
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
-- Commande SAM : unsuspend <staff sanctionné>
--
-- La surveillance retire le rang d'un staff qui franchit le seuil d'abus. Pour
-- annuler, il fallait connaître son SteamID64 ET une commande console dont
-- personne ne se souvenait. Ici, la liste des sanctionnés se déroule dans le
-- menu : on choisit, on valide, le rang d'origine est rendu.
--
-- POURQUOI LA LISTE EST UNE TABLE MUTÉE EN PLACE
--   Les options d'un dropdown SAM sont lues dans son DoClick (voir
--   sam/command/arguments/dropdown.lua) — donc au moment où le gérant ouvre la
--   liste, pas au chargement du module. Une table dont on remplace le CONTENU
--   se met donc à jour toute seule ; la réaffecter, en revanche, laisserait le
--   dropdown sur l'ancienne référence, vide à vie.
--
--   Corollaire : ce fichier ne fait JAMAIS `OPT = {...}`, seulement
--   table.Empty + remplissage.

if SAM_LOADED then return end

local sam, command = sam, sam.command

-- Une entrée par staff sanctionné : "Pseudo | rang perdu | steamid64".
-- Le SteamID est dans le libellé parce que c'est la seule donnée qui revient
-- au serveur : le dropdown ne transmet que la chaîne choisie.
local OPT_SUSPENDUS = {}

if SERVER then
    util.AddNetworkString("ARK_SEC_SuspendList")

    local function buildList()
        local out = {}
        local src = ARK_STAFF_WATCHDOG and ARK_STAFF_WATCHDOG.Demoted or {}
        for sid, d in pairs(src) do
            out[#out + 1] = string.format("%s | %s | %s",
                tostring(d.nick or "?"), tostring(d.rank or "?"), tostring(sid))
        end
        table.sort(out)
        return out
    end

    -- Envoyée aux superadmins : eux seuls peuvent lever une sanction, inutile
    -- d'arroser le serveur avec la liste des staff punis.
    function ARK_SEC_BroadcastSuspendList(ply)
        local list = buildList()

        net.Start("ARK_SEC_SuspendList")
            net.WriteUInt(#list, 8)
            for i = 1, #list do net.WriteString(list[i]) end

        if IsValid(ply) then
            net.Send(ply)
        else
            local dest = {}
            for _, p in ipairs(player.GetAll()) do
                if p:IsSuperAdmin() then dest[#dest + 1] = p end
            end
            if #dest == 0 then net.Abort() return end
            net.Send(dest)
        end
    end

    -- À l'arrivée : un gérant qui se connecte doit voir la liste sans rien faire.
    hook.Add("PlayerInitialSpawn", "ARK_SEC_SuspendListOnJoin", function(ply)
        timer.Simple(8, function()
            if IsValid(ply) and ply:IsSuperAdmin() then ARK_SEC_BroadcastSuspendList(ply) end
        end)
    end)
else
    net.Receive("ARK_SEC_SuspendList", function()
        -- CONTENU remplacé, référence conservée (voir l'en-tête).
        table.Empty(OPT_SUSPENDUS)
        local n = net.ReadUInt(8)
        for i = 1, n do OPT_SUSPENDUS[i] = net.ReadString() end
    end)
end

command.set_category("Arkaia")

command.new("unsuspend")
    :Aliases("arkunsuspend", "ark_unsuspend")
    :SetPermission("ark_sec_unsuspend", "superadmin")
    :Help("Annule une sanction de la surveillance et rend au staff le rang qui lui avait ete retire.")
    :AddArg("dropdown", { hint = "staff sanctionne", options = OPT_SUSPENDUS })
    :OnExecute(function(ply, entree)
        if not SERVER then return end

        local function repondre(msg)
            if IsValid(ply) then
                ply:ChatPrint("[SURVEILLANCE] " .. msg)
            else
                print("[SURVEILLANCE] " .. msg)
            end
        end

        if not (ARK_STAFF_WATCHDOG and ARK_STAFF_WATCHDOG.Unsuspend) then
            repondre("Systeme de surveillance indisponible.")
            return
        end

        -- Le dropdown n'impose rien a l'execution : on ne fait confiance qu'au
        -- SteamID extrait, et c'est Unsuspend qui verifie qu'une sanction existe.
        local sid = string.match(tostring(entree or ""), "(7656%d+)%s*$")
        if not sid then
            repondre("Aucun staff sanctionne selectionne.")
            return
        end

        local ok, msg = ARK_STAFF_WATCHDOG.Unsuspend(sid)
        repondre(tostring(msg))

        if ok then
            if ARK_STAFF_WATCHDOG.Log then
                ARK_STAFF_WATCHDOG.Log(IsValid(ply) and ply or nil, "WATCHDOG_UNSUSPEND",
                    "levee manuelle depuis le menu : " .. sid)
            end
            ARK_SEC_BroadcastSuspendList()
        end
    end)
:End()

