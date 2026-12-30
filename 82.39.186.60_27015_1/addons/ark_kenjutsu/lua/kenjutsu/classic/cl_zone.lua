-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_zone.lua
if not CLIENT then return end
local P=ARK_KEN_CLASSIC
if P.ZoneVisual then P.ZoneVisual.Clear() end
hook.Remove("PostDrawTranslucentRenderables","ArkaiaKenClassic_ZoneRing")
local F={Active={}};P.ZoneVisual=F
local names={ground="arkaia_classic_ark_e_ground_v3",aura="arkaia_classic_ark_e_aura_v1",blink="arkaia_classic_ark_e_dash_forward_v1",side="arkaia_classic_ark_e_dash_side_v1",hit="arkaia_classic_ark_e_hit_v1",hit_alt="arkaia_classic_ark_e_hit_alt_v1",final="arkaia_classic_ark_e_final_v1"}
function F.Preload()
    if F.Loaded then return true end
    for _,path in ipairs({"particles/arkaia_classic_ark_e_user_v3.pcf"}) do
        if not file.Exists(path,"GAME") then return false end
        game.AddParticles(path)
    end
    for role,name in pairs(names) do
        PrecacheParticleSystem(name)
        local count=role=="ground" and 4 or role=="aura" and 2 or (role=="blink" or role=="side") and 1 or 0
        for i=1,count do PrecacheParticleSystem(name.."_child_"..i) end
    end
    F.Loaded=true;return true
end
function F.Clear(owner,grace)
    if P.ChosenSlashes then P.ChosenSlashes.ClearZone(owner) end
    for i=#F.Active,1,-1 do
        local r=F.Active[i]
        if not owner or r.owner==owner then
            if grace then
                if not r.ending then
                    r.ending=true;r.expires=math.min(r.expires,CurTime()+.55)
                    if IsValid(r.fx) then r.fx:StopEmission(false,false) end
                end
            else
                if IsValid(r.fx) then r.fx:StopEmission(false,true) end
                table.remove(F.Active,i)
            end
        end
    end
end
function F.Emit(owner,kind,pos,angle,life)
    if #F.Active>=96 or not names[kind] or not IsValid(owner) or (P.VFX and not P.VFX:GetBool()) then return end
    local viewer=LocalPlayer()
    if not IsValid(viewer) or viewer:EyePos():DistToSqr(pos)>1600^2 or not F.Preload() then return end
    local fx
    if kind=="aura" then fx=CreateParticleSystem(owner,names[kind],PATTACH_ABSORIGIN_FOLLOW,0)
    else fx=CreateParticleSystemNoEntity(names[kind],pos,angle) end
    if not IsValid(fx) then return end
    fx:SetControlPoint(0,pos);fx:SetControlPoint(1,pos+angle:Forward()*35);fx:SetControlPointOrientation(0,angle)
    if kind=="aura" then fx:SetControlPointEntity(0,owner) end
    local r={owner=owner,kind=kind,fx=fx,expires=CurTime()+life};F.Active[#F.Active+1]=r;return r
end
net.Receive("arkaia_ken_classic_zone_v1",function()
    local p=net.ReadEntity();local kind=net.ReadUInt(3)
    local pos,other=net.ReadVector(),net.ReadVector();local index=net.ReadUInt(4);local life=net.ReadFloat()
    if kind==3 then
        if P.EndZoneCamera then P.EndZoneCamera(p) end
        if P.CombatAudio then P.CombatAudio.EndZone(p);if life>0 then P.CombatAudio.Zone("release",pos,index) end end
        F.Clear(p,life>0);return
    end
    if not IsValid(p) then return end
    if kind==0 then
        F.Clear(p)
        if P.BeginZoneCamera then P.BeginZoneCamera(p,pos,life) end
        F.Emit(p,"ground",pos+Vector(0,0,3),Angle(0,0,0),math.min(life,8))
        F.Emit(p,"aura",p:WorldSpaceCenter(),p:GetAngles(),math.min(life,8))
        if P.CombatAudio then P.CombatAudio.BeginZone(p,pos) end
    elseif kind==1 then
        local angle=(other-pos):Angle();local at=other+Vector(0,0,35)
        F.Emit(p,"blink",at,angle,.5);F.Emit(p,"side",at,angle,.5)
        if P.CombatAudio and not P.CombatAudio.ActivateZone(p,other) then P.CombatAudio.Zone("blink",other,index) end
    elseif kind==2 then
        F.Emit(p,life==1 and "final" or (index%2==1 and "hit" or "hit_alt"),pos,(pos-other):Angle(),.65)
        if P.CombatAudio then P.CombatAudio.Zone(life==1 and "final" or "contact",pos,index) end
    elseif kind==4 and P.CombatAudio then P.CombatAudio.Contact(pos,false,true,false,{action="zone"}) end
end)
hook.Add("Think","ArkaiaKenClassic_ZoneFX",function()
    if P.VFX and not P.VFX:GetBool() then F.Clear();return end
    local now=CurTime()
    for i=#F.Active,1,-1 do
        local r=F.Active[i]
        if not IsValid(r.owner) or not r.owner:Alive() or now>=r.expires or not IsValid(r.fx) then
            if IsValid(r.fx) then r.fx:StopEmission(false,true) end
            table.remove(F.Active,i)
        end
    end
end)
hook.Add("PostCleanupMap","ArkaiaKenClassic_ZoneFX",function()F.Clear()end)
hook.Add("ShutDown","ArkaiaKenClassic_ZoneFX",function()F.Clear()end)

