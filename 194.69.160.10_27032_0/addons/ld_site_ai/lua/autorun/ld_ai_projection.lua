-- oink.industries
-- lua source: addons/ld_site_ai/lua/autorun/ld_ai_projection.lua
if SERVER then AddCSLuaFile() end

-- Intensité par métier. SCP-079 conserve ses parasites même avec l'ancien réglage zéro.
local function projection(id, tint, fringe)
    local permanent = id == "079"
    return {
        tint = tint, fringe = fringe,
        level = CreateConVar("ld_" .. id .. "_glitch", permanent and "2" or "0", FCVAR_REPLICATED,
            "1 léger, 2 modéré, 3 critique", permanent and 1 or 0, 3)
    }
end

local site = projection("aic", Color(90, 211, 255, 158), Color(255, 75, 110, 125))
local red = projection("079", Color(255, 70, 56, 158), Color(255, 173, 125, 125))
if SERVER then return end

local pixel = Material("vgui/white")
-- Bandes de données synchronisées par l'heure de jeu, sans modifier le modèle (Player).
hook.Add("PostPlayerDraw", "LD_SiteAI.Glitch", function(ply)
    local job = ply:Team()
    local profile = job == TEAM_IA and site or job == TEAM_SCP079 and red
    if not profile then return end
    local level = profile.level:GetInt()
    if job == TEAM_SCP079 and level == 0 then level = 2 end
    local failure = GetGlobalFloat("079.Failure",0)
    if job == TEAM_IA and failure > 0 then
        level = math.max(level, math.Clamp(3 - math.floor((failure - CurTime()) / 100), 1, 3))
    end
    if level == 0 or EyePos():DistToSqr(ply:GetPos()) > 1800 * 1800 then return end

    if not ply:Alive() or ply:GetNoDraw() or ply:GetColor().a == 0 then return end
    if ply:GetNWBool("LD_SiteAI.Hidden") or (job == TEAM_SCP079 and LD_SCP079 and LD_SCP079.IsOffline(ply)) then return end

    local now = CurTime()
    local tick = math.floor(now * 14) + ply:EntIndex() * 37
    if job == TEAM_IA and tick % 11 >= level * 4 then return end
    local ang = EyeAngles()
    local right = ang:Right()
    local base = ply:GetPos() - ang:Forward() * 5
    local height = ply:OBBMaxs().z
    render.SetMaterial(pixel)
    for i = 1, level * 3 do
        local hash = (tick * 7919 + i * 3571) % 65521
        local z = height * (0.08 + 0.89 * ((hash * 43) % 101) / 100)
        local center = base + vector_up * z + right * ((hash % 23 - 11) * (0.45 + level * 0.27))
        local half = right * (0.5 + hash % 7 * level * 0.39)
        local width = 0.17 + level * (hash % 5) * 0.11
        render.DrawBeam(center - half, center + half, width, 0, 1, profile.tint)
        if level == 3 then
            local edge = center + right * 1.6 - vector_up * 0.38
            render.DrawBeam(edge - half, edge + half, width * 0.65, 0, 1, profile.fringe)
        end
    end
end)

