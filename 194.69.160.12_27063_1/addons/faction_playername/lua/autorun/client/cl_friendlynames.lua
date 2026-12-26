-- oink.industries
-- lua source: addons/faction_playername/lua/autorun/client/cl_friendlynames.lua
-- cl_friendlynames.lua
-- Noms RP + Job au-dessus de la tête, uniquement entre joueurs de la même faction.
-- Style propre proche de ton screenshot, sans étoile/icône de job.

if SERVER then return end

include("autorun/sh_friendlynames_config.lua")

-- Nettoyage des anciens hooks du même système / compteur
hook.Remove("PostPlayerDraw", "DrawFriendlyNamesByFaction")
hook.Remove("PostPlayerDraw", "WW2_FriendlyNames")
hook.Remove("PostPlayerDraw", "WW2_DrawFriendlyNames")
hook.Remove("HUDPaint", "DrawFactionCounterForAll")
hook.Remove("HUDPaint", "WW2_DrawFactionCounter")


-- Bloque le TargetID de base GMod/DarkRP quand on vise un joueur
hook.Add("HUDDrawTargetID", "WW2_BlockDefaultTargetID", function()
    return false
end)

hook.Add("InitPostEntity", "WW2_RemoveDarkRPTargetID", function()
    hook.Remove("HUDDrawTargetID", "DarkRP_HUDDrawTargetID")
    hook.Remove("HUDDrawTargetID", "DarkRP_TargetID")
end)

surface.CreateFont("WW2_FN_Name", {
    font = "Montserrat Black",
    size = 42,
    weight = 900,
    antialias = true,
    shadow = false
})

surface.CreateFont("WW2_FN_Job", {
    font = "Montserrat Black",
    size = 25,
    weight = 800,
    antialias = true,
    shadow = false
})

local function GetJobTable(ply)
    if not IsValid(ply) then return nil end

    if ply.getJobTable then
        local ok, job = pcall(ply.getJobTable, ply)
        if ok and job then return job end
    end

    if RPExtraTeams then
        return RPExtraTeams[ply:Team()]
    end

    return nil
end

local function GetCategory(ply)
    local job = GetJobTable(ply)
    return job and job.category or nil
end

local function GetFaction(ply)
    local category = GetCategory(ply)
    if not category or not FriendlyNamesConfig or not FriendlyNamesConfig.FactionCategories then return nil end

    for faction, categories in pairs(FriendlyNamesConfig.FactionCategories) do
        if faction ~= "neutral" and categories[category] then
            return faction
        end
    end

    return nil
end

local function IsNeutral(ply)
    local category = GetCategory(ply)
    return category and FriendlyNamesConfig.FactionCategories.neutral and FriendlyNamesConfig.FactionCategories.neutral[category] == true
end

local function ShouldDrawName(viewer, target)
    if not IsValid(viewer) or not IsValid(target) then return false end
    if not viewer:IsPlayer() or not target:IsPlayer() then return false end
    if viewer == target then return false end
    if not target:Alive() then return false end
    if viewer:GetEyeTrace().Entity ~= target then return false end

    -- Cache tout dans les véhicules
    if viewer:InVehicle() then return false end
    if target:InVehicle() then return false end

    if IsNeutral(viewer) or IsNeutral(target) then return false end

    local viewerFaction = GetFaction(viewer)
    local targetFaction = GetFaction(target)

    if not viewerFaction or not targetFaction then return false end
    if viewerFaction ~= targetFaction then return false end

    local maxDist = FriendlyNamesConfig.MaxDistance or 1200
    if viewer:GetPos():DistToSqr(target:GetPos()) > (maxDist * maxDist) then return false end

    return true
end

local function GetRPName(ply)
    local rpname = ply.getDarkRPVar and ply:getDarkRPVar("rpname")
    if rpname and rpname ~= "" then return rpname end
    return ply:Nick()
end

local function GetJobName(ply)
    local job = GetJobTable(ply)
    if job and job.name and job.name ~= "" then return job.name end

    local darkrpJob = ply.getDarkRPVar and ply:getDarkRPVar("job")
    if darkrpJob and darkrpJob ~= "" then return darkrpJob end

    return team.GetName(ply:Team()) or ""
end

local function EaseInOutQuad(t)
    t = math.Clamp(t, 0, 1)
    if t < 0.5 then
        return 2 * t * t
    end

    return -1 + (4 - 2 * t) * t
end

hook.Add("PostPlayerDraw", "WW2_FriendlyNames_HLL_Style", function(ply)
    local lp = LocalPlayer()
    if not ShouldDrawName(lp, ply) then return end

    local cfg = FriendlyNamesConfig
    local pos = ply:GetPos() + Vector(0, 0, cfg.Height or 91)

    local ang = EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    local dist = lp:GetPos():Distance(ply:GetPos())
    local alpha = 245
    local maxDist = cfg.MaxDistance or 1200

    if dist > maxDist * 0.65 then
        local ratio = (dist - maxDist * 0.65) / (maxDist * 0.35)
        alpha = math.Clamp(245 - EaseInOutQuad(ratio) * 150, 70, 245)
    end

    local nameColor = Color(cfg.NameColor.r, cfg.NameColor.g, cfg.NameColor.b, alpha)
    local jobColor = Color(cfg.JobColor.r, cfg.JobColor.g, cfg.JobColor.b, alpha)
    local outlineColor = Color(cfg.OutlineColor.r, cfg.OutlineColor.g, cfg.OutlineColor.b, math.min(alpha, cfg.OutlineColor.a or 190))

    local rpname = GetRPName(ply)
    local jobname = GetJobName(ply)

    cam.Start3D2D(pos, Angle(0, ang.y, 90), cfg.Scale or 0.075)
        draw.SimpleTextOutlined(rpname, "WW2_FN_Name", 0, 0, nameColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, outlineColor)

        if cfg.ShowJob ~= false and jobname ~= "" then
            draw.SimpleTextOutlined(jobname, "WW2_FN_Job", 0, 34, jobColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, outlineColor)
        end
    cam.End3D2D()
end)

