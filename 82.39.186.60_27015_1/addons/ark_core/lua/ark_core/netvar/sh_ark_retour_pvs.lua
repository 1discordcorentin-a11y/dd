-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/netvar/sh_ark_retour_pvs.lua
-- QUI REVIENT A L'ECRAN SE REDEMANDE EN UN SEUL MESSAGE (16/12/2026).
--
-- Le moteur ne dit rien de ce qu'un joueur a fait pendant qu'il etait hors du
-- champ : il faut redemander ses variables (ARK_NV), sa pose, ses signes... Dix
-- systemes le faisaient chacun de leur cote, un message par joueur et par
-- systeme. Releve en decembre : 83 % du temps des dix messages recus les plus couteux, et un
-- joueur qui arrivait dans la foule pouvait depasser le plafond commun.
--
-- Ici, le client dit une fois « ces joueurs-la sont revenus », et le serveur
-- fait repondre chaque systeme inscrit :
--
--   ARK_RETOUR_PVS = ARK_RETOUR_PVS or { ecouteurs = {} }
--   ARK_RETOUR_PVS.ecouteurs.MonSysteme = function(cl, joueur) ... end   -- serveur : repond a `cl`, ou ne fait rien
--
-- `ark_retour_pvs_groupe 0` rend les anciennes demandes, sans redemarrer.
ARK_RETOUR_PVS = ARK_RETOUR_PVS or {}
local R = ARK_RETOUR_PVS
R.ecouteurs = R.ecouteurs or {}

local NET = "ARK_RetourPvs"
local cvGroupe = CreateConVar("ark_retour_pvs_groupe", "1", FCVAR_REPLICATED,
    "1 = une seule demande pour les joueurs qui reviennent a l'ecran, 0 = une par systeme (secours)", 0, 1)
function R.Actif() return cvGroupe:GetBool() end

-- Deux vagues :
--   RETOUR        tous les systemes ;
--   CONFIRMATION  ARK_NV seul, 2,5 s plus tard : le serveur ne comptait peut-etre pas encore ce client dans le champ
--                 du joueur, et n'a alors rendu que les variables diffusees a tous.
local RETOUR, CONFIRMATION = 0, 1

if SERVER then
    util.AddNetworkString(NET)
    ARK_NET_ANTISPAM.SENSITIVE_MESSAGES[NET] =
        { cooldown = 0.04, rafale = 40, max_per_minute = 1500, exploit_penalty = 0, hors_rafale = true }

    -- Cent joueurs teleportes ensemble = 10 000 paires a traiter : au-dela de ce budget, la suite passe au tick suivant.
    local BUDGET = 0.003
    -- s : une meme paire ne se redemande pas plus vite. Le client espace ses demandes de 1 s ; si la premiere arrive en
    -- retard, la seconde parait trop proche : la marge est large, sinon la pose effacee a la sortie ne revient pas.
    local PAIRE = 0.4

    local vus = setmetatable({}, { __mode = "k" })   -- [client][index + 256 * vague] = heure ou la paire repasse
    local file, tete, queue = {}, 1, 0
    local tick, depense = -1, 0
    local S = { messages = 0, paires = 0, ms = 0, attente = 0 }

    local function Repondre(cl, ent, vague)
        if not IsValid(cl) or not IsValid(ent) then return end
        for nom, fn in pairs(R.ecouteurs) do
            if vague == RETOUR or nom == "ARK_NV" then
                local ok, err = pcall(fn, cl, ent)   -- un systeme en panne ne prive pas les autres
                if not ok then ErrorNoHaltWithStack("[ARK_RETOUR_PVS] " .. nom .. " : " .. tostring(err) .. "\n") end
            end
        end
    end

    local function Vider()
        local t = engine.TickCount()
        if t ~= tick then tick, depense = t, 0 end
        while tete <= queue and depense < BUDGET do
            local d = file[tete]
            file[tete] = nil
            tete = tete + 1
            local t0 = SysTime()
            Repondre(d[1], d[2], d[3])
            local dt = SysTime() - t0
            depense = depense + dt
            S.ms = S.ms + dt * 1000
        end
        if tete > queue then tete, queue = 1, 0 end
    end
    hook.Add("Think", "ARK_RetourPvs", function()
        if tete <= queue then Vider() end
    end)

    ARK_NET_ANTISPAM.Receive(NET, function(_, ply)
        if not IsValid(ply) then return end
        local vague = net.ReadUInt(2)
        if vague > CONFIRMATION then return end
        local deja = vus[ply]
        if not deja then deja = {} vus[ply] = deja end
        local t = SysTime()
        S.messages = S.messages + 1
        for _ = 1, math.min(net.ReadUInt(8), game.MaxPlayers()) do
            local i = net.ReadUInt(8)
            local ent = Entity(i)
            local cle = i + 256 * vague
            if IsValid(ent) and ent:IsPlayer() and (deja[cle] or 0) <= t then
                deja[cle] = t + PAIRE
                queue = queue + 1
                file[queue] = { ply, ent, vague }
                S.paires = S.paires + 1
            end
        end
        Vider()
        S.attente = math.max(S.attente, queue - tete + 1)
    end)

    concommand.Add("ark_retour_pvs_etat", function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        local noms = table.GetKeys(R.ecouteurs)
        table.sort(noms)
        print(string.format("[ARK_RETOUR_PVS] %s | %d messages, %d joueurs redemandes, %.1f ms au total, file la plus longue %d | %d systemes : %s",
            R.Actif() and "groupe" or "COUPE", S.messages, S.paires, S.ms, S.attente, #noms, table.concat(noms, ", ")))
    end)
    return
end

local ECART = 1              -- s : entre deux demandes pour le meme joueur ; la seconde attend, elle n'est pas perdue
local CONFIRME = 2.5         -- s : au-dela du delai d'ARK_NV entre deux demandes de la meme paire (2 s)
-- s apres l'arrivee : la resynchro complete d'ARK_NV est finie (2 s, puis 0,04 s par joueur : 8 s a 150). Qui entre en vue
-- avant est redemande a ce moment-la, ARK_NV compris : la resynchro n'a donne ses variables de champ qu'aux joueurs deja vus.
local CHARGEMENT = 10
local pret = math.huge

local attente = { [RETOUR] = {}, [CONFIRMATION] = {} }   -- [vague][joueur] = heure d'envoi
local derniere = setmetatable({}, { __mode = "k" })

local function Vider()
    local t = CurTime()
    local reste = false
    for vague = RETOUR, CONFIRMATION do
        local liste, n = {}, 0
        for ent, des in pairs(attente[vague]) do
            -- reparti entre-temps : son prochain retour le redemandera
            if not IsValid(ent) or ent:IsDormant() then
                attente[vague][ent] = nil
            elseif des <= t then
                attente[vague][ent] = nil
                n = n + 1
                liste[n] = ent
                if vague == RETOUR then
                    derniere[ent] = t
                    attente[CONFIRMATION][ent] = t + CONFIRME
                end
            else
                reste = true
            end
        end
        if n > 0 then
            net.Start(NET)
                net.WriteUInt(vague, 2)
                net.WriteUInt(n, 8)
                for i = 1, n do net.WriteUInt(liste[i]:EntIndex(), 8) end
            net.SendToServer()
        end
    end
    if not reste then timer.Remove(NET) end
end

hook.Add("InitPostEntity", "ARK_RetourPvs", function() pret = CurTime() + CHARGEMENT end)

hook.Add("NotifyShouldTransmit", "ARK_RetourPvs", function(ent, oui)
    if not oui or pret == math.huge or not ent:IsPlayer() or not cvGroupe:GetBool() then return end
    attente[RETOUR][ent] = math.max(CurTime(), pret, (derniere[ent] or -ECART) + ECART)
    if not timer.Exists(NET) then timer.Create(NET, 0.1, 0, Vider) end
end)

