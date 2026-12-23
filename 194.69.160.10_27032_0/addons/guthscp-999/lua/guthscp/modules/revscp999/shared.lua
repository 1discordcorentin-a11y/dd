-- oink.industries
-- lua source: addons/guthscp-999/lua/guthscp/modules/revscp999/shared.lua
local guthscp = _G.guthscp
local revscp999 = guthscp.modules.revscp999
local config999 = guthscp.configs.revscp999
scp999 = scp999 or {}

function revscp999.is_scp_999(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    return revscp999.filter:is_in(ply) and ply:GetNW2Bool("REVSCP.999", false)
end

revscp999.filter = guthscp.players_filter:new("revscp999")

if SERVER then
    revscp999.filter:listen_disconnect()
    revscp999.filter:listen_weapon_users("revscp999")

    -- Sauvegarde la geometrie du metier (Player -> nil).
    function revscp999.save_player_state(ply)
        if ply.LD999State then return end
        local mins, maxs = ply:GetHull()
        local duckMins, duckMaxs = ply:GetHullDuck()
        ply.LD999State = {scale = ply:GetModelScale(), mins = mins, maxs = maxs,
            duckMins = duckMins, duckMaxs = duckMaxs, view = ply:GetViewOffset(), duckView = ply:GetViewOffsetDucked()}
    end
    -- Restaure les proportions et retire le statut, sans valeurs humaines imposees (Player -> nil).
    function revscp999.reset_player_state(ply)
        if not IsValid(ply) then return end
        timer.Remove("REVSCP.999Sounds." .. ply:SteamID64())
        ply:SetNW2Bool("REVSCP.999", false)
        ply._revscp999_next_use = nil
        local state = ply.LD999State
        ply.LD999State = nil
        if not state then return end
        ply:SetModelScale(state.scale, 0)
        ply:SetHull(state.mins, state.maxs)
        ply:SetHullDuck(state.duckMins, state.duckMaxs)
        ply:SetViewOffset(state.view)
        ply:SetViewOffsetDucked(state.duckView)
    end
    revscp999.filter.event_removed:add_listener("revscp999:reset", revscp999.reset_player_state)
    hook.Add("OnPlayerChangedTeam", "LD999.ResetTeam", revscp999.reset_player_state)
    hook.Add("PlayerSpawn", "LD999.ResetSpawn", revscp999.reset_player_state)
    hook.Add("PlayerDeath", "LD999.ResetDeath", revscp999.reset_player_state)
    hook.Add("PlayerDisconnected", "LD999.ResetDisconnect", revscp999.reset_player_state)
end

function revscp999.get_scps_999()
    return revscp999.filter:get_entities()
end
