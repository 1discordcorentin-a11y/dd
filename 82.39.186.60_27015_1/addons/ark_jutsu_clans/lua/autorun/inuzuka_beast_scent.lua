-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/inuzuka_beast_scent.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

AddCSLuaFile()

local JUTSU_ID = "inuzuka_beast_scent"

if SERVER then

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

-- LA RECHARGE DE LA CONFIG PART A L'EXTINCTION.
-- Elle n'etait posee nulle part : l'odorat se rallumait aussitot, contre le
-- seul cout en chakra. Posee au lancement, elle aurait bloque la touche qui
-- l'eteint (le dispatcher refuse une technique en recharge) : on la pose donc
-- quand l'odorat s'eteint, quelle qu'en soit la raison.
local function DisableScent(ply)
    local etaitActif = ply:GetNWBool("InuzukaScentActive", false)
    ply:SetNWBool("InuzukaScentActive", false)
    timer.Remove("InuzukaScentDrain_" .. ply:EntIndex())
    timer.Remove("InuzukaSniffAnim_" .. ply:EntIndex())
    ARK_ANIM:Stop(ply)

    if etaitActif and ARK_SetJutsuCooldown then
        local lvl = ARK_GetClanJutsuLevel(ply, JUTSU_ID) or 1
        local stats = ARK_CLANS_SV.GetJutsuConfig("Inuzuka", JUTSU_ID, lvl)
        local cd = stats and tonumber(stats.cooldown) or 0
        if cd > 0 then ARK_SetJutsuCooldown(ply, JUTSU_ID, cd) end
    end
end

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) then return end

    if ply:GetNWBool("InuzukaScentActive", false) then
        DisableScent(ply)
        return
    end

    if ARK_IsOnCooldown(ply, JUTSU_ID) then return end

    local lvl = ARK_GetClanJutsuLevel(ply, JUTSU_ID) or 1
    local stats = ARK_CLANS_SV.GetJutsuConfig("Inuzuka", JUTSU_ID, lvl)
    if not stats then return end

    if not ARK_TryConsumeChakra(ply, stats.chakra_cost) then
        return
    end

    local sniffDuration = 2.5
    ply.Ark_AnimLocked = CurTime() + sniffDuration
    ply:EmitSound("slayn/arkaia/arkaia_inuzuka/ark_snif2.wav", 65, 100)

    ARK_ANIM:Play(ply, "ark_inuzuka_sniff")
    timer.Create("InuzukaSniffAnim_" .. ply:EntIndex(), 0.8, 3, function()
        if IsValid(ply) and ply.Ark_AnimLocked > CurTime() then
            ARK_ANIM:Play(ply, "ark_inuzuka_sniff")
        end
    end)

    timer.Simple(sniffDuration, function()
        if not IsValid(ply) then return end

        if ply.Ark_AnimLocked and ply.Ark_AnimLocked < CurTime() and not ply:Alive() then return end

        ply:SetNWBool("InuzukaScentActive", true)
        ply:EmitSound("npc/antlion/distract1.wav", 65, 150)

        local timerName = "InuzukaScentDrain_" .. ply:EntIndex()
        timer.Create(timerName, 1, 0, function()
            if not IsValid(ply) or not ply:GetNWBool("InuzukaScentActive", false) then
                timer.Remove(timerName)
                return
            end

            if not ARK_TryConsumeChakra(ply, stats.chakra_per_second or 1) then
                DisableScent(ply)
                timer.Remove(timerName)
            end
        end)
    end)
end

hook.Add("PlayerDeath", "Inuzuka_Scent_Cleanup", function(ply)
    if ply:GetNWBool("InuzukaScentActive", false) then
        DisableScent(ply)
    end
end)

end

if CLIENT then

local SCENT_PARTICLES = {
    ["Kiri"]   = "arkaia_4_energy_rod_b_smoke",
    ["Suna"]   = "arkaia_4_energy_rod_y_smoke",
    ["Konoha"] = "arkaia_4_energy_rod_r_smoke",
    ["Default"] = "arkaia_smoke_ayatsuri_4"
}

local nextTrace = 0
local playerLastPos = {}
local activeTraces = {}
local GRID_SIZE = 150
local MAX_TRACES = 50

local function GetGridKey(pos)
    return math.floor(pos.x / GRID_SIZE) .. "_" .. math.floor(pos.y / GRID_SIZE)
end

local function CleanupOldTraces(maxAge)
    local currentTime = CurTime()
    for i = #activeTraces, 1, -1 do
        local trace = activeTraces[i]
        if currentTime - trace.time > maxAge or not IsValid(trace.fx) then
            if IsValid(trace.fx) then
                trace.fx:StopEmission()
            end
            if IsValid(trace.arrow) then
                trace.arrow:Remove()
            end
            table.remove(activeTraces, i)
        end
    end
end

local function RemoveTracesInArea(targetID, pos, radius)
    local radiusSqr = radius * radius
    for i = #activeTraces, 1, -1 do
        local trace = activeTraces[i]
        if trace.targetID == targetID and trace.pos:DistToSqr(pos) < radiusSqr then
            if IsValid(trace.fx) then
                trace.fx:StopEmission()
            end
            if IsValid(trace.arrow) then
                trace.arrow:Remove()
            end
            table.remove(activeTraces, i)
        end
    end
end

hook.Add("Think", "Inuzuka_Scent_Trails", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:GetNWBool("InuzukaScentActive", false) then return end

    if CurTime() < nextTrace then return end
    nextTrace = CurTime() + 0.4

    local lvl = (ply.Ark_ClanJutsus and ply.Ark_ClanJutsus[JUTSU_ID]) or 1

    local traceLife = 300
    local portee = 0   -- 0 = toute la carte (comportement d'origine)

    if ARK_CLANS and ARK_CLANS["Inuzuka"] and ARK_CLANS["Inuzuka"].jutsu_tree[JUTSU_ID] then
        local levels = ARK_CLANS["Inuzuka"].jutsu_tree[JUTSU_ID].levels
        local d = levels[lvl]
        -- 08/12 : reglages du panel appliques (la portee n'etait pas lue du tout)
        if d and ARK_EQ and ARK_EQ.ApplyToConfig then d = ARK_EQ.ApplyToConfig(d, JUTSU_ID, lvl) or d end
        if d then
            traceLife = d.trace_duration or 300
            portee = math.max(0, tonumber(d.range) or 0)
        end
    end
    local porteeSqr = portee > 0 and portee * portee or nil
    local monPos = ply:GetPos()

    CleanupOldTraces(traceLife)

    if #activeTraces > MAX_TRACES then

        for i = 1, math.min(10, #activeTraces - MAX_TRACES) do
            if IsValid(activeTraces[1].fx) then
                activeTraces[1].fx:StopEmission()
            end
            if IsValid(activeTraces[1].arrow) then
                activeTraces[1].arrow:Remove()
            end
            table.remove(activeTraces, 1)
        end
    end

    local players = player.GetAll()

    for _, target in ipairs(players) do
        if target == ply then continue end
        if not target:Alive() then continue end
        if target:GetNWBool("ARK_InStaffMode", false) then continue end
        if target:GetNoDraw() then continue end
        if ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(target) then continue end   -- 19/12 : seul le Byakugan voit les invisibles et les camoufles
        if porteeSqr and target:GetPos():DistToSqr(monPos) > porteeSqr then continue end

        local tid = target:EntIndex()
        local lastPos = playerLastPos[tid]
        local currentPos = target:GetPos()

        if not lastPos or currentPos:DistToSqr(lastPos) > 14400 then

            local traceExists = false

            if not traceExists then
                local faction = target:GetNWString("CharacterFaction", "Default")
                local partName = SCENT_PARTICLES[faction] or SCENT_PARTICLES["Default"]

                local direction = nil
                local directionAngle = Angle(0, 0, 0)
                if lastPos then
                    direction = (currentPos - lastPos):GetNormalized()

                    directionAngle = direction:Angle()
                end

                local emitter = ParticleEmitter(currentPos)
                if emitter then

                    local particleAngle = Angle(0, 160, 90)
                    if direction then
                        particleAngle = Angle(0, directionAngle.y, 90)
                    end
                    local fx = CreateParticleSystemNoEntity(partName, currentPos + Vector(0,0,80), particleAngle)

                    local arrow = nil
                    if direction then

                        arrow = {}
                        arrow.pos = currentPos + Vector(0, 0, 5)
                        arrow.direction = direction
                        arrow.startTime = CurTime()

                        local arrowColor = Color(255, 255, 255, 255)
                        if faction == "Kiri" then
                            arrowColor = Color(100, 150, 255, 255)
                        elseif faction == "Suna" then
                            arrowColor = Color(255, 200, 100, 255)
                        elseif faction == "Konoha" then
                            arrowColor = Color(255, 100, 100, 255)
                        end
                        arrow.color = arrowColor
                        arrow.material = Material("icons/fa32/long-arrow-up.png", "smooth")
                        arrow.size = 64

                        arrow.Render = function(self)
                            local age = CurTime() - self.startTime
                            local pulse = math.sin(age * 2) * 0.2 + 0.8
                            local alpha = math.Clamp(255 - (age / traceLife) * 200, 100, 255)

                            local ang = self.direction:Angle()
                            local yaw = ang.y - 90

                            cam.Start3D2D(self.pos, Angle(90, yaw, 0), 0.5)
                                surface.SetDrawColor(self.color.r, self.color.g, self.color.b, alpha * pulse)
                                surface.SetMaterial(self.material)
                                surface.DrawTexturedRect(-self.size/2, -self.size/2, self.size, self.size)
                            cam.End3D2D()

                            cam.Start3D2D(self.pos, Angle(-90, yaw, 0), 0.5)
                                surface.SetDrawColor(self.color.r, self.color.g, self.color.b, alpha * pulse)
                                surface.SetMaterial(self.material)
                                surface.DrawTexturedRect(-self.size/2, -self.size/2, self.size, self.size)
                            cam.End3D2D()
                        end

                        arrow.IsValid = function() return true end
                        arrow.Remove = function(self) self.removed = true end
                        arrow.removed = false
                    end

                    if IsValid(fx) then

                        table.insert(activeTraces, {
                            pos = currentPos,
                            fx = fx,
                            arrow = arrow,
                            time = CurTime(),
                            targetID = tid,
                            direction = direction
                        })

                        timer.Simple(traceLife, function()
                            if IsValid(fx) then fx:StopEmission() end
                            if IsValid(arrow) then arrow:Remove() end
                        end)
                    end
                    emitter:Finish()
                end
            end

            playerLastPos[tid] = currentPos
        end
    end
end)

hook.Add("PostDrawTranslucentRenderables", "Inuzuka_Scent_DrawArrows", function()
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:GetNWBool("InuzukaScentActive", false) then return end

    for _, trace in ipairs(activeTraces) do
        if trace.arrow and not trace.arrow.removed and trace.arrow.Render then
            trace.arrow:Render()
        end
    end
end)

end

