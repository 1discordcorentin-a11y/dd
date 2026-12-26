-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_net.lua
--[[ LimuleLib v2 — wrapper réseau.
     Simplifie net.* et ajoute nativement cooldowns, rate-limit et validation
     d'interaction côté serveur. Aucune connaissance du jeu. ]]

LimuleLib = LimuleLib or {}
LimuleLib.Net = LimuleLib.Net or {}
LimuleLib.Net.Registry = LimuleLib.Net.Registry or {}
LimuleLib.Net.LastSent = LimuleLib.Net.LastSent or {}
LimuleLib.Net.ReceiveCooldowns = LimuleLib.Net.ReceiveCooldowns or {}
LimuleLib.Net.RateLimits = LimuleLib.Net.RateLimits or {}

function LimuleLib.Net.Register(name)
    if not name or name == "" then
        ErrorNoHalt("[LimuleLib] [Net] Tentative d'enregistrement d'un net string vide.\n")
        return
    end
    LimuleLib.Net.Registry[name] = true
    if SERVER then util.AddNetworkString(name) end
end

-- Démarre un net message ; `cooldown` (s) limite la cadence d'envoi locale.
-- Retourne false si le cooldown est encore actif (le message ne part pas).
function LimuleLib.Net.Start(name, cooldown)
    if cooldown and cooldown > 0 then
        local last = LimuleLib.Net.LastSent[name] or 0
        if CurTime() < last + cooldown then return false end
        LimuleLib.Net.LastSent[name] = CurTime()
    end
    net.Start(name)
    return true
end

-- Vérifie qu'un joueur a le droit d'interagir avec une entité (classe + distance²).
function LimuleLib.Net.ValidateInteraction(ply, ent, expectedClass, maxDistSq)
    if not SERVER then return false end
    if not IsValid(ply) or not IsValid(ent) then return false end

    if expectedClass then
        if istable(expectedClass) then
            local matched = false
            for _, class in ipairs(expectedClass) do
                if ent:GetClass() == class then matched = true break end
            end
            if not matched then return false end
        elseif ent:GetClass() ~= expectedClass then
            return false
        end
    end

    if maxDistSq and ply:GetPos():DistToSqr(ent:GetPos()) > maxDistSq then
        return false
    end

    return true
end

-- options serveur : AdminOnly, MustBeAlive, Cooldown, NotifyCooldown, RateLimit, RateLimitWindow
function LimuleLib.Net.Receive(name, options, callback)
    options = options or {}

    net.Receive(name, function(len, ply)
        if SERVER and IsValid(ply) then
            if options.AdminOnly and not ply:IsAdmin() then return end
            if options.MustBeAlive and not ply:Alive() then return end

            local steamID = ply:SteamID()
            local now = CurTime()

            if options.Cooldown then
                local store = LimuleLib.Net.ReceiveCooldowns[name] or {}
                LimuleLib.Net.ReceiveCooldowns[name] = store
                local last = store[steamID] or 0
                if now < last + options.Cooldown then
                    if options.NotifyCooldown and LimuleLib.Notify then
                        local left = math.ceil((last + options.Cooldown) - now)
                        LimuleLib.Notify(ply, "Veuillez patienter " .. left .. "s.", LIMULE_NOTIFY_ERROR, 2)
                    end
                    return
                end
                store[steamID] = now
            end

            if options.RateLimit then
                local window = options.RateLimitWindow or 1
                local store = LimuleLib.Net.RateLimits[name] or {}
                LimuleLib.Net.RateLimits[name] = store
                store[steamID] = store[steamID] or { count = 0, reset = now + window }
                local rl = store[steamID]
                if now > rl.reset then
                    rl.count = 0
                    rl.reset = now + window
                end
                rl.count = rl.count + 1
                if rl.count > options.RateLimit then return end
            end
        end

        -- Isolé : une erreur dans un handler net est remontée proprement, sans planter.
        LimuleLib.SafeCall("net:" .. name, callback, len, ply)
    end)
end

if SERVER then
    function LimuleLib.Net.Send(target)
        if not target then net.Broadcast() else net.Send(target) end
    end
else
    function LimuleLib.Net.SendServer()
        net.SendToServer()
    end
end

-- Nettoyage des tables cooldown/rate-limit à la déconnexion (évite l'accumulation infinie).
if SERVER then
    hook.Add("PlayerDisconnected", "LimuleLib.Net.CleanOnLeave", function(ply)
        local steamID = ply:SteamID()
        for _, store in pairs(LimuleLib.Net.RateLimits) do store[steamID] = nil end
        for _, store in pairs(LimuleLib.Net.ReceiveCooldowns) do store[steamID] = nil end
    end)
end

