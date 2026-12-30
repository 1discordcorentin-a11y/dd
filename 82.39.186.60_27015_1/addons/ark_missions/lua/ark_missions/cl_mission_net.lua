-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/cl_mission_net.lua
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

if SERVER then return end

ARK_MISSIONS = ARK_MISSIONS or {}
ARK_MISSIONS.Client = ARK_MISSIONS.Client or {}
ARK_MISSIONS.Client.Cooldowns = {}
ARK_MISSIONS.Client.ActiveMission = nil
ARK_MISSIONS.Client.ActiveProgress = {}

--- Le tableau ouvert relit la liste sans se fermer : la feuille choisie, les
--- animations et le tampon restent (cl_mission_menu.lua).
function ARK_MISSIONS.Client.RefreshMissionMenuIfOpen()
    local menu = ARK_MISSIONS.Client.Menu
    if not IsValid(menu) then return end
    if menu.Rafraichir then
        menu:Rafraichir()
    elseif ARK_MISSIONS.Client.OpenMissionMenu then
        ARK_MISSIONS.Client.OpenMissionMenu()
    end
end

--- Previent le tableau, s'il est ouvert, d'une reponse du serveur.
local function Tableau(nom, ...)
    local f = ARK_MISSIONS.Client[nom]
    if f then return f(...) end
end

--- La balise des missions de terrain relit l'etat a chaque message recu.
local function MajTerrain()
    local T = ARK_MISSIONS.Client.Terrain
    if T and T.Rafraichir then T.Rafraichir() end
end

net.Receive("ARK_Mission_List", function()
    ARK_MISSIONS.Client.Cooldowns = net.ReadTable()

    local hasActiveMission = net.ReadBool()
    if hasActiveMission then
        local mission_id = net.ReadString()
        local progress = net.ReadTable()
        -- secondes avant expiration, pour le chrono du tableau (0 : inconnu)
        local reste = net.ReadUInt(16)

        ARK_MISSIONS.Client.ActiveMission = mission_id
        ARK_MISSIONS.Client.ActiveProgress = progress
        ARK_MISSIONS.Client.MissionData = { progress = progress }
        ARK_MISSIONS.Client.ActiveFinA = reste > 0 and (RealTime() + reste) or nil
    else
        ARK_MISSIONS.Client.ActiveMission = nil
        ARK_MISSIONS.Client.ActiveProgress = {}
        ARK_MISSIONS.Client.MissionData = nil
        ARK_MISSIONS.Client.ActiveFinA = nil
    end

    if ARK_MISSIONS.Client.RefreshBoard then
        ARK_MISSIONS.Client.RefreshBoard()
    end
    ARK_MISSIONS.Client.RefreshMissionMenuIfOpen()
    MajTerrain()
end)

net.Receive("ARK_Mission_Started", function()
    local mission_id = net.ReadString()

    ARK_MISSIONS.Client.ActiveMission = mission_id
    ARK_MISSIONS.Client.ActiveProgress = {}
    ARK_MISSIONS.Client.MissionData = { progress = {} }

    local config = ARK_MISSIONS.GetMissionConfig(mission_id)
    if config then
        chat.AddText(Color(100, 255, 100), "✅ Mission démarrée: ", Color(255, 255, 255), config.name)
    end
    Tableau("OnMissionStarted", mission_id)
    MajTerrain()
end)

net.Receive("ARK_Mission_Progress", function()
    ARK_MISSIONS.Client.ActiveProgress = net.ReadTable()
    ARK_MISSIONS.Client.MissionData = { progress = ARK_MISSIONS.Client.ActiveProgress }

    if ARK_MISSIONS.Client.RefreshTracker then
        ARK_MISSIONS.Client.RefreshTracker()
    end
    local menu = ARK_MISSIONS.Client.Menu
    if IsValid(menu) and menu.MajProgression then menu:MajProgression() end
    MajTerrain()
end)

net.Receive("ARK_Mission_Completed", function()
    local mission_id = net.ReadString()
    local rewards = net.ReadTable()

    ARK_MISSIONS.Client.ActiveMission = nil
    ARK_MISSIONS.Client.ActiveProgress = {}
    ARK_MISSIONS.Client.MissionData = nil

    local config = ARK_MISSIONS.GetMissionConfig(mission_id)
    if config then
        chat.AddText(Color(255, 215, 0), "🎉 Mission complétée: ", Color(255, 255, 255), config.name)
        chat.AddText(Color(100, 255, 100), string.format("🎁 Récompenses: %d Ryō, %d XP", rewards.money or 0, rewards.xp or 0))
    end

    surface.PlaySound("ark_sound/level_up.wav")
    Tableau("OnMissionCompleted", mission_id, rewards)
    MajTerrain()

    ARK_MISSIONS.Client.RequestMissionList()
end)

net.Receive("ARK_Mission_Abandoned", function()
    ARK_MISSIONS.Client.ActiveMission = nil
    ARK_MISSIONS.Client.ActiveProgress = {}
    ARK_MISSIONS.Client.MissionData = nil

    chat.AddText(Color(255, 150, 0), "⚠️ Mission abandonnée.")
    Tableau("OnMissionAbandoned")
    MajTerrain()

    ARK_MISSIONS.Client.RequestMissionList()
end)

net.Receive("ARK_Mission_Error", function()
    local message = net.ReadString()
    -- tableau ouvert : le refus s'affiche sous le bouton, pas dans le chat
    if Tableau("OnMissionError", message) == true then return end
    chat.AddText(Color(255, 100, 100), "❌ ", Color(255, 255, 255), message)
end)

net.Receive("ARK_Mission_OpenMenu", function()
    if ARK_MISSIONS.Client.OpenMissionMenu then
        ARK_MISSIONS.Client.OpenMissionMenu()
    end
end)

function ARK_MISSIONS.Client.RequestMissionList()
    net.Start("ARK_Mission_RequestList")
    net.SendToServer()
end

function ARK_MISSIONS.Client.RequestStartMission(mission_id)
    if not mission_id then return end

    net.Start("ARK_Mission_RequestStart")
    net.WriteString(mission_id)
    net.SendToServer()
end

function ARK_MISSIONS.Client.RequestAbandonMission()
    net.Start("ARK_Mission_RequestAbandon")
    net.SendToServer()
end

function ARK_MISSIONS.Client.RequestCompleteMission()
    net.Start("ARK_Mission_RequestComplete")
    net.SendToServer()
end

function ARK_MISSIONS.Client.IsMissionOnCooldown(mission_id)
    local cooldownUntil = ARK_MISSIONS.Client.Cooldowns[mission_id]
    if not cooldownUntil then return false end

    return cooldownUntil > os.time()
end

function ARK_MISSIONS.Client.GetCooldownRemaining(mission_id)
    local cooldownUntil = ARK_MISSIONS.Client.Cooldowns[mission_id]
    if not cooldownUntil then return 0 end

    local remaining = cooldownUntil - os.time()
    return math.max(0, remaining)
end

function ARK_MISSIONS.Client.HasActiveMission()
    return ARK_MISSIONS.Client.ActiveMission ~= nil
end

--- LE CRENEAU DU TABLEAU : une seule mission par fenetre et par personnage,
--- MEME APRES UN ABANDON — sinon on abandonnerait jusqu'a tomber sur la mission
--- la plus facile. Le serveur le range avec les autres delais, sous la cle
--- "__board_global__". Le menu doit le montrer : sans lui, « Accepter » restait
--- cliquable apres un abandon et le serveur refusait sans dire pourquoi.
function ARK_MISSIONS.Client.GetBoardGateRemaining()
    local untilT = ARK_MISSIONS.Client.Cooldowns and ARK_MISSIONS.Client.Cooldowns["__board_global__"]
    if not untilT then return 0 end
    return math.max(0, untilT - os.time())
end

--- Heure du prochain creneau ("17:40"), ou nil si le creneau est libre.
function ARK_MISSIONS.Client.FormatBoardGate()
    local rest = ARK_MISSIONS.Client.GetBoardGateRemaining()
    if rest <= 0 then return nil end
    return os.date("%H:%M", os.time() + rest)
end

hook.Add("InitPostEntity", "ARK_MISSIONS_RequestList", function()
    timer.Simple(2, function()
        ARK_MISSIONS.Client.RequestMissionList()
    end)
end)

-- RAFRAICHISSEMENT DU TABLEAU DE MISSIONS
--
-- Deux defauts se cumulaient, et produisaient l'alerte
-- "[NET-GUARD] ARK_Mission_List spam 31.7/s".
--
-- 1. CHAINES DUPLIQUEES. La chaine se reprogrammait avec un `timer.Simple`
--    ANONYME : impossible a nommer, a annuler, ou a dedupliquer. Or
--    `InitPostEntity` re-declenche a chaque chargement de carte et a chaque
--    reconnexion : chaque passage demarrait une chaine PARALLELE de plus, qui
--    vivait jusqu'a la fin de la session. Un joueur qui s'est reconnecte deux
--    fois demandait donc la liste trois fois plus souvent, indefiniment.
--    -> `timer.Create` NOMME : un timer nomme se remplace lui-meme, la
--    duplication devient structurellement impossible.
--
-- 2. TROUPEAU SYNCHRONISE. La date de reinitialisation du tableau est GLOBALE :
--    tous les clients calculaient donc la meme echeance et se reveillaient dans
--    la meme seconde. Soixante demandes d'un coup, et chacune declenche une
--    requete SQL cote serveur (GetAllCooldowns) sur un worker mysqloo qui les
--    serialise — le vrai cout etait la, pas dans les octets.
--    -> un decalage aleatoire par client etale la vague sur 15 secondes. Le
--    tableau se rafraichit toutes les 20 minutes : un retard de quelques
--    secondes est invisible, une rafale synchronisee ne l'est pas.
local BOARD_CLOCK_TIMER = "ARK_MISSIONS_BoardClock"

local function scheduleBoardClockRefresh()
    local interval = (ARK_MISSIONS.GetSecondsUntilBoardRefresh and ARK_MISSIONS.GetSecondsUntilBoardRefresh()) or 60
    local delay = math.Clamp(interval + 1, 5, (ARK_MISSIONS.BOARD_RESET_INTERVAL or 1200) + 60)

    -- Etalement : 0 a 15 s apres l'echeance, tire par client.
    delay = delay + math.Rand(0, 15)

    timer.Create(BOARD_CLOCK_TIMER, delay, 1, function()
        if ARK_MISSIONS.Client.RequestMissionList then
            ARK_MISSIONS.Client.RequestMissionList()
        end
        scheduleBoardClockRefresh()
    end)
end

hook.Add("InitPostEntity", "ARK_MISSIONS_BoardClockRefresh", function()
    timer.Simple(8, scheduleBoardClockRefresh)
end)

print("[ARK MISSIONS] Client network chargé")

