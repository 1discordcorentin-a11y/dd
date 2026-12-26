-- oink.industries
-- lua source: addons/limule_overheadchat/lua/autorun/sh_overhead_init.lua
if SERVER then
    util.AddNetworkString("Limule_OverheadMe")

    hook.Add("PlayerSay", "!Limule_OverheadMe_Net", function(ply, text, teamChat)
        if not IsValid(ply) then return end
        
        local lowerText = string.lower(text)
        local isMe = string.StartWith(lowerText, "/me ") or string.StartWith(lowerText, ".me ")
        if isMe then
            local actionText = string.sub(text, 5)
            
            net.Start("Limule_OverheadMe")
            net.WriteEntity(ply)
            net.WriteString(actionText)
            
            local plys = {}
            local plyPos = ply:GetPos()
            for _, v in ipairs(player.GetAll()) do
                if v:GetPos():DistToSqr(plyPos) <= 800*800 then
                    table.insert(plys, v)
                end
            end
            net.Send(plys)
        end
    end)
    
    AddCSLuaFile("client/overhead.lua")
end

if CLIENT then
    include("client/overhead.lua")
end

