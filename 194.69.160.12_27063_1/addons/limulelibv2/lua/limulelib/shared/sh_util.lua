-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_util.lua
--[[ LimuleLib v2 — utilitaires & vérifications.
     Helpers pour éliminer le boilerplate récurrent (validation, distance,
     nettoyage, cooldowns, format). ]]

LimuleLib = LimuleLib or {}
LimuleLib.Validation = LimuleLib.Validation or {}

local function toPos(v)
    if isvector(v) then return v end
    if IsValid(v) then return v:GetPos() end
    return nil
end

-- === Joueurs ===============================================================

-- Entité valide + est bien un joueur.
function LimuleLib.IsValidPlayer(ply)
    return IsValid(ply) and ply:IsPlayer()
end

-- Vérifie d'un coup les conditions de base d'un joueur.
-- opts = { alive = true, admin = true, perm = "ma.permission" }
function LimuleLib.VerifyPlayer(ply, opts)
    if not IsValid(ply) or not ply:IsPlayer() then return false end

    opts = opts or {}
    if opts.alive and not ply:Alive() then return false end
    if opts.admin and not ply:IsAdmin() then return false end
    if opts.perm and not LimuleLib.HasPermission(ply, opts.perm) then return false end

    return true
end

-- Liste des joueurs dans un rayon autour d'une position.
function LimuleLib.GetPlayersInRadius(pos, radius)
    local out, r2 = {}, radius * radius
    for _, ply in ipairs(player.GetAll()) do
        if ply:GetPos():DistToSqr(pos) <= r2 then
            out[#out + 1] = ply
        end
    end
    return out
end

-- === Entités ===============================================================

-- Vérifie une entité. opts = { class = "x" | { ... }, notPlayer = true }
function LimuleLib.VerifyEntity(ent, opts)
    if not IsValid(ent) then return false end

    opts = opts or {}
    if opts.notPlayer and ent:IsPlayer() then return false end

    if opts.class then
        local c = ent:GetClass()
        if istable(opts.class) then
            if not table.HasValue(opts.class, c) then return false end
        elseif c ~= opts.class then
            return false
        end
    end

    return true
end

local removeCounter = 0

-- Appelle fn(ent) quand cette entité est retirée.
function LimuleLib.OnEntityRemoved(ent, fn)
    if not IsValid(ent) then return end
    removeCounter = removeCounter + 1
    ent:CallOnRemove("LimuleLib.OnRemoved." .. removeCounter, fn)
end

-- === Monde / distance ======================================================

-- Vrai si a et b sont à moins de `dist` l'un de l'autre. a/b = entité ou Vector.
function LimuleLib.WithinDist(a, b, dist)
    a, b = toPos(a), toPos(b)
    if not a or not b then return false end
    return a:DistToSqr(b) <= dist * dist
end

-- Trace depuis les yeux du joueur (ce qu'il regarde). Retourne le résultat de trace.
function LimuleLib.EyeTrace(ply, dist, filter)
    if not IsValid(ply) then return end
    local startPos = ply:EyePos()
    return util.TraceLine({
        start = startPos,
        endpos = startPos + ply:GetAimVector() * (dist or 8000),
        filter = filter or ply,
    })
end

-- === Nettoyage joueur ======================================================

-- Enregistre une fonction de nettoyage appelée quand un joueur "disparaît".
-- Par défaut : mort + déconnexion. Passe ta propre liste d'events au besoin.
--   LimuleLib.OnPlayerCleanup("MonSystem", fn, { "PlayerLeaveVehicle", "PlayerDeath", "PlayerDisconnected" })
function LimuleLib.OnPlayerCleanup(id, fn, events)
    events = events or { "PlayerDeath", "PlayerDisconnected" }
    for _, event in ipairs(events) do
        hook.Add(event, "LimuleLib.Cleanup." .. id, function(ply)
            -- Sur ces events, le 1er argument est le joueur concerné.
            if IsValid(ply) and ply:IsPlayer() then fn(ply) end
        end)
    end
end

function LimuleLib.RemovePlayerCleanup(id, events)
    events = events or { "PlayerDeath", "PlayerDisconnected", "PlayerLeaveVehicle" }
    for _, event in ipairs(events) do
        hook.Remove(event, "LimuleLib.Cleanup." .. id)
    end
end

-- === Cooldowns =============================================================

local cooldowns = {}

-- Vrai si l'action est permise (et (re)démarre le cooldown), false sinon.
-- `key` est libre : souvent ply:SteamID64() .. "_action".
function LimuleLib.Cooldown(key, duration)
    local now = CurTime()
    if (cooldowns[key] or 0) > now then return false end
    cooldowns[key] = now + duration
    return true
end

-- Temps restant (s) avant que la clé soit de nouveau prête (0 si prête).
function LimuleLib.CooldownLeft(key)
    return math.max(0, (cooldowns[key] or 0) - CurTime())
end

-- === Cadence (throttle / debounce) =========================================

-- Throttle : enveloppe fn pour qu'elle ne tourne qu'une fois toutes les
-- `interval` secondes au maximum (1er appel immédiat, les appels en trop
-- sont ignorés). Idéal anti-spam / sauvegardes répétées.
--   local save = LimuleLib.Throttle(2, function(ply) ... end)
function LimuleLib.Throttle(interval, fn)
    local nextRun = 0
    return function(...)
        local now = CurTime()
        if now < nextRun then return end
        nextRun = now + interval
        return fn(...)
    end
end

local debounceCounter = 0

-- Debounce : enveloppe fn pour qu'elle ne tourne que `delay` secondes APRÈS
-- le dernier appel (chaque appel relance le compte à rebours). fn reçoit les
-- arguments du dernier appel. Idéal "attendre que ça se calme" (UI, recherche).
--   local refresh = LimuleLib.Debounce(0.3, rebuildHUD)
function LimuleLib.Debounce(delay, fn)
    debounceCounter = debounceCounter + 1
    local id = "LimuleLib.Debounce." .. debounceCounter
    return function(...)
        local args = { ... }
        timer.Create(id, delay, 1, function() fn(unpack(args)) end)
    end
end

-- === Texte / format ========================================================

-- Vérifie qu'un texte respecte longueur (min/max) + pattern optionnel.
function LimuleLib.Validation.IsValidText(text, min, max, pattern)
    if type(text) ~= "string" then return false end

    local len = string.len(text)
    if len < (min or 1) then return false end
    if len > (max or 255) then return false end
    if pattern and not string.match(text, pattern) then return false end

    return true
end

-- 3661 -> "1h 01m". Affiche l'unité la plus pertinente.
function LimuleLib.FormatTime(seconds)
    seconds = math.max(0, math.floor(seconds))
    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local s = seconds % 60

    if h > 0 then return string.format("%dh %02dm", h, m) end
    if m > 0 then return string.format("%dm %02ds", m, s) end
    return s .. "s"
end

-- === Debug =================================================================

-- Nom de la fonction appelante (pratique pour le debug).
function LimuleLib.GetFunctionName()
    local info = debug.getinfo(2, "n")
    return info and info.name or "Inconnue"
end

