-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_taupe_doton/cl_init.lua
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

include("shared.lua")

local taupeData = taupeData or {
    underground = false,
    particleEnts = {},
    shakeEnd = 0,
    oldFov = 0
}

local function CleanupParticles()
    for _, ent in ipairs(taupeData.particleEnts) do
        if IsValid(ent) then
            ent:Remove()
        end
    end
    taupeData.particleEnts = {}
end

function ENT:Initialize()
    self:SetRenderMode(RENDERMODE_TRANSCOLOR)
    self:SetColor(Color(0, 0, 0, 0))
end

function ENT:Draw()

end

function ENT:Think()
    local owner = self:GetOwner()
    if IsValid(owner) and owner == LocalPlayer() then
        local isUnderground = owner:GetNWBool("TaupeDoton_Underground", false)

        if isUnderground and not self.underground then
            self.underground = true
            self.shakeEnd = CurTime() + 999
            self.oldFov = LocalPlayer():GetFOV()
        end

        if not isUnderground and self.underground then
            self.underground = false
            self.shakeEnd = 0
            CleanupParticles()
        end

        if self.underground then

            local shakeAmount = 2 + math.sin(CurTime() * 10) * 1.5
            local shake = Vector(
                math.sin(CurTime() * 7) * shakeAmount,
                math.cos(CurTime() * 5) * shakeAmount,
                math.sin(CurTime() * 9) * shakeAmount * 0.5
            )
            LocalPlayer():ViewPunch(Angle(shake.z, shake.x, shake.y))

            local targetFov = math.Clamp(self.oldFov + 15, 70, 120)
            LocalPlayer():SetFOV(targetFov, 0.1)
        else

            if self.oldFov and self.oldFov > 0 then
                local currentFov = LocalPlayer():GetFOV()
                if currentFov ~= self.oldFov then
                    local newFov = Lerp(0.1, currentFov, self.oldFov)
                    LocalPlayer():SetFOV(newFov, 0)
                end
            end
        end
    end

    self:NextThink(CurTime() + 0.01)
    return true
end

-- 19/12 : une minuterie par pointe, nommee par un compteur. La pointe est une entite client (EntIndex() = -1) :
-- toutes partageaient "TaupePic_Rise_-1", une 2e pointe recue pendant la montee de la 1re remplacait sa minuterie,
-- et la 1re restait chez le client jusqu'au changement de map.
local picSeq = 0

net.Receive("Ark_TaupeDoton_CreatePic", function()
    local hitPos = net.ReadVector()
    local target = net.ReadEntity()
    local owner = net.ReadEntity()

    local pic = ents.CreateClientProp("prop_dynamic")
    if IsValid(pic) then
        pic:SetModel("models/arkaia/slayn/742/dotondorojigoku.mdl")
        pic:SetPos(hitPos - Vector(0, 0, 60))
        pic:Spawn()
        pic:Activate()

        local riseSpeed = 600
        local height = 60
        local riseStartTime = CurTime()
        local targetPos = hitPos

        pic:EmitSound("slayn/arkaia/arkaia_doton/earth5.wav", 80, 100, 0.5, CHAN_AUTO)

        picSeq = picSeq + 1
        local tid = "TaupePic_Rise_" .. picSeq
        timer.Create(tid, 0.02, 0, function()
            if not IsValid(pic) then
                timer.Remove(tid)
                return
            end

            local elapsed = CurTime() - riseStartTime
            local moved = elapsed * riseSpeed

            if moved >= height then
                pic:SetPos(targetPos)
                ParticleEffect("arkaia_doton_b_1", targetPos, Angle(0, 0, 0))
                timer.Remove(tid)

                timer.Simple(2, function()
                    if IsValid(pic) then pic:Remove() end
                end)
                return
            end

            local currentZ = targetPos.z - height + moved
            pic:SetPos(Vector(targetPos.x, targetPos.y, currentZ))
        end)
    end
end)

net.Receive("Ark_TaupeDoton_Particles", function()
    local type = net.ReadString()
    local pos = net.ReadVector()
    local owner = net.ReadEntity()

    if type == "ENTER" then
        ParticleEffect("arkaia_doton_anim_02_2", pos, Angle(0, 0, 0))
        ParticleEffect("arkaia_doton_b_1", pos, Angle(0, 0, 0))
    elseif type == "EXIT" then
        ParticleEffect("arkaia_doton_anim_02_2", pos, Angle(0, 0, 0))
        ParticleEffect("arkaia_doton_b_2", pos, Angle(0, 0, 0))
        ParticleEffect("arkaia_tm_ground_inf", pos, Angle(0, 0, 0))
    elseif type == "PIC" then
        ParticleEffect("arkaia_doton_b_1", pos, Angle(0, 0, 0))
        ParticleEffect("arkaia_tm_ground_inf", pos + Vector(0, 0, 30), Angle(0, 0, 0))
    elseif type == "TRACK" then
        if IsValid(owner) then

            for _, ent in ipairs(taupeData.particleEnts) do
                if IsValid(ent) then ent:Remove() end
            end
            taupeData.particleEnts = {}

            -- simple ancre de particule (jamais dessinee) : un bloc du jeu de base
            local p1 = ClientsideModel("models/hunter/blocks/cube025x025x025.mdl")
            if IsValid(p1) then
                p1:SetRenderMode(RENDERMODE_TRANSCOLOR)
                p1:SetColor(Color(255, 255, 255, 80))
                p1:SetPos(owner:GetPos() + Vector(0, 0, -75))
                p1:SetParent(owner)
                p1:SetNoDraw(true)
                ParticleEffectAttach("arkaia_tm_ground_inf", PATTACH_ABSORIGIN_FOLLOW, p1, 0)
                table.insert(taupeData.particleEnts, p1)
            end
        end
    elseif type == "STOP_TRACK" then
        CleanupParticles()
    end
end)

hook.Add("PrePlayerDraw", "Ark_TaupeDoton_HidePlayer", function(ply)
    if not IsValid(ply) then return end
    if ply:GetNWBool("TaupeDoton_Underground", false) then
        return true
    end
end)

hook.Add("Think", "Ark_TaupeDoton_Cleanup", function()
    if #taupeData.particleEnts == 0 then return end -- early-out : rien a nettoyer
    local localPly = LocalPlayer()
    if IsValid(localPly) and not localPly:GetNWBool("TaupeDoton_Underground", false) then
        CleanupParticles()
    end
end)

