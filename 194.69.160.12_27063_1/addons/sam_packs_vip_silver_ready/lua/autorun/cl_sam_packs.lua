-- oink.industries
-- lua source: addons/sam_packs_vip_silver_ready/lua/autorun/cl_sam_packs.lua
if SERVER then return end

include("autorun/sh_sam_packs_config.lua")

local function GetPlayerRank(ply)
    if not IsValid(ply) then return "" end
    if ply.GetUserGroup then return string.lower(tostring(ply:GetUserGroup() or "")) end
    return ""
end

local function GetPackClient(ply)
    local rank = GetPlayerRank(ply)
    for packId, cfg in pairs(SAM_PACKS.Packs or {}) do
        if rank == string.lower(tostring(cfg.RankName or "")) then return packId, cfg end
    end
    return nil, nil
end

hook.Add("OnPlayerChat", "SAM_PACKS_ChatPrefix", function(ply, text, teamChat, isDead)
    if not IsValid(ply) then return end
    local packId, cfg = GetPackClient(ply)
    if not cfg or not cfg.ChatPrefix then return end
    local teamColor = team.GetColor(ply:Team()) or Color(255, 255, 255)
    chat.AddText(
        isDead and Color(255, 70, 70) or Color(255, 255, 255), isDead and "*MORT* " or "",
        teamChat and Color(80, 170, 255) or Color(255, 255, 255), teamChat and "(TEAM) " or "",
        cfg.ChatColor or Color(255, 255, 255), cfg.ChatPrefix .. " ",
        teamColor, ply:Nick(),
        Color(255, 255, 255), ": " .. text
    )
    return true
end)

