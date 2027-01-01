-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/acoustics.lua
local S = LP_Sono
local cfg = S.Acoustics
local doors = {prop_door_rotating=true,func_door=true,func_door_rotating=true,func_movelinear=true}
local queue,first,last={},1,0
local function obstruction(ent)
    if ent.LPDevice or ent:IsPlayer() or ent:IsNPC() then return false end
    return true
end

-- File commune aux régies. Une enceinte en attente n'est inscrite qu'une fois.
local roomAt,enclosure=0,0
function S.TraceAudio(ear)
    local budget=cfg.tracesPerTick
    if first<=last and RealTime()>=roomAt and budget>1 then
        local roof=util.TraceLine({start=ear,endpos=ear+Vector(0,0,420),mask=MASK_SOLID,filter=obstruction})
        S.UnderRoof=roof.Hit and not roof.HitSky
        roomAt=RealTime()+1
        budget=budget-1
    end
    enclosure=enclosure+((S.UnderRoof and 1 or 0)-enclosure)*.12
    for i=1,math.min(last-first+1,budget) do
        local e=queue[first]
        queue[first]=nil
        first=first+1
        if IsValid(e) then
            e.lpWaiting=nil
            local hit=util.TraceLine({start=ear,endpos=S.SoundOrigin(e),mask=MASK_SOLID,filter=obstruction})
            local transmission=1
            if hit.Hit then
                if IsValid(hit.Entity) and doors[hit.Entity:GetClass()] then
                    transmission=cfg.door
                elseif hit.MatType==MAT_GLASS then
                    transmission=cfg.glass
                elseif hit.HitWorld then
                    transmission=cfg.wall
                else
                    transmission=cfg.prop
                end
            end
            if e.LPKind=="sub" then transmission=math.sqrt(transmission) end
            e.lpTarget=transmission
            e.lpTraceAt=RealTime()+cfg.interval
        end
    end
    if first>last then first,last=1,0 end
end

function S.Directivity(line,dot,dist)
    local rear=cfg.rear[line]
    local front=math.Clamp((dot+1)/2,0,1)
    local beam=rear+(1-rear)*front^(line=="festival" and 3 or 1.5)
    -- Près des façades, réduire le creux latéral entre les deux enceintes.
    -- Les murs, la portée et les réglages de zone restent appliqués séparément.
    local near=dist and math.Clamp((500-dist)/320,0,1) or 0
    return beam+(1-beam)*near*.76
end

function S.QueueAudioTrace(e)
    if not e.lpWaiting and (e.lpTraceAt or 0)<=RealTime() then
        last=last+1
        queue[last]=e
        e.lpWaiting=true
    end
end
local function contribution(e,d,ear,p)
    local dist=ear:Distance(p)
    if dist>=d:GetRadius() then return 0 end
    local gain=S.AudioGain(e,d,dist)
    if gain<=0 then return 0 end
    S.QueueAudioTrace(e)
    if e.LPKind=="speaker" and dist>1 then
        local dot=math.Clamp(S.SoundDot(e,ear-p,dist),-1,1)
        local axis=S.Directivity(S.Product(e).line,dot,dist)
        -- Moins de diffusion latérale à ciel ouvert, même à courte distance derrière la caisse.
        axis=axis*(1+math.min(0,dot)*.28)
        gain=gain*(axis+(1-axis)*enclosure*.18)
        e.lpFacing=dot
    end
    -- Entrée progressive, y compris au premier passage derrière une cloison.
    local previous=e.lpTransmission or cfg.wall
    e.lpTransmission=previous+((e.lpTarget or cfg.wall)-previous)*0.4
    local result=gain*e.lpTransmission
    if e.LPProduct=="retour" then result=result*e:GetFoldMusic()/100 end
    return result,dist
end

-- Chaque façade contribue au niveau et à la balance selon sa puissance reçue.
local function add(out,item,fader,low)
    local raw,e,pan=item[1],item[2],item[3]
    local gain=raw*fader
    if gain<=0 then return end
    local weight=gain*gain
    out.weight=out.weight+weight
    out.pan=out.pan+pan*weight
    out.best=math.max(out.best,gain)
    out.low=out.low+low*weight
    local clarity=(.45+.55*(e.lpTransmission or 1))*(1+.35*math.min(0,e.lpFacing or 0))
    out.high=(out.high or 0)+clarity*weight
end

local function finish(out)
    if out.weight<=0 then return end
    out.pan=math.Clamp(out.pan/out.weight,-1,1)
    out.low=out.low/out.weight
    out.high=out.high/out.weight
    -- La couverture s'additionne avec un plafond pour les enceintes empilées.
    out.level=math.min(out.best*1.25,math.sqrt(out.weight))
end

function S.Coverage(d,list,ear,video)
    local zones={}
    local function output() return {weight=0,best=0,pan=0,low=0,level=0} end
    local a,b=output(),output()
    local v=video and output() or nil
    local listenerRight=EyeAngles():Right()
    local x=d:GetCross()*math.pi/200
    local left=d:GetCross()==100 and 0 or math.cos(x)
    local right=math.sin(x)
    local inRange=false
    for _,e in ipairs(list) do
        if IsValid(e) and e:GetDesk()==d and S.IsAudio(e) and S.On(e) and not e:GetMuted() then
            local i=math.Clamp(e:GetSoundZone(),1,4)
            local z=zones[i]
            if not z then
                z={level=d["GetZoneLevel"..i](d)/100,route=d["GetZoneRoute"..i](d),
                    muted=d["GetZoneMute"..i](d)==1,low=0,speakers={}}
                zones[i]=z
            end
            if not z.muted and z.level>0 then
                local p=S.SoundOrigin(e)
                local gain,dist=contribution(e,d,ear,p)
                if gain>0 then
                    if e.LPKind=="sub" then
                        -- Addition en puissance, bornée pour les piles de caissons.
                        z.low=z.low+gain*gain
                    else
                        inRange=true
                        -- Lisser un changement de zone sans retarder une coupure.
                        local level=gain*z.level
                        if e.lpZone and e.lpZone~=i then e.lpZoneBlend=1 end
                        e.lpZone=i
                        if e.lpZoneBlend and e.lpZoneBlend>.01 then
                            level=level+((e.lpLastGain or level)-level)*e.lpZoneBlend
                            e.lpZoneBlend=e.lpZoneBlend*.55
                        end
                        e.lpLastGain=level
                        local pan=math.Clamp(listenerRight:Dot(p-ear)/math.max(1,dist),-1,1)
                        z.speakers[#z.speakers+1]={level,e,pan}
                    end
                end
            end
        end
    end
    for _,z in pairs(zones) do
        z.low=math.min(1.25,math.sqrt(z.low))*d:GetBass()/100
        for _,item in ipairs(z.speakers) do
            if z.route==1 then
                a.routed,b.routed=true,true
                add(a,item,left,z.low)
                add(b,item,right,z.low)
            elseif z.route==2 then a.routed=true add(a,item,1,z.low)
            elseif z.route==3 then b.routed=true add(b,item,1,z.low) end
            if v and (z.route==1 or z.route==4) then add(v,item,1,0) end
        end
    end
    finish(a)
    finish(b)
    if v then finish(v) end
    return a,b,inRange,v
end

