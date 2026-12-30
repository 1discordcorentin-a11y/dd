-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/shikamatsu_client.lua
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

if SERVER then return end

local threadMat = Material("cable/blue_elec")

local colThread = Color(0, 150, 255, 180)
local colThreadTemp = Color(150, 200, 255, 200)

local cachedPuppets = {}
timer.Create("Ark_Shika_PuppetCache", 1, 0, function()
    cachedPuppets = ents.FindByClass("shika_puppet_*")
    -- la marionnette de compagnie (technique RP) a ses fils elle aussi
    table.Add(cachedPuppets, ents.FindByClass("shika_marionnette_rp"))
end)

local _attachCache = {}
local function CachedLookupAttachment(ent, name)
    local mdl = ent:GetModel()
    if not mdl then return 0 end
    if not _attachCache[mdl] then _attachCache[mdl] = {} end
    if _attachCache[mdl][name] == nil then
        _attachCache[mdl][name] = ent:LookupAttachment(name) or 0
    end
    return _attachCache[mdl][name]
end

hook.Add("PostDrawOpaqueRenderables", "Ark_Shika_PuppetThreads", function()
    for _, ent in ipairs(cachedPuppets) do
        -- cachee (maitre invisible) : un fil vers elle trahirait sa position
        if not IsValid(ent) or ent:GetNoDraw() then continue end
        local owner = ent:GetNWEntity("Ark_Puppet_Owner")
        if not IsValid(owner) or owner:GetPos():DistToSqr(ent:GetPos()) > 4000000 then continue end

        if LocalPlayer():GetPos():DistToSqr(ent:GetPos()) > 4000000 then continue end

        render.SetMaterial(threadMat)

        local startPos = owner:GetPos() + Vector(0,0,45)
        local handID = CachedLookupAttachment(owner, "anim_attachment_RH")
        if handID > 0 then
            local att = owner:GetAttachment(handID)
            if att then startPos = att.Pos end
        end

        local endPos = ent:GetPos() + Vector(0,0,40)
        local t = CurTime()

        for i = 1, 5 do
            local offset = Vector(math.sin(t*3+i)*5, math.cos(t*3+i)*5, math.sin(t*2+i)*5)
            render.DrawBeam(startPos, endPos + offset, 0.8, 0, 1, colThread)
        end
    end
end)

local tempThreads = {}
net.Receive("Ark_Shika_ThreadLink", function()
    local ply = net.ReadEntity()
    local target = net.ReadEntity()
    local duration = net.ReadFloat()

    if not IsValid(ply) or not IsValid(target) then return end

    local id = ply:EntIndex() .. "_" .. target:EntIndex()
    tempThreads[id] = {
        ply = ply,
        target = target,
        dieTime = CurTime() + duration
    }
end)

local fingerBones = {
    "ValveBiped.Bip01_R_Finger02", "ValveBiped.Bip01_R_Finger12", "ValveBiped.Bip01_R_Finger22", "ValveBiped.Bip01_R_Finger32", "ValveBiped.Bip01_R_Finger42",
    "ValveBiped.Bip01_L_Finger02", "ValveBiped.Bip01_L_Finger12", "ValveBiped.Bip01_L_Finger22", "ValveBiped.Bip01_L_Finger32", "ValveBiped.Bip01_L_Finger42"
}

local _boneCacheSK = {}
local function CachedLookupBoneSK(ent, boneName)
    local mdl = ent:GetModel()
    if not mdl then return nil end
    if not _boneCacheSK[mdl] then _boneCacheSK[mdl] = {} end
    if _boneCacheSK[mdl][boneName] == nil then
        _boneCacheSK[mdl][boneName] = ent:LookupBone(boneName) or false
    end
    local v = _boneCacheSK[mdl][boneName]
    return v ~= false and v or nil
end

hook.Add("PostDrawOpaqueRenderables", "Ark_Shika_TempThreads", function()
    for id, data in pairs(tempThreads) do
        if CurTime() > data.dieTime or not IsValid(data.ply) or not IsValid(data.target) then
            tempThreads[id] = nil
            continue
        end

        if LocalPlayer():GetPos():DistToSqr(data.ply:GetPos()) > 4000000 then continue end

        render.SetMaterial(threadMat)
        local endPos = data.target:GetPos() + Vector(0,0,40)
        local t = CurTime()

        for i = 1, 10 do
            local startPos = data.ply:GetPos() + Vector(0,0,55)
            local boneID = CachedLookupBoneSK(data.ply, fingerBones[i])

            if boneID then
                local matrix = data.ply:GetBoneMatrix(boneID)
                if matrix then
                    startPos = matrix:GetTranslation()
                end
            end

            local offset = Vector(math.sin(t*10+i)*12, math.cos(t*10+i)*12, math.sin(t*5+i)*5)
            render.DrawBeam(startPos, endPos + offset, 2.5, 0, 1, colThreadTemp)
        end
    end
end)

net.Receive("Ark_Shika_ConfuseEffect", function()
    local pos = net.ReadVector()
    local radius = net.ReadFloat()

    local emitter = ParticleEmitter(pos)
    for i = 1, 50 do
        local p = emitter:Add("slayn/arkaia/arkaia_sprites/glow04_2", pos + VectorRand() * radius)
        if p then
            p:SetDieTime(2)
            p:SetStartAlpha(200)
            p:SetEndAlpha(0)
            p:SetStartSize(10)
            p:SetEndSize(0)
            p:SetColor(200, 100, 255)
            p:SetVelocity(VectorRand() * 50)
        end
    end
    emitter:Finish()
end)

hook.Add("CreateMove", "Ark_Shika_Control_Move", function(cmd)
    local ply = LocalPlayer()

    if ply:GetNWBool("Ark_Shika_Controlled") then
        local controller = ply:GetNWEntity("Ark_Shika_Controller")
        if IsValid(controller) and CurTime() < ply:GetNWFloat("Ark_Shika_ControlEnd", 0) then
            local btns = controller:GetNWInt("Ark_Shika_Btns", 0)

            cmd:ClearButtons()
            cmd:SetButtons(btns)

            local fwd = 0
            if bit.band(btns, IN_FORWARD) != 0 then fwd = fwd + 400 end
            if bit.band(btns, IN_BACK) != 0 then fwd = fwd - 400 end

            local side = 0
            if bit.band(btns, IN_MOVELEFT) != 0 then side = side - 400 end
            if bit.band(btns, IN_MOVERIGHT) != 0 then side = side + 400 end

            cmd:SetForwardMove(fwd)
            cmd:SetSideMove(side)

            cmd:SetViewAngles(controller:EyeAngles())
            return
        end
    end

end)

hook.Add("ShouldDrawLocalPlayer", "Ark_Shika_DrawSelf", function(ply)

    if ply:GetNWBool("Ark_Shika_Controlled") or ply:GetNWBool("Ark_Shika_IsControlling") then
        local endtime = ply:GetNWFloat("Ark_Shika_ControlEnd", 0)
        if CurTime() < endtime then
            return true
        end
    end
end)

