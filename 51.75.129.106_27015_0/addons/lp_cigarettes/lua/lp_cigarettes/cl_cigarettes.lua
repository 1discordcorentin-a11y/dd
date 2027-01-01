-- oink.industries
-- lua source: addons/lp_cigarettes/lua/lp_cigarettes/cl_cigarettes.lua
--[[-------------------------------------------------------------------------
    lp_cigarettes : client
    - Fumée au bout des cigarettes allumées (un seul émetteur partagé, particules seulement pour les cigarettes dessinées)
    - Effets de l'addon d'origine retirés s'il est installé (flou d'écran, filtres, son déformé)
---------------------------------------------------------------------------]]
local emetteur

-- petite volute au point pos (appelée au plus toutes les 0,2 s par cigarette)
function LPCig.Volute(pos, taille)
    if not emetteur or not emetteur:IsValid() then emetteur = ParticleEmitter(pos, false) end
    if not emetteur then return end
    emetteur:SetPos(pos)
    local p = emetteur:Add("particle/smokesprites_000" .. math.random(1, 9), pos)
    if not p then return end
    p:SetVelocity(Vector(math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(6, 10)))
    p:SetGravity(Vector(0, 0, 4))
    p:SetAirResistance(30)
    p:SetDieTime(math.Rand(1.4, 2.2))
    p:SetStartAlpha(50)
    p:SetEndAlpha(0)
    p:SetStartSize(taille or 0.6)
    p:SetEndSize((taille or 0.6) * 6)
    p:SetRoll(math.Rand(0, 360))
    p:SetRollDelta(math.Rand(-0.4, 0.4))
    p:SetColor(200, 200, 200)
end

-- mégot jeté par le fumeur (objet client, disparaît au bout de 8 s)
function LPCig.Megot(ply)
    if not IsValid(ply) then return end
    local prop = ents.CreateClientProp("models/customhq/ciglit_w.mdl")
    if not IsValid(prop) then return end
    prop:SetPos(ply:EyePos() + ply:EyeAngles():Forward() * 8 - Vector(0, 0, 6))
    prop:Spawn()
    prop:PhysicsInit(SOLID_VPHYSICS)
    prop:SetMoveType(MOVETYPE_VPHYSICS)
    local phys = prop:GetPhysicsObject()
    if IsValid(phys) then
        phys:Wake()
        phys:SetVelocity(ply:GetVelocity() + ply:EyeAngles():Forward() * 150)
        phys:AddAngleVelocity(Vector(200, 200, 50))
    end
    timer.Simple(8, function() if IsValid(prop) then prop:Remove() end end)
end

hook.Add("Initialize", "LPCig.OrigineClient", function()
    hook.Remove("PostDrawOpaqueRenderables", "smokesystem_weaponeffects")
    hook.Remove("RenderScreenspaceEffects", "smokesystem_drugeffects")
end)

