-- oink.industries
-- lua source: addons/ark_dependance/lua/ark_dependance/cl_lab_effects.lua
local L=ARK_LAB
local available=file.Exists("particles/zmlab2_fx.pcf","GAME")
if available then
    game.AddParticles("particles/zmlab2_fx.pcf")
    for _,name in ipairs({"zmlab2_filter_exhaust","zmlab2_frozen_gas","zmlab2_methsludge_fill"}) do PrecacheParticleSystem(name) end
end
local specs={
    [1]={particle="zmlab2_filter_exhaust",pos=Vector(23.1,0,55),sound="ambient/machines/city_ventpump_loop1.wav"},
    [2]={particle="zmlab2_frozen_gas",pos=Vector(17,0,41.5),sound="zmlab2/compressor_loop.wav"},
    [3]={particle="zmlab2_methsludge_fill",pos=Vector(0,0,30),sound="ambient/machines/city_ventpump_loop1.wav"},
}
function L.StopMachineFX(e)
    if e.ArkLabSound then e.ArkLabSound:Stop();e.ArkLabSound=nil end
    -- Le moteur detruit la particule en meme temps que l'entite qui la porte.
    -- La poignee Lua, elle, survit et pointe dans le vide : l'utiliser leve
    -- « Tried to use a NULL CNewParticleEffect! ». C'est le cas a chaque
    -- OnRemove de machine (15/09/2026). On oublie la poignee AVANT de s'en
    -- servir, et on ne l'arrete que si elle vaut encore quelque chose.
    local fx=e.ArkLabParticle
    e.ArkLabParticle=nil
    if fx and fx:IsValid() then fx:StopEmission(false,true) end
end
function L.MachineFX(e)
    local p=LocalPlayer()
    local kind=L.Classes[e:GetClass()]
    local spec=specs[kind]
    if not spec or not IsValid(p) then return end
    local running=e:GetNWInt("ArkLab_Stage",0)>0 and e:GetNWInt("ArkLab_Finish",0)>os.time()+(L.ServerOffset or 0)
    local near=p:GetPos():DistToSqr(e:GetPos())<700*700
    if near and kind==1 then
        e.ArkLid=Lerp(0.2,e.ArkLid or 0,running and 0 or 0.6)
        if math.abs((e.ArkLastLid or -1)-e.ArkLid)>0.001 then
            e:SetPoseParameter("zmlab2_deckel_move",e.ArkLid);e:InvalidateBoneCache();e.ArkLastLid=e.ArkLid
        end
    end
    if not running or not near then L.StopMachineFX(e);return end
    if not e.ArkLabSound then
        e.ArkLabSound=CreateSound(e,spec.sound)
        if e.ArkLabSound then e.ArkLabSound:PlayEx(0.28,100) end
    end
    if available and not e.ArkLabParticle then
        local offset=spec.pos
        if kind==3 then
            local attachment=e:GetAttachment(2)
            if attachment then offset=e:WorldToLocal(attachment.Pos) end
        end
        e.ArkLabParticle=CreateParticleSystem(e,spec.particle,PATTACH_ABSORIGIN_FOLLOW,0,offset)
    end
end

