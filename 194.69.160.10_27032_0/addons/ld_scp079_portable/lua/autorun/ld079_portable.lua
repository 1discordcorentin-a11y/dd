-- oink.industries
-- lua source: addons/ld_scp079_portable/lua/autorun/ld079_portable.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ld079/client.lua")
    AddCSLuaFile("ld079/zones.lua")
end

LD079 = LD079 or {}
local P = LD079
P.model = "models/ld079/reader.mdl"
P.weapon = "weapon_ld079_reader"
include("ld079/zones.lua")

-- Filtre commun du porteur et du technicien (Player -> bool).
function P.allowed(p)
    if not IsValid(p) or not p:IsPlayer() or not p:Alive() or p:InVehicle() then return false end
    local id = p:Team()
    local job = RPExtraTeams and RPExtraTeams[id]
    return job and job.category ~= "SCP" and id ~= TEAM_SCP073 and id ~= TEAM_IA
        and id ~= TEAM_SPECTATEUR and not p.LDSpectateurActive and not (p.isArrested and p:isArrested())
end

-- Partage la même cible entre le HUD et la validation continue (Player -> action, durée, Entity).
function P.action(p)
    if not P.allowed(p) or p:GetNWBool("Astra.Carry") then return end
    local tr = p:GetEyeTrace()
    if tr.StartSolid then return end
    local class = IsValid(tr.Entity) and tr.Entity:GetClass()
    local mode = GetGlobalString("079.Mode","safe")
    if (mode == "online" or mode == "ground") and
        (not tr.Hit or tr.HitPos:DistToSqr(p:EyePos()) > 120^2) then return end
    if mode == "online" then
        if (class == "ld_astra_dock" or class == "ld_astra_core") and not tr.Entity:GetNWBool("Astra.Red")
            and tr.Entity:GetNWString("Astra.Phase","idle") == "idle" then
            return "purge", 2
        end
        return
    end
    if mode == "ground" and tr.Entity == GetGlobalEntity("079.Ground") and IsValid(tr.Entity) then return "pickup", 0 end
    if mode == "held" and GetGlobalEntity("079.Owner") ~= p then return end
    if mode ~= "safe" and mode ~= "held" then return end
    local zone = P.aimZone(p,tr,120,mode=="safe")
    if not zone or zone:GetNWBool("079.Editing") then return end
    if mode == "safe" then return "extract",8,zone end
    if zone:GetClass() == "ld079_home" then return "returnDisk",2,zone end
    return "connect",2,zone
end

if SERVER then
    resource.AddFile(P.model)
    P.voices = {}
    resource.AddFile("sound/ld079/drive.wav")
    for _,key in ipairs({"boot","ready","start","done","denied","cancel","near","online","idle","purge","lost","returnDisk"}) do
        local paths = {}
        for i = 1, (key == "idle" and 40 or 5) do
            local path = "ld079/"..string.lower(key)..(i == 1 and "" or tostring(i))..".wav"
            paths[i] = path
            resource.AddFile("sound/"..path)
        end
        P.voices[key] = paths
    end
    for _, name in ipairs(file.Find("materials/models/ld079/*","GAME")) do resource.AddFile("materials/models/ld079/"..name) end
    include("ld079/points.lua")
    include("ld079/server.lua")
else
    include("ld079/client.lua")
end

