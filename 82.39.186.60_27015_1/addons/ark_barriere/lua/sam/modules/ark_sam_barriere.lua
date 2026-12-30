-- oink.industries
-- lua source: addons/ark_barriere/lua/sam/modules/ark_sam_barriere.lua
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

-- Module SAM « Barriere » : arme / desarme l'alerte d'intrusion d'un village.
-- L'execution reste 100% serveur-autoritaire (ARK_BARRIERE.SetActive) ; ce fichier
-- ne fait que router le menu SAM vers ce helper.

if SAM_LOADED then return end

local sam, command = sam, sam.command

local STATE_ON  = "on"
local STATE_OFF = "off"

-- Table d'options PERSISTANTE passee a AddArg : SAM garde la reference et relit
-- arg.options au clic. Les villages viennent de ARK_COORDS.BarrierZones (via
-- ARK_BARRIERE.GetVillages), qui n'existe pas encore quand ce module est charge —
-- on ne fige donc rien, on remplit la table EN PLACE a InitPostEntity.
local OPT_VILLAGES = {}

local function refillOptions()
    for i = #OPT_VILLAGES, 1, -1 do OPT_VILLAGES[i] = nil end

    if not (ARK_BARRIERE and ARK_BARRIERE.GetVillages) then return end
    for _, village in ipairs(ARK_BARRIERE.GetVillages()) do
        OPT_VILLAGES[#OPT_VILLAGES + 1] = village
    end
end

refillOptions()
hook.Add("InitPostEntity", "ARK_Barriere_SAM_FillOptions", refillOptions)

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    end
end

command.set_category("Arkaia")

command.new("barriere")
    :Aliases("arkbarriere", "ark_barriere")
    :SetPermission("ark_barriere", "admin")
    :Help("Arme ou desarme l'alerte de barriere d'un village. Le grade prevenu se regle au bureau des Kages, categorie Barriere.")
    :AddArg("dropdown", { hint = "village", options = OPT_VILLAGES })
    :AddArg("dropdown", { hint = "etat", options = { STATE_ON, STATE_OFF } })
    :OnExecute(function(ply, village, state)
        if not SERVER then return end
        if not (ARK_BARRIERE and ARK_BARRIERE.SetActive) then
            arkMsg(ply, "[BARRIERE] Systeme de barriere indisponible.")
            return
        end

        -- Le dropdown SAM n'impose pas ses options a l'execution : on revalide tout
        -- cote serveur (village connu + etat attendu).
        state = string.lower(string.Trim(tostring(state or "")))
        if state ~= STATE_ON and state ~= STATE_OFF then
            arkMsg(ply, "[BARRIERE] Etat invalide : utilise « " .. STATE_ON .. " » ou « " .. STATE_OFF .. " ».")
            return
        end

        local who = IsValid(ply) and (ply:Nick() .. " / " .. ply:SteamID()) or "console"
        local ok, msg = ARK_BARRIERE.SetActive(village, state == STATE_ON, who)
        arkMsg(ply, "[BARRIERE] " .. (msg or (ok and "OK" or "Echec.")))
    end)
:End()

command.new("barriere_statut")
    :Aliases("arkbarrierestatut")
    :SetPermission("ark_barriere", "admin")
    :Help("Affiche l'etat de l'alerte de chaque barriere de village.")
    :OnExecute(function(ply)
        if not SERVER then return end
        if not (ARK_BARRIERE and ARK_BARRIERE.StatusLines) then
            arkMsg(ply, "[BARRIERE] Systeme de barriere indisponible.")
            return
        end

        local lines = ARK_BARRIERE.StatusLines()
        if #lines == 0 then
            arkMsg(ply, "[BARRIERE] Aucune barriere configuree sur cette map.")
            return
        end

        arkMsg(ply, "[BARRIERE] === Etat des barrieres ===")
        for _, l in ipairs(lines) do arkMsg(ply, "  " .. l) end
    end)
:End()

