-- oink.industries
-- lua source: addons/sreport/lua/s_report/core/sh_sreport.lua
sReport = sReport or {}
sReport.NWVals = sReport.NWVals or {}
sReport.RelationsUnderstanding = {"blocked", "requested", "friend"}
sReport.RelationsUnderstandingReverse = {}

for k,v in ipairs(sReport.RelationsUnderstanding) do
    sReport.RelationsUnderstandingReverse[v] = k
end

sReport.SetNetVar = function(ply, var, val)
    sReport.NWVals[ply] = sReport.NWVals[ply] or {}

    sReport.NWVals[ply][var] = val != "" and val or nil

    if SERVER then
        net.Start("sReport:Networking")
        net.WriteUInt(3, 2)
        net.WriteUInt(3, 3)
        net.WriteEntity(ply)
        net.WriteString(var)
        net.WriteUInt(val, 32)
        net.Broadcast()
    end

    hook.Run("sR:ChangedNWVar", ply, var, val)
end

sReport.GetNetVar = function(ply, var)
    if !IsValid(ply) then return end
    sReport.NWVals[ply] = sReport.NWVals[ply] or {}

    return sReport.NWVals[ply][var]
end

sReport.getPoints = function(reports, sits, reportsCompleted, sitsCompleted, thumbUps, thumbDowns)
    reports, sits, reportsCompleted, sitsCompleted, thumbUps, thumbDowns = reports or 0, sits or 0, reportsCompleted or 0, sitsCompleted or 0, thumbUps or 0, thumbDowns or 0
    local points = 0

    points = points + reports + sits
    points = points + ((sitsCompleted + reportsCompleted + thumbUps) * 5)
    points = points - (thumbDowns * 5)

    return points
end

sReport.hasSitPerms = function(ply, sit_id)
    local creator

    local sit = sReport.sits[sit_id]

    if !sit then return false end

    for k,v in ipairs(sit) do
        if v.creator then creator = v.sid64 break end
    end

    return sReport.HasPermission(ply, "sReport_Sit") and (!creator or creator == ply:SteamID64())
end

-- Renvoie le droit effectif du joueur pour le privilege demande.
sReport.HasPermission = function(ply, perm)
    local groups = sReport.config.permissions[perm]
    if !groups or !IsValid(ply) or !ply:IsPlayer() or ply:IsBot() then return false end

    local jobs = (sReport.config.permission_jobs or {})[perm]
    local job = jobs and ply.getJobTable and ply:getJobTable()
    if job and jobs[job.command] == true then return true end

    if CAMI and isfunction(CAMI.PlayerHasAccess) then
        local allowed = false
        CAMI.PlayerHasAccess(ply, perm, function(hasAccess)
            allowed = hasAccess == true
        end, nil, {Fallback = groups["*"] and "user" or "superadmin"})
        return allowed
    end

    local groupAccess = groups[ply:GetUserGroup()]
    if groupAccess != nil then return groupAccess == true end
    return groups["*"] == true
end

timer.Simple(3, function()
    local cami = _G.CAMI
    if !cami or !isfunction(cami.RegisterPrivilege) then return end

    for privilege, groups in pairs(sReport.config.permissions) do
        cami.RegisterPrivilege({Name = privilege, MinAccess = groups["*"] and "user" or "superadmin"})
    end
end)

