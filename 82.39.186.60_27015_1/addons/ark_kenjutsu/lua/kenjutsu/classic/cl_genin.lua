-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_genin.lua
if not CLIENT then return end
local P=ARK_KEN_CLASSIC
if P.GeninVisual then P.GeninVisual.Clear() end
local F={Shots={},Dashes={},Impacts={},Cuts=setmetatable({},{__mode="k"})};P.GeninVisual=F
local slashName="arkaia_classic_ark_genin_selected_v1"
local offerName="arkaia_classic_ark_t_offer_v2"
local hitName="arkaia_classic_ark_t_hit_v2"
function F.Preload()
    if F.Loaded then return true end
    if not file.Exists("particles/arkaia_classic_ark_genin_selected_v1.pcf","GAME") then return false end
    game.AddParticles("particles/arkaia_classic_ark_genin_selected_v1.pcf")
    PrecacheParticleSystem(slashName)
    for i=1,4 do PrecacheParticleSystem(slashName.."_child_"..i) end
    if not file.Exists("particles/arkaia_classic_ark_t_user_v2.pcf","GAME") then return false end
    game.AddParticles("particles/arkaia_classic_ark_t_user_v2.pcf")
    PrecacheParticleSystem(offerName)
    for i=1,4 do PrecacheParticleSystem(offerName.."_child_"..i) end
    PrecacheParticleSystem(hitName)
    F.Loaded=true;return true
end
F.Preload()
function F.StopShot(id)
    local s=F.Shots[id]
    if s and IsValid(s.fx) then s.fx:StopEmission(false,true) end
    if s and IsValid(s.offer) then s.offer:StopEmission(false,true) end
    F.Shots[id]=nil
end
local sounds={dash="slayn/arkaia/arkaia_ken_classic/zone_blink.wav",cut="slayn/arkaia/arkaia_ken_classic/t_slash.wav",hit="slayn/arkaia/arkaia_ken_classic/t_hit.wav"}
for _,path in pairs(sounds) do if file.Exists("sound/"..path,"GAME") then util.PrecacheSound(path) end end
sounds.cut2="slayn/arkaia/arkaia_ken_classic/t_slash2.wav";sounds.cut3="slayn/arkaia/arkaia_ken_classic/t_slash3.wav"
util.PrecacheSound(sounds.cut2);util.PrecacheSound(sounds.cut3)
local function soundAt(kind,pos,pitch)
    local viewer=LocalPlayer()
    if IsValid(viewer) and viewer:EyePos():DistToSqr(pos)<1000^2 then sound.Play(sounds[kind],pos,kind=="dash" and 68 or 80,pitch or 100,kind=="dash" and .28 or 1) end
end
function F.Clear()
    for id in pairs(F.Shots) do F.StopShot(id) end
    for _,r in ipairs(F.Impacts) do if IsValid(r.fx) then r.fx:StopEmission(false,true) end end
    F.Shots={};F.Dashes={};F.Impacts={};F.Cuts=setmetatable({},{__mode="k"})
end
net.Receive("arkaia_ken_classic_genin",function()
    local kind,id,p=net.ReadUInt(3),net.ReadUInt(16),net.ReadEntity()
    local pos,dir=net.ReadVector(),net.ReadVector();local a,b,width=net.ReadFloat(),net.ReadFloat(),net.ReadFloat()
    if kind==3 then F.StopShot(id);return end
    if kind==4 then F.Dashes[p]=nil;F.Cuts[p]=nil;return end
    if kind==2 then
        F.StopShot(id)
        local viewer=LocalPlayer()
        if #F.Impacts<24 and not (P.VFX and not P.VFX:GetBool()) and IsValid(viewer) and viewer:EyePos():DistToSqr(pos)<1600^2 then
            local r={pos=pos,dir=dir,born=CurTime(),width=width}
            if F.Preload() then
                local ok,fx=pcall(CreateParticleSystemNoEntity,hitName,pos,dir:Angle())
                if ok and IsValid(fx) then fx:SetControlPoint(1,pos+dir*35);r.fx=fx end
            end
            F.Impacts[#F.Impacts+1]=r
        end
        soundAt("hit",pos);return
    end
    if not IsValid(p) then return end
    if kind==0 then soundAt("dash",pos)
    elseif kind==1 or kind==5 then
        local previous=F.Cuts[p]
        local index=kind==5 and 2 or (previous and previous.index==2 and CurTime()-previous.at<2 and 3 or 1)
        F.Cuts[p]={index=index,at=CurTime()}
        soundAt(index==1 and "cut" or "cut"..index,pos,100)
    end
    local viewer=LocalPlayer()
    if (P.VFX and not P.VFX:GetBool()) or not IsValid(viewer) or viewer:EyePos():DistToSqr(pos)>1600^2 then return end
    if kind==0 then F.Dashes[p]={owner=p,dir=dir,born=CurTime(),expires=CurTime()+a}
    elseif kind==1 or kind==5 then
        local count=0;for _ in pairs(F.Shots) do count=count+1 end
        if count<64 then
            F.StopShot(id)
            local s={owner=p,pos=pos,dir=dir,speed=a,range=b,width=width,born=CurTime(),expires=b>0 and CurTime()+b/a+.08 or CurTime()+75}
            s.angle=dir:Angle();s.angle.r=kind==5 and 45 or -45
            if F.Preload() then
                -- Keep the texture forward axis aligned with projectile travel.
                local angle=s.angle
                local ok,fx=pcall(CreateParticleSystemNoEntity,slashName,pos,angle)
                if ok and IsValid(fx) then s.fx=fx;fx:SetControlPoint(0,pos);fx:SetControlPointOrientation(0,angle) end
            end
            if F.Preload() then
                local angle=s.angle
                local ok,fx=pcall(CreateParticleSystemNoEntity,offerName,pos,angle)
                if ok and IsValid(fx) then s.offer=fx;fx:SetControlPoint(0,pos);fx:SetControlPointOrientation(0,angle) end
            end
            F.Shots[id]=s
        end
    end
end)
hook.Remove("PostDrawTranslucentRenderables","ArkaiaKenClassicGenin")
hook.Add("Think","ArkaiaKenClassicGeninVisual",function()
    if P.VFX and not P.VFX:GetBool() then F.Clear();return end
    local now=CurTime()
    for id,s in pairs(F.Shots) do
        if not IsValid(s.owner) or now>=s.expires then F.StopShot(id)
        else
            local pos=s.pos+s.dir*(s.range>0 and math.min(s.range,(now-s.born)*s.speed) or (now-s.born)*s.speed)
            if util.IsInWorld and not util.IsInWorld(pos) then F.StopShot(id)
            elseif not IsValid(s.fx) and not IsValid(s.offer) then F.StopShot(id)
            else
                -- Either PCF may finish first; the surviving layer must keep traveling.
                if IsValid(s.fx) then s.fx:SetControlPoint(0,pos);s.fx:SetControlPointOrientation(0,s.angle) end
                if IsValid(s.offer) then s.offer:SetControlPoint(0,pos);s.offer:SetControlPointOrientation(0,s.angle) end
            end
        end
    end
    for owner,s in pairs(F.Dashes) do if not IsValid(owner) or now>=s.expires then F.Dashes[owner]=nil end end
    for i=#F.Impacts,1,-1 do
        local r=F.Impacts[i]
        if now-r.born>=.55 then
            if IsValid(r.fx) then r.fx:StopEmission(false,true) end
            table.remove(F.Impacts,i)
        end
    end
end)
hook.Add("PostCleanupMap","ArkaiaKenClassicGeninVisual",F.Clear)
hook.Add("ShutDown","ArkaiaKenClassicGeninVisual",F.Clear)

