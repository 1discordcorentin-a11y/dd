-- oink.industries
-- lua source: addons/ld_site_ai/lua/autorun/ld_ai_collision.lua
if SERVER then AddCSLuaFile() end

local hookID = "LD_SiteAI.PlayerCollision"

-- Les hologrammes traversent les joueurs, quelle que soit leur visibilité (Entity, Entity -> false|nil).
hook.Add("ShouldCollide", hookID, function(first, second)
    if not first:IsPlayer() or not second:IsPlayer() then return end
    if first.LDSiteAIOriginalCollisionCheck ~= nil or second.LDSiteAIOriginalCollisionCheck ~= nil then
        return false
    end
end)

-- Synchronise la règle de collision et restaure le réglage précédent en quittant le métier (Player).
local function syncCollision(ply)
    local job = ply:Team()
    local hologram = job == TEAM_IA or job == TEAM_SCP079
    local original = ply.LDSiteAIOriginalCollisionCheck

    if hologram then
        if original == nil then
            ply.LDSiteAIOriginalCollisionCheck = ply:GetCustomCollisionCheck()
            ply:SetCustomCollisionCheck(true)
            ply:CollisionRulesChanged()
        elseif not ply:GetCustomCollisionCheck() then
            ply:SetCustomCollisionCheck(true)
            ply:CollisionRulesChanged()
        end
    elseif original ~= nil then
        ply.LDSiteAIOriginalCollisionCheck = nil
        ply:SetCustomCollisionCheck(original)
        ply:CollisionRulesChanged()
    end
end

-- Reçoit les changements de métier immédiatement sur le serveur.
if SERVER then
    hook.Add("OnPlayerChangedTeam", hookID, syncCollision)
    hook.Add("PlayerSpawn", hookID, function(ply)
        syncCollision(ply)
        if ply.LDSiteAIOriginalCollisionCheck ~= nil then ply:CollisionRulesChanged() end
    end)
end

-- Suit aussi les métiers répliqués côté client, les joueurs déjà présents et les resets de collision.
hook.Add("Think", hookID, function()
    for _, ply in player.Iterator() do
        syncCollision(ply)
    end
end)

