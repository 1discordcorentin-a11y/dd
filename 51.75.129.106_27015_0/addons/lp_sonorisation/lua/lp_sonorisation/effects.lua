-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/effects.lua
local S = LP_Sono
local fx = CreateClientConVar("lp_sono_fx","1",true,false,"Éclairages, écrans LED et fumée",0,1)
function S.EffectsEnabled() return fx:GetBool() and not S.HideForBench end
local flash = CreateClientConVar("lp_sono_flash","0",true,false,"Activer les stroboscopes",0,1)
local glow, beam = Material("sprites/light_glow02_add"), Material("cable/redlaser")
local sin = math.sin

local function lamp(e,p,c,power,size)
    local l = DynamicLight(e:EntIndex())
    if not l then return end
    l.pos, l.r, l.g, l.b = p,c.r,c.g,c.b
    l.brightness, l.size, l.decay, l.dietime = power*3,size,900,CurTime()+0.15
end

local enabled = CreateClientConVar("lp_sono_anim","1",true,false,"Têtes motorisées et optiques allumées",0,1)
local REST = 23                                  -- élévation déjà présente dans la pose de repos du modèle
local TILT_MIN, TILT_MAX = -108, 108             -- réglage ±90° plus balayage de 18° ; aucun contact sur cette course
local OPTIC, LIT = "models/lp_sonorisation/common_optic", "models/lp_sonorisation/common_optic_on"
matproxy.Add({
    name = "LPSonoOptic",
    init = function() end,
    bind = function(_,mat,ent)
        mat:SetVector("$color2",IsValid(ent) and ent.lpOptic or Vector(0,0,0))
    end
})

local function cache(e)
    if e.lpAnimModel == e:GetModel() then return end
    e.lpAttachment=nil
    e.lpAnimModel, e.lpSlot, e.lpLit, e.lpPose = e:GetModel(), nil, nil, nil
    e.lpPan, e.lpTilt = e:LookupBone("pan"), e:LookupBone("tilt")
    for i,name in ipairs(e:GetMaterials()) do
        if string.lower(name) == OPTIC then e.lpSlot = i-1 end      -- SetSubMaterial compte à partir de 0
    end
end

local function pose(e,yaw,elevation)
    if not e.lpPan or not e.lpTilt then return end
    elevation = math.Clamp(elevation,TILT_MIN,TILT_MAX)
    if e.lpPose == yaw and e.lpElevation == elevation then return end
    e.lpPose,e.lpElevation = yaw,elevation
    e:ManipulateBoneAngles(e.lpPan,Angle(0,yaw,0))
    e:ManipulateBoneAngles(e.lpTilt,Angle(REST-elevation,0,0))      -- écart au repos, pas l'angle absolu
    e:InvalidateBoneCache()
end

local function optic(e,color)
    if not e.lpSlot then return end
    e.lpOptic = color
    local lit = color ~= nil
    if e.lpLit == lit then return end
    e.lpLit = lit
    e:SetSubMaterial(e.lpSlot,lit and LIT or nil)
end

local function rest(e)
    cache(e)
    pose(e,0,REST)
    optic(e,nil)
end

-- La pose et le faisceau utilisent les mêmes angles, calculés une fois.
local function state(e,d,beat,power,cue,position)
    local k = e.LPKind
    if k == "speaker" or k == "sub" or k == "desk" then return end
    if k=="strobe" then
        if not flash:GetBool() then return end
        if cue then
            if S.LightCueBeat(d,position)%2>.14 then return end
        elseif d:GetReactive() and d:GetScene()~="Fixe" then
            if not d.lpMusicFlash then return end
        elseif beat%2>.14 then return end
    end
    local model = S.Product(e)
    power = power*model.gain
    local scene = d:GetScene()
    local t = beat*d:GetSpeed()/100
    local phase = e:EntIndex()%7 * 0.88
    local hue = d:GetHue()
    if cue then
        local clockBeat=S.LightCueBeat(d,position)
        local sweeping=cue.motion~=1
        if cue.hue<360 then hue=cue.hue elseif e:GetTint()>=0 then hue=e:GetTint() end
        local color=k=="strobe" and Color(255,255,255) or HSVToColor(hue,.82,1)
        local strength=cue.motion==3 and (.3+.7*(1-clockBeat%1)^2) or 1
        local motion=cue.motion==3 and clockBeat*.7 or position*d:GetSpeed()/50
        if k=="wash" and cue.motion==2 then strength=.25+.75*(.5+.5*sin(motion+phase)) end
        local moving=sweeping and not e:GetLockedAim()
        local pitch=-e:GetAimTilt()+(moving and sin(motion+phase)*18 or 0)
        local yaw=e:GetAimPan()+(moving and sin(motion*.72+phase)*46 or 0)
        return color,power*S.LightCueLevel(cue,position)/100*strength,sweeping and "Club" or "Fixe",motion,phase,pitch,yaw
    end
    if scene == "Festival" then
        hue = hue + math.floor(t/2)*45 + phase*30
        t = t*1.6
    elseif scene == "Club" then
        hue = hue + 45*sin(t*0.4+phase)
    elseif scene == "Lounge" then
        if k == "strobe" or k == "laser" then return end
        t, power = t*0.28,power*0.55
        hue = hue + 16*sin(t)
    else
        t, phase = 0,0
    end
    if e:GetTint()>=0 then hue = e:GetTint() end
    local c = k == "strobe" and Color(255,255,255) or HSVToColor(hue%360,0.82,1)
    local pitch = -e:GetAimTilt() + (e:GetLockedAim() and 0 or sin(t*0.85+phase)*18)
    local yaw = e:GetAimPan() + (e:GetLockedAim() and 0 or 46*sin(t*0.61+phase))
    return c, power, scene, t, phase, pitch, yaw
end

-- Les niveaux changent la finesse des effets, jamais les commandes de régie.
local quality=CreateClientConVar("lp_sono_quality","2",true,false,"Détail des effets",1,3)
local presets={
    {range=1600,lights=3,traces=14,near=450,rate=24,particles=12,rays=3,cells=8,fogLimit=48,stageParticles=72},
    {range=2600,lights=8,traces=32,near=950,rate=40,particles=28,rays=7,cells=16,fogLimit=96,stageParticles=168},
    {range=3000,lights=12,traces=56,near=1500,rate=60,particles=48,rays=11,cells=24,fogLimit=144,stageParticles=288}
}
local profile=presets[2]
local lightsLeft,lastTime=0,0
local function illuminate(e,p,c,power,size)
    if lightsLeft<=0 or e.lpDistance>profile.near+size then return end
    lightsLeft=lightsLeft-1
    lamp(e,p,c,power,size)
end

local function origin(e)
    local idx=e.lpAttachment
    if not idx then
        idx=e:LookupAttachment("light") or 0
        if idx>0 then e.lpAttachment=idx end
    end
    local a=idx>0 and e:GetAttachment(idx)
    return a and a.Pos or e:LocalToWorld(Vector(0,0,e:OBBMaxs().z+2))
end

local smokeTexture="particle/particle_smokegrenade"
local groundSmoke=CreateMaterial("lp_sono_ground_fog","UnlitGeneric",{
    ["$basetexture"]=smokeTexture,["$translucent"]="1",["$vertexcolor"]="1",["$vertexalpha"]="1"
})
local up=Vector(0,0,1)
local fogLanes={0,-.38,.38,-.76,.76}
local groundClouds={}
local fogSteps,fogEdgeSteps=6,3
local fogProbeMax=1+fogSteps*(2+fogEdgeSteps)+1 -- une reprise au pied d'un obstacle

local function fogOrigin(e,model)
    if e:GetModel()==model.model then return origin(e) end
    return e:LocalToWorld(Vector(e:OBBMaxs().x+2,0,e:OBBCenter().z))
end

local function smoke(e,emitter,model,rate,pos)
    local fog=model.fog
    local puff=emitter:Add(smokeTexture,pos)
    if not puff then return end
    local speed=fog.speed*(.55+.45*rate)*math.Rand(.9,1.15)
    puff:SetVelocity(e:GetForward()*speed + VectorRand()*15 - up*14)
    puff:SetGravity(Vector(0,0,-118))
    puff:SetAirResistance(32)
    puff:SetCollide(true)
    puff:SetBounce(0)
    puff:SetDieTime(math.Rand(.65,1.2))
    puff:SetStartAlpha(fog.alpha*(.6+.4*rate))
    puff:SetEndAlpha(0)
    puff:SetStartSize(math.Rand(5,8))
    puff:SetEndSize(fog.width*.34)
    puff:SetRoll(math.Rand(0,6.28))
    puff:SetRollDelta(math.Rand(-.4,.4))
    local grey=math.random(208,238)
    puff:SetColor(grey,grey,grey)
end

local function sampleFogLane(pos,forward,angle,reach,filter)
    local right=Vector(-forward.y,forward.x,0)
    local path=(forward+right*angle):GetNormalized()
    local probes=0
    local function trace(start,finish)
        probes=probes+1
        return util.TraceLine({start=start,endpos=finish,filter=filter,mask=MASK_SOLID})
    end
    local function floorAt(p,lift)
        local hit=trace(p+up*lift,p-up*112)
        if hit.Hit and not hit.StartSolid and hit.HitNormal.z>.45 then return hit.HitPos end
    end
    local first=floorAt(pos,4)
    if not first then return nil,probes end
    local lane={first,dir=path,reach=reach}
    local last=first
    local stride=path*(reach/fogSteps)
    for i=1,fogSteps do
        local front=last+up*9
        local nextFloor=floorAt(last+stride,18)
        local rise=nextFloor and math.max(0,nextFloor.z-last.z) or 0
        local wall=trace(front,front+stride+up*rise)
        if wall.StartSolid then break end
        if wall.Hit then
            lane.blocked=true
            local fraction=math.max(0,wall.Fraction-5*fogSteps/reach)
            if fraction<=.02 then break end
            nextFloor=floorAt(last+stride*fraction,18)
        end
        if not nextFloor then break end
        if last.z-nextFloor.z>10 then
            -- Garder le nuage sur le plateau jusqu'au bord avant de le faire tomber.
            local high,low=last,nextFloor
            for j=1,fogEdgeSteps do
                local middle=(high+low)*.5
                middle.z=last.z
                local floor=floorAt(middle,12)
                if floor and last.z-floor.z<8 then high=floor else low=floor or middle end
            end
            if high:DistToSqr(last)>1 then lane[#lane+1]=high end
            if low.z<high.z-8 and low:DistToSqr(nextFloor)>1 then lane[#lane+1]=low end
        end
        lane[#lane+1]=nextFloor
        last=nextFloor
        if wall.Hit then break end
    end
    lane.distance=(last-first):Dot(path)
    return lane,probes
end

local function queueGroundFog(state,lane,fog,rate,now,limit)
    if not lane or #groundClouds>=limit then return end
    local density=state.density
    local width=fog.width*math.Rand(.82,1.16)*(.72+.42*density)
    if lane.distance<lane.reach then width=math.min(width,math.max(18,lane.distance*.95)) end
    groundClouds[#groundClouds+1]={lane=lane,born=now+math.Rand(.07,.22),
        life=fog.lifetime*math.Rand(.9,1.14),travel=math.Rand(.74,1),width=width,height=fog.height*(.62+.57*density),
        rotation=math.Rand(0,360),opacity=fog.alpha*(.44+.56*density)*(.42+.58*rate),white=math.random(202,235)}
end

local fogCursor,smokeCredit,floorCredit,lastFog=0,1,fogProbeMax,0
hook.Add("Think","LP_SonoFog",function()
    local now=CurTime()
    local elapsed=now-lastFog
    lastFog=now
    if elapsed<0 then groundClouds={} end
    if not S.EffectsEnabled() then
        if #groundClouds>0 then groundClouds={} end
        return
    end
    for i=#groundClouds,1,-1 do
        local cloud=groundClouds[i]
        if now>=cloud.born+cloud.life then
            groundClouds[i]=groundClouds[#groundClouds]
            groundClouds[#groundClouds]=nil
        end
    end
    local machines=S.FogMachines
    if not machines or #machines==0 then return end
    local detail=presets[quality:GetInt()] or presets[2]
    smokeCredit=math.min(7,smokeCredit+math.max(0,elapsed)*detail.particles*1.6)
    floorCredit=math.min(fogProbeMax,floorCredit+math.max(0,elapsed)*detail.particles*2.7)
    if smokeCredit<1 then return end
    local eye=EyePos()
    local range=detail.range^2
    local first=fogCursor%#machines
    local emitter
    for offset=1,#machines do
        local index=(first+offset-1)%#machines+1
        local e=machines[index]
        if IsValid(e) and eye:DistToSqr(e:GetPos())<=range then
            local rate=S.FogOutput(e,now)
            local previous=e.lpLastSmoke or -math.huge
            local model=S.Product(e)
            if rate>0 and model and model.fog
                and (now<previous or now-previous>=model.fog.interval/math.sqrt(rate)) then
                local pos=fogOrigin(e,model)
                local direction=e:GetForward()
                local flat=Vector(direction.x,direction.y,0):GetNormalized()
                local state=e.lpGroundFog
                if not state or now<state.updated or pos:DistToSqr(state.pos)>144 or flat:Dot(state.dir)<.97 then
                    state={pos=pos,dir=flat,density=0,updated=now,probe=0,nextLane=1,spread=1,lanes={},
                        filter=function(other)
                            return other~=e and not other:IsPlayer() and not other:IsNPC()
                                and (not other.LPDevice or S.IsCableFloor(other))
                        end}
                    e.lpGroundFog=state
                end
                local gap=now-state.updated
                state.density=math.Approach(state.density,.40+.60*rate,math.min(gap,.35)*(.38+.22*rate))
                if gap>1 then state.density=0 end
                state.updated=now
                if now>=state.probe and floorCredit>=fogProbeMax then
                    local i=state.nextLane
                    local lane,probes=sampleFogLane(pos,flat,fogLanes[i],model.reach,state.filter)
                    state.lanes[i]=lane
                    state.nextLane=i%#fogLanes+1
                    state.probe=now+.22
                    floorCredit=floorCredit-probes
                end
                if not emitter then emitter=ParticleEmitter(eye) end
                if emitter then smoke(e,emitter,model,rate,pos) end
                local lane=state.lanes[state.spread] or state.lanes[1]
                state.spread=state.spread%#fogLanes+1
                queueGroundFog(state,lane,model.fog,rate,now,detail.fogLimit)
                e.lpLastSmoke=now
                smokeCredit=smokeCredit-1
                fogCursor=index
                if smokeCredit<1 then break end
            end
        end
    end
    if emitter then emitter:Finish() end
end)

local fogTint=Color(215,215,215)
local function fogPosition(lane,distance)
    local first=lane[1]
    local at=0
    for i=2,#lane do
        local nextAt=(lane[i]-first):Dot(lane.dir)
        if distance<=nextAt and nextAt>at then
            return LerpVector((distance-at)/(nextAt-at),lane[i-1],lane[i])
        end
        at=nextAt
    end
    return lane[#lane]
end
hook.Add("PostDrawTranslucentRenderables","LP_SonoGroundFog",function(depth,sky)
    if depth or sky or #groundClouds==0 or not S.EffectsEnabled() then return end
    local now,eye=CurTime(),EyePos()
    local layered=quality:GetInt()>1
    render.SetMaterial(groundSmoke)
    for _,cloud in ipairs(groundClouds) do
        local age=(now-cloud.born)/cloud.life
        if age>0 and age<1 then
            local drift=1-(1-age)^2.1
            local lane=cloud.lane
            local distance=lane.distance*drift*cloud.travel
            local pos=fogPosition(lane,distance)
            local height=cloud.height*(.56+.64*age)
            local width=cloud.width*(.38+.90*age)
            if lane.blocked then width=math.min(width,math.max(9,(lane.distance-distance+5)*2)) end
            local margin=math.Clamp(eye:DistToSqr(pos)/2000,.25,1)
            local fade=math.min(1,age*6,(1-age)*3.2)
            fogTint.r,fogTint.g,fogTint.b=cloud.white,cloud.white,cloud.white
            local opacity=cloud.opacity*fade*margin
            fogTint.a=math.floor(opacity*.76)
            render.DrawSprite(pos+up*(height*.44+1),width,height,fogTint)
            if layered then
                fogTint.a=math.floor(opacity*.51)
                render.DrawQuadEasy(pos+up*(height*.22+1),up,width*.94,width*.68,fogTint,cloud.rotation)
            end
        end
    end
end)

local fireSprite="sprites/light_glow02_add"
local confettiMaterial="lp_sonorisation/confetti"
local confettiColors={12,49,135,190,258,315}
local confettiGravity=Vector(0,0,-235)
local sparkGravity=Vector(0,0,-580)
-- Sorties du modèle : points « emit1 » et « emit2 », dont l'axe X donne le sens du départ.
local plainJet={speed=1,size=1,amount=1}
local function outlet(e,kind,turn)
    if e.lpOutletModel~=e:GetModel() then
        e.lpOutletModel,e.lpOutlets=e:GetModel(),{}
        for i=1,2 do
            local id=e:LookupAttachment("emit"..i) or 0
            if id>0 then e.lpOutlets[#e.lpOutlets+1]=id end
        end
    end
    local ids=e.lpOutlets
    local a=#ids>0 and e:GetAttachment(ids[turn%#ids+1])
    if a then return a.Pos,a.Ang:Forward() end
    -- Modèle de remplacement : départ au-dessus du boîtier.
    local dir=e:GetUp()
    if kind=="confetti" then dir=(dir*2+e:GetForward()):GetNormalized() end
    return e:LocalToWorld(Vector(0,0,e:OBBMaxs().z+2)),dir
end

local function confetti(emitter,pos,dir,jet,rate,tint)
    local p=emitter:Add(confettiMaterial,pos)
    if not p then return end
    local hue=tint<360 and (tint+math.Rand(-15,15))%360 or confettiColors[math.random(#confettiColors)]
    local c=HSVToColor(hue,.78,1)
    p:SetVelocity(dir*math.Rand(245,425)*jet.speed*(.5+.5*rate)+VectorRand()*95*jet.speed)
    p:SetGravity(confettiGravity)
    p:SetAirResistance(72)
    p:SetCollide(true)
    p:SetBounce(.12)
    p:SetDieTime(math.Rand(2.5,4.8))
    p:SetStartSize(math.Rand(1.8,3.4)*jet.size)
    p:SetEndSize(1.6*jet.size)
    p:SetStartLength(5.2*jet.size)
    p:SetEndLength(3.2*jet.size)
    p:SetStartAlpha(255)
    p:SetEndAlpha(0)
    p:SetRoll(math.Rand(0,6.28))
    p:SetRollDelta(math.Rand(-7,7))
    p:SetColor(c.r,c.g,c.b)
end

local function flame(emitter,pos,dir,jet,rate)
    local p=emitter:Add(fireSprite,pos+dir*math.Rand(0,5))
    if not p then return end
    local core=math.random(3)==1
    p:SetVelocity(dir*math.Rand(265,450)*jet.speed*(.55+.45*rate)+VectorRand()*39*jet.size)
    p:SetDieTime(math.Rand(.23,.48))
    p:SetStartSize((core and 12 or math.Rand(15,24))*jet.size)
    p:SetEndSize((core and 4 or 8)*jet.size)
    p:SetStartLength((core and 30 or 20)*jet.size)
    p:SetEndLength(5*jet.size)
    p:SetStartAlpha(math.floor(155+100*rate))
    p:SetEndAlpha(0)
    p:SetColor(255,core and 233 or math.random(74,153),core and 155 or 22)
end

local function sparks(emitter,pos,dir,jet,rate)
    local p=emitter:Add("effects/spark",pos)
    if not p then return end
    p:SetVelocity(dir*math.Rand(255,480)*jet.speed*(.58+.42*rate)+VectorRand()*106*jet.size)
    p:SetGravity(sparkGravity)
    p:SetDieTime(math.Rand(.52,1.22))
    p:SetStartSize(math.Rand(1.6,3.1)*jet.size)
    p:SetEndSize(.65*jet.size)
    p:SetStartLength(math.Rand(8,17)*jet.size)
    p:SetEndLength(2*jet.size)
    p:SetStartAlpha(255)
    p:SetEndAlpha(0)
    p:SetCollide(true)
    p:SetBounce(.15)
    p:SetColor(255,math.random(178,231),math.random(91,160))
end

local stageEmit={confetti={emit=confetti,amount=15},flame={emit=flame,amount=14},sparks={emit=sparks,amount=15}}
local stageCursor,stageCredit,lastStageTick=0,0,0
hook.Add("Think","LP_SonoStageFX",function()
    local now=CurTime()
    local elapsed=math.max(0,now-lastStageTick)
    lastStageTick=now
    local machines=S.StageFXMachines
    if not S.EffectsEnabled() or not machines or #machines==0 then return end
    local detail=presets[quality:GetInt()] or presets[2]
    stageCredit=math.min(24,stageCredit+elapsed*detail.stageParticles)
    if stageCredit<1 then return end
    local eye=EyePos()
    local emitter
    local first=stageCursor%#machines
    for offset=1,#machines do
        local index=(first+offset-1)%#machines+1
        local e=machines[index]
        if IsValid(e) and eye:DistToSqr(e:GetPos())<=detail.range^2 then
            local kind=e.LPKind
            local rate,tint=S.StageFXOutput(e,e:GetDesk(),now)
            local previous=e.lpLastStageFX or -math.huge
            if rate>0 and (now<previous or now-previous>=S.StageFX[kind].interval) then
                if not emitter then emitter=ParticleEmitter(eye) end
                if not emitter then return end
                local jet=S.Product(e).jet or plainJet
                local effect=stageEmit[kind]
                local count=math.min(math.max(1,math.floor(rate*effect.amount*jet.amount)),math.floor(stageCredit))
                for i=1,count do
                    -- Deux sorties : une particule sur deux à chacune, même quand le budget est faible.
                    e.lpOutletTurn=(e.lpOutletTurn or 0)+1
                    local pos,dir=outlet(e,kind,e.lpOutletTurn)
                    effect.emit(emitter,pos,dir,jet,rate,tint)
                end
                stageCredit=stageCredit-count
                e.lpLastStageFX=now
                stageCursor=index
                if stageCredit<1 then break end
            end
        end
    end
    if emitter then emitter:Finish() end
end)

local function visibleState(e,d,beat,power,animate,now,master)
    local cue,controlled,position=S.LightCue(d,e.LPKind,now)
    if controlled and (not cue or cue.level==0) then return end
    local m=e.lpShow
    if not m then
        m={model=S.Product(e),hits={},nextPose=0,nextRay=0}
        e.lpShow=m
    end
    if now>=m.nextPose or e.LPKind=="strobe" or m.desk~=d or m.animate~=animate or m.cue~=cue then
        local c,p,scene,t,phase,pitch,yaw=state(e,d,beat,cue and master or power,cue,position)
        if not c then m.nextPose=0 return end
        if m.animate and not animate then rest(e) end
        m.desk,m.animate,m.c,m.p,m.scene,m.t,m.phase,m.pitch,m.yaw=d,animate,c,p,scene,t,phase,pitch,yaw
        m.cue=cue
        if e.LPKind=="head" then m.nextRay=0 end
        m.nextPose=now+(e.lpDistance>profile.near and 2.5 or 1)/profile.rate
        if animate then
            cache(e)
            if e.LPKind=="head" then pose(e,yaw,-pitch) end
            if e.lpSlot then
                local level=math.min(1,p)/255
                optic(e,Vector(c.r*level,c.g*level,c.b*level))
            end
        end
    end
    return m
end

local function rayStep(spread,limit)
    if spread==0 or spread*2+1<=limit then return 1 end
    return math.ceil(spread/math.max(1,math.floor((limit-1)/2)))
end

-- Le curseur reprend au premier appareil différé pour éviter de le priver de faisceaux.
local cursor=1
local function updateRays(list,count,now)
    if count==0 then return end
    local budget=profile.traces
    local start=(cursor-1)%count+1
    for offset=0,count-1 do
        local index=(start-1+offset)%count+1
        local e=list[index]
        local m=e.lpShow
        if now>=m.nextRay then
            local far=e.lpDistance>profile.near
            local spread=((m.model.rays or 1)-1)/2
            local maxRays=far and 3 or count>20 and profile.rays or 11
            local step=rayStep(spread,maxRays)
            local n=math.floor(spread/step)*2+1
            if n>budget then cursor=index return end
            budget=budget-n
            local p=origin(e)
            m.origin=p
            m.count=n
            m.nextRay=now+(far and 0.1 or spread>0 and 0.04 or 1/profile.rate)
            for j=1,n do
                local i=n==1 and 0 or ((j-1)/(n-1)*2-1)*spread
                local dir=e:LocalToWorldAngles(Angle(m.pitch,m.yaw+i*8,0)):Forward()
                local hit=util.TraceLine({start=p,endpos=p+dir*m.model.reach,filter=e,mask=MASK_SOLID_BRUSHONLY})
                m.hits[j]=hit
            end
        end
    end
    cursor=start%count+1
end

local function fixture(e,m,barPixels)
    local k,model,c,power=e.LPKind,m.model,m.c,m.p
    local p=m.origin or origin(e)
    c.a=math.min(255,220*power)
    render.SetMaterial(glow)
    if k=="bar" then
        local pixels=math.min(model.pixels,barPixels)
        if e.lpDistance>profile.near then pixels=math.min(pixels,6)
        elseif m.dense then pixels=math.min(pixels,profile.cells) end
        local spacing=model.length/pixels
        local axis=e:GetRight()
        local start=p-axis*((model.length-spacing)*0.5)
        local delta=axis*spacing
        for i=1,pixels do
            local x=(i-0.5)/pixels
            local intensity=1
            if m.spectrum then intensity=.12+.88*m.spectrum[math.floor(x*24)+1]
            elseif m.scene=="Festival" then intensity=(x*2-m.t+m.phase)%1<0.44 and 1 or 0.13
            elseif m.scene~="Fixe" then intensity=0.6+0.4*sin(x*6.28-m.t*3+m.phase) end
            c.a=math.min(255,235*power*intensity)
            render.DrawSprite(start,spacing*2,10,c)
            start=start+delta
        end
        if lightsLeft>0 then illuminate(e,p+e:GetUp()*12,c,power*0.65,model.reach) end
        return
    end
    render.DrawSprite(p,42,42,c)
    if k=="wash" or k=="strobe" then
        if lightsLeft>0 then illuminate(e,p+e:GetForward()*38,c,power,model.reach) end
        return
    end
    render.SetMaterial(beam)
    for i=1,m.count or 0 do
        local hit=m.hits[i]
        if k=="laser" then
            render.DrawBeam(p,hit.HitPos,1.3,0,1,c)
        else
            if e.lpDistance<=profile.near then
                c.a=75*power
                render.DrawBeam(p,hit.HitPos,model.width,0,1,c)
            end
            c.a=155*power
            render.DrawBeam(p,hit.HitPos,model.width*0.24,0,1,c)
            if lightsLeft>0 and hit.Hit then illuminate(e,hit.HitPos+hit.HitNormal*8,c,power,185) end
        end
    end
end

local drawList,rays,previous={}, {}, {}
local drawn,rayCount,previousCount,stamp=0,0,0,0
local bars=0
local function nearer(a,b)
    if not IsValid(a) then return false end
    if not IsValid(b) then return true end
    return a.lpDistance<b.lpDistance
end
local nextOrder=0
local function clearTail(list,first,last)
    for i=first,last do list[i]=nil end
end
hook.Add("Think","LP_SonoAnim",function()
    local now=CurTime()
    if now<lastTime then
        nextOrder=0
        for i=1,previousCount do
            local e=previous[i]
            if IsValid(e) then e.lpShow=nil end
        end
    end
    if previousCount==0 and (not S.EffectsEnabled() or not next(S.LightGroups or S.Devices)) then return end
    local oldDraw,oldRays=drawn,rayCount
    drawn,rayCount,stamp=0,0,stamp+1
    bars=0
    if S.EffectsEnabled() and next(S.LightGroups or S.Devices) then
        profile=presets[quality:GetInt()] or presets[2]
        local eye,animate=EyePos(),enabled:GetBool()
        local forward=EyeAngles():Forward()
        local range=profile.range^2
        for d,list in pairs(S.LightGroups or S.Devices) do
            if IsValid(d) and (not S.On or S.On(d)) and not d:GetBlackout() and d:GetPower()>0 then
                local clock=S.Clock and S.Clock(d) or d
                local beat,_,key=S.ShowBeat(d,now)
                local master=d:GetPower()/100
                local power=master
                local audio
                if d:GetReactive() and d:GetScene()~="Fixe" then
                    audio=S.Audio[clock]
                    local pulse=audio and audio.signal and audio.pulse or 0
                    power=power*(.18+.82*pulse)
                    d.lpMusicFlash=audio and audio.signal and
                        ((key and beat%2<.14) or (not key and now<(audio.hitUntil or 0)))
                end
                for _,e in ipairs(list) do
                    if IsValid(e) and e.LPKind~="fog" and not S.StageFX[e.LPKind] and (not e.lpFar or now>=e.lpFar or now<lastTime) and e:GetDesk()==d and (not S.On or S.On(e)) and not e:GetMuted() and e:GetTrim()>0 and not S.IsAudio(e) then
                        local pos=e:GetPos()
                        local dist=eye:DistToSqr(pos)
                        if dist>range*1.25 then e.lpFar=now+0.12 else e.lpFar=nil end
                        -- Conserver un projecteur dans le dos si sa lumière peut entrer dans le champ.
                        if dist<range and (dist<350^2 or forward:Dot(pos-eye)>-S.Product(e).reach-180) then
                            e.lpDistance=math.sqrt(dist)
                            local trim=e:GetTrim()/100
                            local m=visibleState(e,d,beat,power*trim,animate,now,master*trim)
                            if m then
                                m.spectrum=not m.cue and audio and audio.signal and audio.bars or nil
                                e.lpStamp=stamp
                                drawn=drawn+1
                                drawList[drawn]=e
                                if e.LPKind=="laser" or e.LPKind=="head" then
                                    rayCount=rayCount+1
                                    rays[rayCount]=e
                                end
                                if e.LPKind=="bar" then bars=bars+1 end
                            end
                        end
                    end
                end
            end
        end
    end
    for i=1,previousCount do
        local e=previous[i]
        if IsValid(e) and e.lpStamp~=stamp then
            if e.lpLit or e.lpPose then rest(e) end
            e.lpShow=nil
        end
    end
    clearTail(previous,drawn+1,previousCount)
    clearTail(drawList,drawn+1,oldDraw)
    clearTail(rays,rayCount+1,oldRays)
    for i=1,drawn do
        if previous[i]~=drawList[i] then nextOrder=0 end
        previous[i]=drawList[i]
    end
    previousCount=drawn
    lastTime=now
    updateRays(rays,rayCount,now)
end)

local renderStamp=-1
local ordered={}
hook.Add("PostDrawTranslucentRenderables","LP_SonoShow",function(depth,sky)
    if depth or sky or drawn==0 or not S.EffectsEnabled() then return end
    local now=CurTime()
    if renderStamp~=stamp then
        renderStamp=stamp
        lightsLeft=profile.lights
        local dirty=#ordered~=drawn or now>=nextOrder
        if dirty then
            for i=1,drawn do ordered[i]=drawList[i] end
            clearTail(ordered,drawn+1,#ordered)
            table.sort(ordered,nearer)
            nextOrder=now+0.25
        end
    else
        lightsLeft=0
    end
    local barPixels=math.max(1,math.floor(profile.cells*16/math.max(1,bars)))
    for i=1,drawn do
        local e=ordered[i]
        if IsValid(e) then
            local m=e.lpShow
            if m and IsValid(m.desk) and e:GetDesk()==m.desk then
                m.dense=drawn>24
                fixture(e,m,barPixels)
            end
        end
    end
end)

