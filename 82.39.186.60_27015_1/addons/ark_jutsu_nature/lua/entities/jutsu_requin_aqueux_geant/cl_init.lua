-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_requin_aqueux_geant/cl_init.lua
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

local _projCounter = 0

net.Receive("ReqinAqueux_AttachParticle", function()
    local startPos = net.ReadVector()
    startPos.z = startPos.z + 80
    local target   = net.ReadEntity()
    if not IsValid(target) then return end

    local speed = 800
    local curPos = Vector(startPos.x, startPos.y, startPos.z)

    local mdl = ClientsideModel("models/slayn/arkaia/arkaia_cube025x025x025/arkaia_cube025x025x025.mdl", RENDERGROUP_OTHER)
    if not IsValid(mdl) then return end
    mdl:SetNoDraw(true)
    mdl:SetPos(curPos)

    local particle = CreateParticleSystem(mdl, "arkaia_chain_water", 2, 0)
    if IsValid(particle) then
        particle:SetControlPoint(0, startPos)
        particle:SetControlPoint(1, curPos)
    end

    _projCounter = _projCounter + 1
    local hookName = "ReqinAqueux_Proj_" .. _projCounter

    local function cleanup()
        if IsValid(particle) then
            particle:StopEmission(false, true)
        end
        if IsValid(mdl) then mdl:Remove() end
        hook.Remove("Think", hookName)
    end

    hook.Add("Think", hookName, function()
        if not IsValid(mdl) then
            hook.Remove("Think", hookName)
            return
        end

        if not IsValid(target) or not target:Alive() then
            cleanup()
            return
        end

        local tPos = target:GetPos() + Vector(0, 0, 45)
        local dt   = FrameTime()
        local dist = curPos:Distance(tPos)

        if dist <= speed * dt then
            cleanup()
        else
            curPos = curPos + (tPos - curPos):GetNormalized() * speed * dt
            if IsValid(particle) then
                particle:SetControlPoint(0, startPos)
                particle:SetControlPoint(1, curPos)
            end
        end
    end)
end)

function ENT:Draw()
    self:DrawModel()
end

