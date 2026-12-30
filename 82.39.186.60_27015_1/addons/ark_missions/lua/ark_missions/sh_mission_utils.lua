-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/sh_mission_utils.lua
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

ARK_MISSIONS = ARK_MISSIONS or {}

function ARK_MISSIONS.FormatTime(seconds)
    if not seconds or seconds <= 0 then
        return "Disponible"
    end

    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = seconds % 60

    if hours > 0 then
        return string.format("%dh %02dm", hours, minutes)
    elseif minutes > 0 then
        return string.format("%dm %02ds", minutes, secs)
    else
        return string.format("%ds", secs)
    end
end

function ARK_MISSIONS.GetMissionConfig(mission_id)
    return ARK_MISSIONS.Config and ARK_MISSIONS.Config[mission_id]
end

function ARK_MISSIONS.GetAllMissions()
    return ARK_MISSIONS.Config or {}
end

function ARK_MISSIONS.ValidateMissionID(mission_id)
    return ARK_MISSIONS.Config and ARK_MISSIONS.Config[mission_id] ~= nil
end

function ARK_MISSIONS.Distance2D(pos1, pos2)
    local dx = pos1.x - pos2.x
    local dy = pos1.y - pos2.y
    return math.sqrt(dx * dx + dy * dy)
end

function ARK_MISSIONS.IsInRadius(plyPos, targetPos, radius)
    return ARK_MISSIONS.Distance2D(plyPos, targetPos) <= radius
end

function ARK_MISSIONS.GetNextBoardResetTime()
    local interval = ARK_MISSIONS.BOARD_RESET_INTERVAL or 1200
    local now = os.time()
    local d = os.date("*t", now)
    local sod = os.time({
        year = d.year,
        month = d.month,
        day = d.day,
        hour = 0,
        min = 0,
        sec = 0,
        isdst = d.isdst
    })
    local elapsed = now - sod
    local idx = math.floor(elapsed / interval)
    return sod + (idx + 1) * interval
end

function ARK_MISSIONS.GetSecondsUntilBoardRefresh()
    local nextT = ARK_MISSIONS.GetNextBoardResetTime()
    return math.max(0, nextT - os.time())
end

function ARK_MISSIONS.GetMissionTimeLimitSec(mission_id)
    local cfg = ARK_MISSIONS.GetMissionConfig(mission_id)
    local sec = cfg and cfg.mission_time_limit_sec
    if sec and tonumber(sec) and tonumber(sec) > 0 then
        return tonumber(sec)
    end
    return ARK_MISSIONS.DEFAULT_MISSION_TIME_LIMIT_SEC or ARK_MISSIONS.BOARD_RESET_INTERVAL or 1200
end

function ARK_MISSIONS.GetGradeOrderIndex(gradeKey)
    if not gradeKey or not ARK_GRADES_ORDERED then return 0 end
    for i, g in ipairs(ARK_GRADES_ORDERED) do
        if g == gradeKey then return i end
    end
    return 0
end

print("[ARK MISSIONS] Utilitaires chargés")

