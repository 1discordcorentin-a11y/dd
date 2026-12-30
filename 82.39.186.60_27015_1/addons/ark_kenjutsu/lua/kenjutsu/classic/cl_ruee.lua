-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_ruee.lua
if not CLIENT then return end
local P=ARK_KEN_CLASSIC
if P.RueeVisual then P.RueeVisual.Clear() end
local F={Active={},Actors={}};P.RueeVisual=F
local counts={slash=4,aura=2,hitbig=0,hit=0,finish=3}
game.AddParticles('particles/arkaia_classic_ark_ruee_v7.pcf')
for role,n in pairs(counts) do
    local name='arkaia_classic_ark_ruee_'..role..'_v7';PrecacheParticleSystem(name)
    for i=1,n do PrecacheParticleSystem(name..'_child_'..i) end
end
-- Compose the PCF's local correction with the full shot direction (pitch included).
local function slashAngle(dir,roll)
    local _,angle=LocalToWorld(Vector(0,0,0),Angle(175.9,180,roll),Vector(0,0,0),dir:Angle())
    return angle
end
local function emit(owner,role,pos,angle,life,follow)
    if #F.Active>=64 or (P.VFX and not P.VFX:GetBool()) then return end
    local viewer=LocalPlayer();if not IsValid(viewer) or viewer:EyePos():DistToSqr(pos)>2500^2 then return end
    local name='arkaia_classic_ark_ruee_'..role..'_v7'
    local fx
    if role=='aura' then
        fx=CreateParticleSystem(owner,name,PATTACH_ABSORIGIN_FOLLOW,0)
    else fx=CreateParticleSystemNoEntity(name,pos,angle) end
    if not IsValid(fx) then return end
    if role=='aura' then pos=owner:GetPos();fx:SetControlPointEntity(0,owner) end
    fx:SetControlPoint(0,pos);fx:SetControlPoint(1,pos+angle:Forward()*50);fx:SetControlPointOrientation(0,angle)
    F.Active[#F.Active+1]={owner=owner,role=role,fx=fx,angle=angle,expires=CurTime()+life,follow=follow}
end
function F.Clear(owner)
    for i=#F.Active,1,-1 do
        local r=F.Active[i]
        if not owner or owner==r.owner then if IsValid(r.fx) then r.fx:StopEmission(false,true) end;table.remove(F.Active,i) end
    end
    if owner then F.Actors[owner]=nil else F.Actors={} end
end
local function endCharge(owner)
    F.Actors[owner]=nil
    for i=#F.Active,1,-1 do
        local r=F.Active[i]
        if r.owner==owner and r.follow then
            if IsValid(r.fx) then r.fx:StopEmission(false,false) end
            r.follow=nil;r.expires=math.min(r.expires,CurTime()+.15)
        end
    end
end
local audioFiles={slash='b_slash.wav',ground='b_explosion.wav',launch='b_hit.wav'}
for _,name in pairs(audioFiles) do util.PrecacheSound('slayn/arkaia/arkaia_ken_classic/'..name) end
local function audio(name,pos,pitch,volume)
    local cv=nil;if cv and not cv:GetBool() then return end
    sound.Play('slayn/arkaia/arkaia_ken_classic/'..audioFiles[name],pos,name=="slash" and 91 or 85,pitch,volume)
end
net.Receive('arkaia_ken_classic_ruee_v2',function()
    local kind,p=net.ReadUInt(3),net.ReadEntity();local pos,dir=net.ReadVector(),net.ReadVector()
    if kind==3 then endCharge(p);return end
    if not IsValid(p) then return end
    local yaw=dir:Angle().y;local angle=Angle(0,yaw,0)
    if kind==0 then
        F.Clear(p);emit(p,'aura',p:GetPos(),angle,.5,'body')
    elseif kind==4 then
        F.Clear(p)
        local life=P.RueeConfig.range/P.RueeConfig.speed+.5
        F.Actors[p]={dir=dir,pos=pos,born=CurTime(),expires=CurTime()+life,projectile=true}
        for _,roll in ipairs({47.4,137.4}) do emit(p,'slash',pos,slashAngle(dir,roll),life,'x') end
        audio('slash',pos,100,1)
    elseif kind==1 then
        endCharge(p);emit(p,'finish',pos,angle,1.2);audio('ground',pos,100,.9)
    elseif kind==2 then
        emit(p,'hitbig',pos,angle,.4);emit(p,'hit',pos,angle,.3);audio('launch',pos,100,.65)
    end
end)
hook.Add('Think','ArkaiaKenClassic_RueeFX',function()
    if P.VFX and not P.VFX:GetBool() then F.Clear();return end
    local now=CurTime()
    for p,s in pairs(F.Actors) do
        if not IsValid(p) or not p:Alive() or now>=s.expires then F.Clear(p)

        end
    end
    for i=#F.Active,1,-1 do
        local r=F.Active[i]
        if not IsValid(r.fx) or not IsValid(r.owner) or not r.owner:Alive() or now>=r.expires then
            if IsValid(r.fx) then r.fx:StopEmission(false,true) end;table.remove(F.Active,i)
        elseif r.follow and F.Actors[r.owner] then
            local s=F.Actors[r.owner]
            local pos=s.pos+s.dir*math.min(P.RueeConfig.range,(now-s.born)*P.RueeConfig.speed)
            if r.role=='aura' then pos=r.owner:GetPos() end
            r.fx:SetControlPoint(0,pos);r.fx:SetControlPoint(1,pos+r.angle:Forward()*50);r.fx:SetControlPointOrientation(0,r.angle)
        end
    end
end)
hook.Add('PostCleanupMap','ArkaiaKenClassic_RueeFX',function()F.Clear()end)
hook.Add('ShutDown','ArkaiaKenClassic_RueeFX',function()F.Clear()end)

