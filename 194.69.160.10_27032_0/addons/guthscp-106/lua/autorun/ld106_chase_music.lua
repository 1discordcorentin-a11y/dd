-- oink.industries
-- lua source: addons/guthscp-106/lua/autorun/ld106_chase_music.lua
if SERVER then
    AddCSLuaFile()
end

local soundPath = "sound/guthscp106/unity_chase.mp3"
local range = 1800

if SERVER then
    if file.Exists(soundPath, "GAME") then resource.AddFile(soundPath) end

    -- Publie l'etat sonore depuis l'inventaire serveur (aucun parametre/retour).
    timer.Create("LD106.ChaseMusicState", 0.5, 0, function()
        for _, ply in ipairs(player.GetAll()) do
            local active = ply:Alive() and ply:HasWeapon("guthscp_106") and not ply:GetNoDraw()
            if ply:GetNWBool("LD106ChaseMusic", false) ~= active then
                ply:SetNWBool("LD106ChaseMusic", active)
            end
        end
    end)
    return
end

local channels = {}
local nextScan = 0

-- Arrete un canal et invalide un chargement encore en cours (Player -> nil).
local function stop_music(ply)
    local state = channels[ply]
    if not state then return end
    if IsValid(state.channel) then state.channel:Stop() end
    channels[ply] = nil
end

-- Suit les emetteurs proches ; une seule lecture en boucle par SCP-106 (aucun parametre/retour).
hook.Add("Think", "LD106.ChaseMusic", function()
    local listener = LocalPlayer()
    if not IsValid(listener) then return end
    local eye = EyePos()
    for ply, state in pairs(channels) do
        if not IsValid(ply) or not ply:Alive() or not ply:GetNWBool("LD106ChaseMusic", false)
            or ply:IsDormant() or ply:GetPos():DistToSqr(eye) > (range + 128) ^ 2 then
            stop_music(ply)
        elseif IsValid(state.channel) then
            state.channel:SetPos(ply:WorldSpaceCenter())
        end
    end
    if nextScan > CurTime() then return end
    nextScan = CurTime() + 0.5
    if not file.Exists(soundPath, "GAME") then return end
    for _, ply in ipairs(player.GetAll()) do
        if channels[ply] or not ply:Alive() or not ply:GetNWBool("LD106ChaseMusic", false)
            or ply:IsDormant() or ply:GetPos():DistToSqr(eye) > range ^ 2 then continue end
        local state = {}
        channels[ply] = state
        sound.PlayFile(soundPath, "3d noplay noblock", function(channel)
            if channels[ply] ~= state or not IsValid(ply) or not ply:GetNWBool("LD106ChaseMusic", false) then
                if IsValid(channel) then channel:Stop() end
                return
            end
            if not IsValid(channel) then
                -- Pas de nouvelle tentative en boucle si le MP3 est incompatible avec le mode 3D.
                return
            end
            state.channel = channel
            channel:SetPos(ply:WorldSpaceCenter())
            channel:Set3DFadeDistance(128, range)
            channel:SetVolume(0.65)
            channel:EnableLooping(true)
            channel:Play()
        end)
    end
end)

-- Libere les canaux lors du nettoyage de la map ou de la fermeture du client.
local function stop_all_music()
    for ply in pairs(channels) do stop_music(ply) end
end
hook.Add("PreCleanupMap", "LD106.ChaseMusic", stop_all_music)
hook.Add("ShutDown", "LD106.ChaseMusic", stop_all_music)

