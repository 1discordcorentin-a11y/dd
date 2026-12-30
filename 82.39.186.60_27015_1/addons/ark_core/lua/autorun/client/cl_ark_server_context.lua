-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_server_context.lua
-- Contexte d'execution des interfaces. Ne contient aucun secret de licence.
if SERVER then return end

ARK_CLIENT_CONTEXT = {}
local ready = false
local receivedAt = nil
local nextNotice = 0
local acceptedStates = { valid = true, grace_offline = true, checking = true }

function ARK_CLIENT_CONTEXT.IsReady()
    if not ready or receivedAt == nil then return false end
    local age = RealTime() - receivedAt
    return age >= 0 and age <= 600
end

function ARK_CLIENT_CONTEXT.AllowUI()
    if ARK_CLIENT_CONTEXT.IsReady() then return true end
    local now = RealTime()
    if now >= nextNotice then
        nextNotice = now + 3
        if notification and notification.AddLegacy then
            notification.AddLegacy("Connexion au serveur en cours de verification. Reessayez dans un instant.", NOTIFY_ERROR, 4)
        end
    end
    return false
end

-- Compatible avec sv_clientsync du kernel. Le booleen est un signal serveur,
-- pas une attestation cryptographique et jamais une autorisation de mutation.
net.Receive("ARK_ENV_CTX_SYNC", function(length)
    if length < 41 or length > 512 then return end
    local ok, allowed, state = pcall(function()
        local value = net.ReadBool()
        local name = net.ReadString()
        net.ReadUInt(32) -- Heure distante : ne doit pas prolonger la validite locale.
        return value, name
    end)
    if not ok then return end
    ready = allowed == true and acceptedStates[state] == true
    receivedAt = RealTime()
end)

