-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_air_crouch.lua
-- Visual-only ordinary crouch/jump. Combat controllers call Reset and take priority.

local P=ARK_KEN_CLASSIC
local A={states=setmetatable({},{__mode="k"}),clips={}}
P.AirCrouch=A
A.clips["crouch_idle"]={sequence="Arkaia_Crouch_idle",duration=1.0,loop=true,moving=false,reference_speed=55}
A.clips["crouch_in"]={sequence="Arkaia_Crouch_in",duration=0.4666666666666667,loop=false,moving=false,reference_speed=55}
A.clips["crouch_out"]={sequence="Arkaia_Crouch_out",duration=0.5333333333333333,loop=false,moving=false,reference_speed=55}
A.clips["crouch_forward"]={sequence="Arkaia_Crouch_forward",duration=0.7333333333333333,loop=true,moving=true,reference_speed=55}
A.clips["crouch_back"]={sequence="Arkaia_Crouch_back",duration=0.7333333333333333,loop=true,moving=true,reference_speed=55}
A.clips["crouch_left"]={sequence="Arkaia_Crouch_left",duration=0.7333333333333333,loop=true,moving=true,reference_speed=55}
A.clips["crouch_right"]={sequence="Arkaia_Crouch_right",duration=0.7333333333333333,loop=true,moving=true,reference_speed=55}
A.clips["single_start_idle"]={sequence="Arkaia_Single_Air_start_idle",duration=0.4166666666666667,loop=false,moving=false,reference_speed=55}
A.clips["single_start_forward"]={sequence="Arkaia_Single_Air_start_forward",duration=0.75,loop=false,moving=false,reference_speed=55}
A.clips["single_start_back"]={sequence="Arkaia_Single_Air_start_back",duration=0.75,loop=false,moving=false,reference_speed=55}
A.clips["single_start_left"]={sequence="Arkaia_Single_Air_start_left",duration=0.75,loop=false,moving=false,reference_speed=55}
A.clips["single_start_right"]={sequence="Arkaia_Single_Air_start_right",duration=0.75,loop=false,moving=false,reference_speed=55}
A.clips["single_end_idle"]={sequence="Arkaia_Single_Air_end_idle",duration=0.5833333333333334,loop=false,moving=false,reference_speed=55}
A.clips["single_end_forward"]={sequence="Arkaia_Single_Air_end_forward",duration=0.5833333333333334,loop=false,moving=false,reference_speed=55}
A.clips["single_end_back"]={sequence="Arkaia_Single_Air_end_back",duration=0.5833333333333334,loop=false,moving=false,reference_speed=55}
A.clips["single_end_left"]={sequence="Arkaia_Single_Air_end_left",duration=0.5833333333333334,loop=false,moving=false,reference_speed=55}
A.clips["single_end_right"]={sequence="Arkaia_Single_Air_end_right",duration=0.5833333333333334,loop=false,moving=false,reference_speed=55}
A.clips["single_loop_idle"]={sequence="Arkaia_Single_Air_loop_idle",duration=0.3333333333333333,loop=true,moving=false,reference_speed=55}
-- Les sauts a deux lames (Kenjutsu Expert) : meme forme, famille « dual ».
A.clips["dual_start_idle"]={sequence="Arkaia_Dual_Air_start_idle",duration=0.43333333333333335,loop=false,moving=false,reference_speed=55}
A.clips["dual_start_forward"]={sequence="Arkaia_Dual_Air_start_forward",duration=0.7666666666666667,loop=false,moving=false,reference_speed=55}
A.clips["dual_start_back"]={sequence="Arkaia_Dual_Air_start_back",duration=0.7666666666666667,loop=false,moving=false,reference_speed=55}
A.clips["dual_start_left"]={sequence="Arkaia_Dual_Air_start_left",duration=0.7666666666666667,loop=false,moving=false,reference_speed=55}
A.clips["dual_start_right"]={sequence="Arkaia_Dual_Air_start_right",duration=0.7666666666666667,loop=false,moving=false,reference_speed=55}
A.clips["dual_end_idle"]={sequence="Arkaia_Dual_Air_end_idle",duration=0.6,loop=false,moving=false,reference_speed=55}
A.clips["dual_end_forward"]={sequence="Arkaia_Dual_Air_end_forward",duration=0.6,loop=false,moving=false,reference_speed=55}
A.clips["dual_end_back"]={sequence="Arkaia_Dual_Air_end_back",duration=0.6,loop=false,moving=false,reference_speed=55}
A.clips["dual_end_left"]={sequence="Arkaia_Dual_Air_end_left",duration=0.6,loop=false,moving=false,reference_speed=55}
A.clips["dual_end_right"]={sequence="Arkaia_Dual_Air_end_right",duration=0.6,loop=false,moving=false,reference_speed=55}
A.clips["dual_loop_idle"]={sequence="Arkaia_Dual_Air_loop_idle",duration=0.35,loop=true,moving=false,reference_speed=55}
for name,d in pairs(A.clips) do P.Data["mob_"..name]={sequence=d.sequence,duration=d.duration,base_activity=true,supplemental_movement=true,loop=d.loop} end

function A.Reset(p,family)
    if not family or (A.states[p] and A.states[p].family==family) then A.states[p]=nil end
end
local function direction(p,v)
    if v:Length2D()<12 then return "idle" end
    local ang=Angle(0,p:EyeAngles().y,0)
    local f,r=v:Dot(ang:Forward()),v:Dot(ang:Right())
    if math.abs(f)>=math.abs(r) then return f>=0 and "forward" or "back" end
    return r>=0 and "right" or "left"
end
local function switch(s,name,now,carry)
    if s.name~=name then
        local old=A.clips[s.name]
        local phase=carry and old and ((now-s.at)/old.duration)%1 or 0
        s.name=name;s.at=now-phase*A.clips[name].duration
    end
end
function A.Select(p,v,family)
    if not IsValid(p) or not p:Alive() or p:InVehicle()
        or (p.GetMoveType and MOVETYPE_WALK and p:GetMoveType()~=MOVETYPE_WALK)
        or (p.WaterLevel and p:WaterLevel()>=2) then A.Reset(p);return end
    local now=CurTime();local ground=p:OnGround();local duck=p.Crouching and p:Crouching() or false
    local s=A.states[p]
    if not s or s.family~=family or s.model~=p:GetModel() then
        s={family=family,model=p:GetModel(),ground=ground,duck=false,at=now,airAt=now}
        A.states[p]=s
        if not ground then s.airAt=now;s.launch=v.z>0;switch(s,family.."_"..(s.launch and "start_"..direction(p,v) or "loop_idle"),now) end
    end
    if not ground then
        if s.ground then
            s.airAt=now;s.launch=v.z>20;s.name=nil
            switch(s,family.."_"..(s.launch and "start_"..direction(p,v) or "loop_idle"),now)
        end
        if not s.launch or v.z<=0 or now-s.airAt>=.20 then switch(s,family.."_loop_idle",now) end
    elseif not s.ground then
        s.landed=now;s.name=nil
        if duck then switch(s,"crouch_idle",now)
        else switch(s,family.."_end_"..direction(p,v),now) end
    elseif duck then
        if not s.duck then s.name=nil;switch(s,"crouch_in",now) end
        if s.name~="crouch_in" or now-s.at>=.22 then
            local dir=direction(p,v);switch(s,"crouch_"..dir,now,true)
        end
    elseif s.duck then
        s.name=nil;switch(s,"crouch_out",now)
    elseif s.name=="crouch_out" then
        if now-s.at>=.22 then s.name=nil end
    elseif s.name and s.name:find("_end_",1,true) then
        if now-s.at>=.28 then s.name=nil end
    else s.name=nil end
    s.ground=ground;s.duck=duck
    if not s.name then return end
    local d=A.clips[s.name]
    s.duration=d.duration
    if s.name=="crouch_in" or s.name=="crouch_out" then s.duration=.22
    elseif s.name:find("_start_",1,true) then s.duration=.20
    elseif s.name:find("_end_",1,true) then s.duration=.28 end
    s.rate=d.moving and math.Clamp(v:Length2D()/d.reference_speed,0,3) or 1
    return "mob_"..s.name
end
function A.Update(p)
    local s=A.states[p];local d=s and A.clips[s.name]
    if not d then return end
    -- Integrate phase rather than multiplying total time by a changing speed.
    local now=CurTime()
    if d.loop then
        if s.phaseName~=s.name then
            s.phase=(d.moving and s.phaseName and A.clips[s.phaseName] and A.clips[s.phaseName].moving) and (s.phase or 0) or 0
            s.phaseName=s.name;s.last=now
        end
        s.phase=((s.phase or 0)+math.max(0,now-(s.last or now))*(s.rate or 1)/d.duration)%1
        s.last=now;p:SetCycle(s.phase)
    else s.phaseName=nil;p:SetCycle(math.Clamp((now-s.at)/s.duration,0,.9999)) end
    p:SetPlaybackRate(0);return true
end
hook.Add("EntityRemoved","ArkaiaKenClassic_AirCrouchCleanup",function(p) A.Reset(p) end)

