-- oink.industries
-- lua source: addons/ld_mapscript/lua/autorun/scp009_core.lua
-- SCP-009 Red Ice Made by Tyrex --
-- https://steamcommunity.com/id/tyrex_de/ --
-- Made for the Community of ShadowFall334´s SCP Maps --

-- LEAVE THIS FILE ALONE UNLESS YOU KNOW WHAT YOU ARE DOING --

-- Verifie les protections metier/modele (Player -> boolean).
local function IsProtected(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return true end
    if SCP009_CONFIG.ProtectedModels[string.lower(ply:GetModel())] then return true end
    local plyTeam = ply:Team()
    for _, jobVar in ipairs(SCP009_CONFIG.ProtectedJobs) do
        if _G[jobVar] == plyTeam then return true end
    end
    return false
end

if SERVER then
    local infected = setmetatable({}, {__mode = "k"})
    local statues = {}
    -- Restaure uniquement l'etat de l'infection en cours (Player -> nil).
    local function SCP009_ClearPlayer(ply)
        if not IsValid(ply) then return end
        local state = infected[ply]
        if state then timer.Remove(state.timer) end
        infected[ply] = nil
        ply:SetNWBool("SCP009_Infected", false)
        ply:SetNWInt("SCP009_Stage", 0)
        if not state then return end
        ply:SetMaterial(state.material)
        ply:SetRenderMode(state.renderMode)
        ply:SetColor(state.color)
        for i = 0, 31 do ply:SetSubMaterial(i, state.submaterials[i]) end
        if ply:Team() == state.teamID then
            ply:SetWalkSpeed(state.walk)
            ply:SetRunSpeed(state.run)
            ply:SetJumpPower(state.jump)
        end
    end
    function InfectPlayerWithSCP009(ply)
        if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or IsProtected(ply) or infected[ply] then return end
        local state = {walk = ply:GetWalkSpeed(), run = ply:GetRunSpeed(), jump = ply:GetJumpPower(),
            material = ply:GetMaterial(), renderMode = ply:GetRenderMode(), color = ply:GetColor(),
            submaterials = {}, teamID = ply:Team(), timer = "SCP009_Infection_" .. ply:EntIndex()}
        for i = 0, 31 do state.submaterials[i] = ply:GetSubMaterial(i) end
        infected[ply] = state
        ply:SetNWBool("SCP009_Infected", true)
        ply:SetNWInt("SCP009_Stage", 0)
        ply:SetRenderMode(RENDERMODE_TRANSCOLOR)
        ply:SetMaterial("models/debug/debugwhite")
        ply:SetColor(Color(200, 0, 0, 255))
        for i = 0, 31 do ply:SetSubMaterial(i, "models/debug/debugwhite") end
        ply:ChatPrint("Vous êtes infecté par SCP-009. Votre corps se fige progressivement !")
        timer.Create(state.timer, math.max(0.1, SCP009_CONFIG.InfectionInterval), 0, function()
            if not IsValid(ply) then timer.Remove(state.timer) return end
            if not ply:Alive() or ply:Team() ~= state.teamID or IsProtected(ply) then SCP009_ClearPlayer(ply) return end
            local stage = ply:GetNWInt("SCP009_Stage") + 1
            ply:SetNWInt("SCP009_Stage", stage)
            ply:TakeDamage(SCP009_CONFIG.InfectionDamage, Entity(0), Entity(0))
            if not ply:Alive() or infected[ply] ~= state then return end
            local factor = 1 - 0.75 * math.Clamp(stage / math.max(1, SCP009_CONFIG.MaxStages), 0, 1)
            ply:SetWalkSpeed(state.walk * factor)
            ply:SetRunSpeed(state.run * factor)
            ply:SetJumpPower(state.jump * factor)
            if stage >= SCP009_CONFIG.MaxStages then ply:Kill() end
        end)
    end
    timer.Create("SCP009_Infection_Spread", 0.5, 0, function()
        local sources = {}
        for ply in pairs(infected) do
            if IsValid(ply) and ply:Alive() then sources[#sources + 1] = ply:GetPos() end
        end
        for i = #statues, 1, -1 do
            if IsValid(statues[i]) then sources[#sources + 1] = statues[i]:GetPos() else table.remove(statues, i) end
        end
        if #sources == 0 then return end
        local radiusSqr = SCP009_CONFIG.SpreadDistance ^ 2
        for _, ply in ipairs(player.GetAll()) do
            if not ply:Alive() or infected[ply] or IsProtected(ply) then continue end
            for _, pos in ipairs(sources) do
                if ply:GetPos():DistToSqr(pos) <= radiusSqr then InfectPlayerWithSCP009(ply) break end
            end
        end
    end)
    -- Fige un ragdoll limite en nombre et en duree (Player -> nil).
    local function SpawnPermanentStatue(ply)
        local model, pos, angles = ply:GetModel(), ply:GetPos(), ply:GetAngles()
        timer.Simple(0.2, function()
            local statue = ents.Create("prop_ragdoll")
            if not IsValid(statue) then return end
            statue:SetModel(model)
            statue:SetPos(pos)
            statue:SetAngles(angles)
            statue:Spawn()
            statue:SetRenderMode(RENDERMODE_TRANSCOLOR)
            statue:SetColor(Color(200, 0, 0, 255))
            statue:SetMaterial("models/debug/debugwhite")
            statue:SetNWBool("SCP009_IsStatue", true)
            local engine_ragdoll = IsValid(ply) and not ply:Alive() and ply:GetRagdollEntity() or NULL
            if IsValid(engine_ragdoll) then
                for i = 0, statue:GetPhysicsObjectCount() - 1 do
                    local phys = statue:GetPhysicsObjectNum(i)
                    local e_phys = engine_ragdoll:GetPhysicsObjectNum(i)
                    if IsValid(phys) and IsValid(e_phys) then
                        phys:SetPos(e_phys:GetPos())
                        phys:SetAngles(e_phys:GetAngles())
                        phys:EnableMotion(false)
                    end
                end
                engine_ragdoll:Remove()
            end
            for i = 0, statue:GetPhysicsObjectCount() - 1 do
                local phys = statue:GetPhysicsObjectNum(i)
                if IsValid(phys) then phys:EnableMotion(false) end
            end
            statues[#statues + 1] = statue
            while #statues > math.max(1, SCP009_CONFIG.MaxStatues or 32) do
                local oldest = table.remove(statues, 1)
                if IsValid(oldest) then oldest:Remove() end
            end
            SafeRemoveEntityDelayed(statue, math.max(1, SCP009_CONFIG.StatueLifetime or 600))
        end)
    end
    hook.Add("PlayerDeath", "SCP009_DeathStatue", function(victim)
        if victim:GetNWBool("SCP009_Infected") then
            SpawnPermanentStatue(victim)
            SCP009_ClearPlayer(victim)
        end
    end)
    hook.Add("PlayerSpawn", "SCP009_ClearSpawn", SCP009_ClearPlayer)
    hook.Add("PlayerSilentDeath", "SCP009_ClearSilentDeath", SCP009_ClearPlayer)
    hook.Add("OnPlayerChangedTeam", "SCP009_ClearTeam", SCP009_ClearPlayer)
    hook.Add("PlayerDisconnected", "SCP009_ClearDisconnect", SCP009_ClearPlayer)
    hook.Add("EntityTakeDamage", "SCP009_Immunity", function(target, dmg)
        if (target:GetClass() == "scp009_crystal" or target:GetNWBool("SCP009_IsStatue")) then
            if not dmg:IsDamageType(DMG_BURN) then return true end
        end
    end)
end

if CLIENT then
    hook.Add("RenderScreenspaceEffects", "SCP009_ScreenEffect", function()
        if IsValid(LocalPlayer()) and LocalPlayer():GetNWBool("SCP009_Infected") then
            local stage = LocalPlayer():GetNWInt("SCP009_Stage")
            local intensity = math.Clamp(stage * 0.01, 0, 0.4)
            DrawColorModify({
                ["$pp_colour_addr"] = intensity, 
                ["$pp_colour_brightness"] = -intensity * 0.5, 
                ["$pp_colour_contrast"] = 1 + intensity, 
                ["$pp_colour_colour"] = 1 - intensity
            })
        end
    end)
end
