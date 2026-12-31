-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/stage.lua
local S=LP_Sono
S.Stage={capacity=8000,cable=1600,job=true,category="Civils",salary=120,limit=24,requirePower=false,buyFactor=12}
S.Stage.playerScenePlans={xs=true,s=true,m=true} -- Terrasse, Cocktail et Club pour les techniciens non admins
S.Stage.playerRigExtras={podium=true,steps=true,truss=true,tower=true,case=true,deck_160=true,rampe_20=true,
    pont_80=true,pont_160=true,pont_angle=true,pont_te=true,embase=true,garde_corps=true,passage_cable=true}
S.Stage.hfRange=1800 -- portée du micro à main en unités Source
S.Stage.fuelMinutes=0 -- 0 = autonomie illimitée
S.Stage.fluidMinutes=8 -- durée à débit maximal (0 = illimité)
S.Stage.branchWatts=0 -- 0 = protection générale uniquement
S.Stage.allowVoiceHookFallback=false -- Activer uniquement après validation de la modération du gamemode.
S.Rent={ledwall=65,rig=25,desk=120,dmx=90,mic=20,supply=70,speaker=45,sub=55,head=35,wash=20,laser=45,bar=25,strobe=25,fog=35}
S.Rent.confetti,S.Rent.flame,S.Rent.sparks=32,45,38
local watts={projector=380,voxhf=8,ledwall=350,rig=0,desk=85,dmx=70,speaker=500,sub=800,laser=140,head=220,wash=160,bar=130,strobe=320,mic=0,supply=0}
for id,info in pairs({
    tower={"rig","Noxelle Tower 80","Tour de structure","80 u","c17/FurnitureShelf001a"},
    steps={"rig","Noxelle Step 15","Escalier de scène","3 marches","c17/FurnitureTable001a"},
    ledwall={"ledwall","Noxelle Pixel 40","Dalle LED","40 × 40 u","c17/tv_monitor01"},
    truss={"rig","Noxelle Bridge 80","Poutre carrée","80 u","c17/FurnitureShelf001a"},
    podium={"rig","Noxelle Deck 80","Podium modulaire","80 × 40 u","c17/FurnitureTable001a"},
    case={"rig","Noxelle Tour 32","Flight case","32 u","junk/wood_crate001a"},
    dmx={"desk","Noxelle Cue 8","Console DMX","512 canaux","lab/reciever01a"},
    voxhf={"mic","Noxelle Vox HF","Micro à main sans fil","Récepteur HF","lab/reciever01a"},
    mic={"mic","Noxelle Vox 1","Micro sur pied","Dynamique","lab/microphone"},
    supply={"supply","Noxelle Grid 8","Groupe électrogène","8 kW","c17/TrapPropeller_Engine"}
}) do
    S.Products[id]={id=id,kind=info[1],ref=info[2],style=info[3],rating=info[4],line="club",
        reach=2400,gain=1,radius=1500,scene="Fixe",model="models/lp_sonorisation/club/"..id..".mdl"}
    if info[1]=="rig" then
        S.Gear.rig={name="Structure",fallback="models/props_junk/wood_crate001a.mdl",model=S.Products[id].model}
        S.GroupDefaults.rig=1
    elseif id~="dmx" then
        S.Gear[id]={name=info[3],fallback="models/props_"..info[5]..".mdl",model=S.Products[id].model}
        S.GroupDefaults[id]=1
    end
end
S.Products.projector={id="projector",kind="ledwall",ref="Noxelle Vision 16",style="Vidéoprojecteur",rating="16:9 • face au mur",line="club",
    reach=2400,gain=1,radius=1500,scene="Fixe",model=S.Products.laser.model}
function S.Watts(e)
    local p=S.Product(e)
    return p.watts or math.ceil(watts[p.id] or watts[p.kind]*({compact=.45,club=1,festival=2.4})[p.line])
end
function S.IsLight(e) return e.LPKind~="rig" and not S.IsAudio(e) and e.LPKind~="mic" and e.LPKind~="supply" and e.LPKind~="desk" end
function S.On(e) return not e.GetUnpowered or not e:GetUnpowered() end
S.Ranges.VideoGain={0,100,75,"Son vidéo (%)"}

function S.VisualState(e)
    local state=e:GetVisualProgram()
    if state~=e.lpReadVisual then
        local m,t,v=state:match("^([a-z]+)|([%d%.]+)|(.*)$")
        e.lpReadVisual=state
        e.lpVisualMode,e.lpVisualTime,e.lpVisualData=m or "auto",tonumber(t) or 0,v or ""
    end
    return e.lpVisualMode,e.lpVisualData,e.lpVisualTime
end

function S.VideoDesk(d)
    if d.LPProduct=="dmx" then return d:GetClockDesk() end
    return d
end

function S.VideoSoundSource(d)
    if not d.GetVideoScreen or d.LPProduct=="dmx" then return end
    local screen=d:GetVideoScreen()
    if not IsValid(screen) or screen.LPKind~="ledwall" then return end
    local owner=screen:GetDesk()
    if not IsValid(owner) or S.VideoDesk(owner)~=d then return end
    local mode,url,start=S.VisualState(screen)
    if mode=="video" and S.VideoAudioAllowed(url) then return screen,url,start,owner end
end

function S.VideoPosition(d,now)
    local hold=d:GetVideoHold()
    return math.max(0,(hold>0 and hold or now)-d:GetVideoStart()),hold>0
end
function S.FogBlock(e,d)
    if not S.On(e) then return "Machine hors tension" end
    if e:GetReserve()<=0 then return "Réservoir vide" end
    if e:GetMuted() or e:GetTrim()<=0 then return "Sortie coupée" end
    if not IsValid(d) then return end
    if not S.On(d) then return "Régie hors tension" end
    if d:GetBlackout() then return "Noir total" end
    if d:GetPower()<=0 then return "Puissance régie à zéro" end
end

S.FogTimerLimit=60
S.FXTimerLimit=30
S.RefillRange=180
function S.FogTimed(d)
    return d:GetNW2Bool("lp_sono_fog_timed",false)
end

function S.EffectTimeLeft(e,d,now)
    local remaining,limit
    if e.LPKind=="fog" then
        if e:GetFogPulseDesk()~=d then return 0 end
        remaining,limit=e:GetFogPulseUntil()-now,S.FogTimerLimit
    elseif S.StageFX[e.LPKind] then
        if e:GetStageFXDesk()~=d then return 0 end
        remaining,limit=e:GetStageFXUntil()-now,S.FXTimerLimit
    else return 0 end
    return remaining>0 and remaining<=limit+.03 and remaining or 0
end

function S.FogOutput(e,now)
    local d=e:GetDesk()
    if S.FogBlock(e,d) then return 0 end
    local linked=IsValid(d)
    local testLeft=not linked and e:GetFogTestUntil()-now or 0
    local burst=linked and S.EffectTimeLeft(e,d,now)>0 or testLeft>0 and testLeft<=2
    local demand=burst and 100 or linked and not S.FogTimed(d) and d:GetFog() or 0
    if linked and not burst then
        local cue,controlled,position=S.LightCue(d,"fog",now)
        if controlled then demand=cue and S.LightCueLevel(cue,position) or 0 end
    end
    local master=linked and d:GetPower() or 100
    return demand*master*e:GetTrim()/1000000,burst
end

function S.FogStatus(e,now)
    local d=e:GetDesk()
    local blocked=S.FogBlock(e,d)
    if blocked then return blocked,true end
    local rate,burst=S.FogOutput(e,now)
    if rate>0 then return (burst and "Bouffée" or "Émission").." "..math.ceil(rate*100).." %" end
    return IsValid(d) and "En attente" or "Autonome • essai via le porte-bloc"
end
S.ToolClass="weapon_lpsono_guide"
function S.ToolEquipped(p)
    if not IsValid(p) or not p:Alive() or (p.InVehicle and p:InVehicle()) then return false end
    local w=p:GetActiveWeapon()
    return IsValid(w) and w:GetClass()==S.ToolClass
end
function S.Tech(p) return TEAM_LP_SONO~=nil and p:Team()==TEAM_LP_SONO end
function S.CharacterReady(p)
    return IsValid(p) and not p.LPPersoTransition and not p.LPPersoOccupe and not (SERVER and LPPerso and not p.LPPerso)
end
local function blockTool(p,e)
    if IsValid(e) and e.LPDevice and not S.Staff(p,"tools") then return false end
end
hook.Add("PhysgunPickup","LPSono.Tools",blockTool)
hook.Add("CanTool","LPSono.Tools",function(p,tr) return blockTool(p,tr and tr.Entity) end)
hook.Add("CanProperty","LPSono.Tools",function(p,_,e) return blockTool(p,e) end)
hook.Add("GravGunPickupAllowed","LPSono.Tools",blockTool)
hook.Add("GravGunPunt","LPSono.Tools",blockTool)
function S.Access(p,e)
    if not S.CharacterReady(p) then return false end
    if e.lpFirm then return p:IsAdmin() or S.FirmAccess(p,e) end
    return p:IsAdmin() or (S.Tech(p) and (e.lpRenter==p or (IsValid(e.lpRenter) and e.lpRenter.lpSonoCrew and e.lpRenter.lpSonoCrew[p]==true)))
end
if S.Stage.job and not S.ToolJob then
    hook.Add("loadCustomDarkRPItems","LPSono.Job",function()
        if TEAM_LP_SONO or not DarkRP or not DarkRP.createJob then return end
        TEAM_LP_SONO=DarkRP.createJob("Technicien événementiel",{
            color=Color(66,195,181),model={"models/player/group01/male_07.mdl","models/player/group01/female_02.mdl"},
            description="Installe les régies, assure le mix et programme les lumières. Équipez le porte-bloc et faites un clic droit pour le montage.",
            weapons={},command="lpsono",max=4,salary=S.Stage.salary,admin=0,vote=false,
            hasLicense=false,candemote=false,category=S.Stage.category
        })
    end)
end
if S.ToolJob or S.ToolPrice then
    hook.Add("postLoadCustomDarkRPItems","LPSono.ToolShop",function()
        if S.ToolJob then
            local job=_G[S.ToolJob]
            if type(job)~="number" or job<=0 then
                TEAM_LP_SONO=nil
                ErrorNoHalt("[LP Sono] Métier introuvable : "..tostring(S.ToolJob).."\n")
                return
            end
            TEAM_LP_SONO=job
        end
        if type(S.ToolPrice)~="number" or S.ToolPrice<=0 then return end
        if not TEAM_LP_SONO or not DarkRP or not DarkRP.createShipment then return end
        DarkRP.createShipment("Porte-bloc de sonorisation",{
            model="models/props_lab/clipboard.mdl",entity=S.ToolClass,
            price=S.ToolPrice,amount=1,separate=true,pricesep=S.ToolPrice,
            noship=true,allowed={TEAM_LP_SONO}
        })
    end)
end
S.Stems={}
function S.AddSong(name,path,bpm,offset)
    local url="sound/lp_sonorisation/"..path.."_low.ogg"
    S.Tracks[#S.Tracks+1]={name,url,false}
    S.Stems[url]={bpm=bpm,offset=offset or 0,url,url:gsub("_low.ogg$","_mid.ogg"),(url:gsub("_low.ogg$","_high.ogg"))}
end
include("lp_sonorisation/songs.lua")
if S.FunRadioFR then table.insert(S.Tracks,{"Fun Radio France • Direct",S.FunRadioFR,true}) end
if S.FunRadioBE then table.insert(S.Tracks,{"Fun Radio Belgique • Direct",S.FunRadioBE,true}) end
for i,k in ipairs({"Low","Mid","High"}) do
    S.MixKeys[#S.MixKeys+1]="EQ"..k
    S.Ranges["EQ"..k]={0,18,12,({"Graves","Médiums","Aigus"})[i].."  (12 = neutre)"}
end
-- Les entrées voix sont distinctes de la portée de l'installation.
for _,key in ipairs({"MicMaster","MicDuck"}) do S.MixKeys[#S.MixKeys+1]=key end
S.Ranges.MicMaster={0,100,100,"Volume général des micros (%)"}
S.Ranges.MicDuck={0,100,35,"Baisse de la musique pendant la voix (%)"}
-- Gain de réception et priorités. Le seuil 101 hérite de la réduction globale.
S.Stage.hfMinutes=120
S.VoiceControls={
    VoiceDB={-12,9,0,"Gain de réception (dB)"},
    VoiceCut={0,101,101,"Baisse musicale (%)"},
    VoicePriority={0,1,0},VoiceSafe={0,1,1}
}
S.FoldControls={
    FoldMusic={0,100,65,"Musique (%)"},
    FoldVoice={0,100,100,"Micro choisi (%)"},
    FoldOther={0,100,70,"Autres micros (%)"}
}
-- Nom, volume, gain, baisse musicale, priorité
S.VoicePresets={
    {"Discours",90,1,60,1},{"Animation DJ",85,2,40,1},{"Mariage",90,0,45,0},
    {"Concert",90,-2,10,0},{"Conférence",95,0,70,1},{"Karaoké",85,1,15,0},{"Annonce générale",100,0,80,1}
}
function S.InputGain(m)
    return 10^((m.GetVoiceDB and m:GetVoiceDB() or 0)/20)
end
function S.MicGain(d,m)
    return d:GetMicMaster()*m:GetMicLevel()/10000*S.InputGain(m)
end
function S.HFSignal(m,p)
    if m.LPProduct~="voxhf" then return 1 end
    if not IsValid(p) or m:GetReserve()<=0 then return 0 end
    local range=p:EyePos():Distance(m:WorldSpaceCenter())/S.Stage.hfRange
    return math.Clamp((1-range)/.42,0,1)
end
function S.RadioPass(m,p,now)
    if m.LPProduct~="voxhf" then return true end
    local strength=S.HFSignal(m,p)
    local penalty=math.max(0,1-strength*2)*.75+math.max(0,1-m:GetReserve()/10)*.35
    return strength>0 and (penalty<=0 or ((math.floor(now*4)*37+m:EntIndex()*13)%100)>=penalty*100)
end
function S.FoldGain(e,m)
    if e.LPProduct~="retour" then return 1 end
    local source=e:GetFoldSource()
    if not IsValid(source) or source:GetDesk()~=e:GetDesk() then return e:GetFoldOther()/100 end
    return (source==m and e:GetFoldVoice() or e:GetFoldOther())/100
end
function S.MicCovered(d,m,ear,outputs,mix)
    local best=0
    for _,e in ipairs(outputs or {}) do
        if IsValid(e) and e.LPKind=="speaker" and e:GetDesk()==d and S.On(e) and not e:GetMuted() and e:GetTrim()>0 then
            local i=e:GetSoundZone()
            -- La portée est un réglage distinct des volumes de façade et de zone.
            local radius=math.min(d:GetRadius(),S.Product(e).reach)*m:GetTrim()/100
            local gain=S.FoldGain(e,m)*e:GetTrim()/100*d["GetZoneLevel"..i](d)/100
            if d:GetMaster()<=0 or (S.DiffProducts[e.LPProduct or ""] and e:GetNWInt("lp_diff_s",1)==0) then gain=0 end
            if gain>0 and radius>0 and d["GetZoneMute"..i](d)==0 then
                local dist2=ear:DistToSqr(S.DiffInfo(e) and S.SoundOrigin(e) or e:GetPos())
                if dist2<radius^2 then
                    if not mix then return true end
                    local fade=math.min(1,(1-dist2/radius^2)*1.45)
                    if S.QueueAudioTrace then S.QueueAudioTrace(e) end
                    local obstruction=e.lpTarget or e.lpTransmission or 1
                    local aim=1
                    if e.LPProduct=="retour" and dist2>1 then
                        local delta=ear-S.SoundOrigin(e)
                        aim=.35+.65*math.Clamp(S.SoundDot(e,delta,math.max(1,delta:Length())),0,1)
                    end
                    best=math.max(best,gain*aim*fade*obstruction)
                end
            end
        end
    end
    return best>0,best
end
function S.Rate(d,key)
    local r=d["GetRate"..key](d)
    return r>0 and r or 1
end
function S.Grid(url)
    local t=S.Stems[url]
    if t then return t.bpm,t.offset end
end
S.PatchRanges.Address={1,505,1,"Adresse DMX (8 canaux)"}
S.DMXOps={visual=true,visualSound=true,dmx=true,patch=true,store=true,recall=true,black=true,beat=true,react=true,scene=true,burst=true,panic=true,show=true,endshow=true,fader=true}
S.DMXOps.fogDevice=true
S.DMXOps.effectTimer=true
S.DMXOps.fogMode=true
S.DMXOps.fogRefill=true
S.LightFader={BPM=true,Hue=true,Power=true,Speed=true,Fog=true}
function S.Price(item)
    return math.ceil(S.Rent[item.id=="dmx" and "dmx" or item.kind]*({compact=.6,club=1,festival=1.8})[item.line])
end
-- Le rendu et le serveur utilisent le même plan pour le curseur de façade.
function S.Display(e)
    if e.LPProduct=="dmx" then return Vector(5,4,3.54),.063,0 end
    if e.LPKind=="supply" then return Vector(4,0,19.65),.038,0 end
    local stand=e:GetModel():find("desk_stand",1,true)
    local line=S.Product(e).line
    if line=="club" then return Vector(7.01,18.2,8.05+(stand and 35 or 0)),.031,45 end
    if line=="festival" then return Vector(8.63,0,9.39+(stand and 34 or 0)),.038,76.76 end
    return Vector(7.8,0,6.27+(stand and 36 or 0)),.036,4
end
function S.Touch(p,e)
    if not p:KeyDown(IN_SPEED) or e.LPKind~="desk" or not S.On(e) then return end
    local center,scale,tilt=S.Display(e)
    local eye=p:EyePos()
    local dir=p:GetAimVector()
    local ang=e:GetAngles()
    ang:RotateAroundAxis(ang:Up(),-90)
    ang:RotateAroundAxis(ang:Forward(),tilt)
    local up=ang:Up()
    local dot=dir:Dot(up)
    if dot>=-.12 then return end
    local t=(e:LocalToWorld(center)-eye):Dot(up)/dot
    if t<0 or t>180 then return end
    local hit=eye+dir*t-e:LocalToWorld(center)
    local x,y=hit:Dot(ang:Forward())/scale,hit:Dot(ang:Right())/scale
    if e.LPProduct=="dmx" then
        local strip=-hit.y-4
        local i=math.floor((strip+13)/2.5+.5)
        local travel=hit.x+5
        if i>=0 and i<8 and math.abs(strip+13-i*2.5)<1.07 and travel>=-6.7 and travel<=.65 then
            return "group",math.Clamp(math.floor((travel+6)*100/6+.5),0,100),i+1
        end
    end
    if x< -158 or x>158 or y< -46 or y>46 then return end
    if x<0 then return "black" end
    return "level",math.Clamp(math.floor((x-15)*100/130+.5),0,100)
end
function S.Clock(d)
    if d.LPProduct=="dmx" then
        local source=d:GetClockDesk()
        if IsValid(source) and S.On(source) then return source end
    end
    return d
end

-- Grille partagée, indépendante de la position de l'auditeur et de sa préécoute.
function S.ShowBeat(d,now)
    local c=S.Clock(d)
    if d:GetReactive() and d:GetScene()~="Fixe" and c.LPProduct~="dmx" then
        local x=c:GetCross()*math.pi/200
        local a=c:GetSource()~="" and c:GetHoldA()==0 and c:GetCross()<100 and c:GetGainA()*math.cos(x) or 0
        local b=c:GetSourceB()~="" and c:GetHoldB()==0 and c:GetGainB()*math.sin(x) or 0
        if a+b>0 then
            local key=b>a and "B" or "A"
            local suffix=key=="A" and "" or "B"
            local bpm,offset=S.Grid(c["GetSource"..suffix](c))
            if bpm then
                local rate=S.Rate(c,key)
                return ((now-c["GetStarted"..suffix](c))*rate-(offset or 0))*bpm/60,bpm*rate,key
            end
        end
    end
    return (now-c:GetBeatStart())*c:GetBPM()/60,c:GetBPM()
end

S.StructureSizes={tower={24,24,80},steps={36,40,15},ledwall={6,40,40},podium={40,80,20},truss={12,80,12},case={20,36,22}}
function S.Placement(p,id,tr)
    local yaw=tr.lpTurn or p:EyeAngles().y+((S.Products[id].kind=="desk" or id=="projector") and 0 or 180)
    local size=S.StructureSizes[id]
    if not size then return tr.HitPos,yaw end
    yaw=math.floor(yaw/15+.5)*15
    local target=tr.Entity
    local pos=tr.HitPos
    if IsValid(target) and target.LPDevice and (CLIENT or S.Access(p,target)) and not p:KeyDown(IN_WALK) and
        ((target.LPProduct=="tower" and id=="truss") or (target.LPProduct=="podium" and id=="steps")) then
        local hit=target:WorldToLocal(pos)
        local sign=hit.x>=0 and 1 or -1
        pos=target:LocalToWorld(id=="truss" and Vector(0,0,80) or Vector(sign*38.3,0,0))
        yaw=target:GetAngles().y+(id=="steps" and sign<0 and 180 or 0)
    elseif IsValid(target) and target.LPProduct==id and (CLIENT or S.Access(p,target)) and not p:KeyDown(IN_WALK) then
        local hit=target:WorldToLocal(pos)
        local x,y=hit.x/size[1],hit.y/size[2]
        local delta
        if id=="ledwall" then
            if math.abs(y)>.25 then delta=Vector(0,y>0 and size[2] or -size[2],0)
            else delta=Vector(0,0,size[3]) end
        elseif math.max(math.abs(x),math.abs(y))<.25 then delta=Vector(0,0,size[3])
        elseif math.abs(x)>math.abs(y) then delta=Vector(x>0 and size[1] or -size[1],0,0)
        else delta=Vector(0,y>0 and size[2] or -size[2],0) end
        pos=target:LocalToWorld(delta)
        yaw=target:GetAngles().y
    end
    if (SERVER and not util.IsInWorld(pos)) or p:EyePos():DistToSqr(pos)>260^2 then return end
    local angle=Angle(0,yaw,0)
    local axis,forward=angle:Right(),angle:Forward()
    local radius=math.min(size[1]/2,7)
    local extent=(radius-.3)/(math.abs(axis.x)+math.abs(axis.y))
    local nx,ny=math.ceil(size[1]/(2*radius)),math.ceil(size[2]/(2*radius))
    local bounds=Vector(extent,extent,.1)
    for i=1,nx do
        for j=1,ny do
            local x=(i-(nx+1)*.5)*(size[1]-2*radius)/math.max(1,nx-1)
            local y=(j-(ny+1)*.5)*(size[2]-2*radius)/math.max(1,ny-1)
            local a=pos+axis*y+forward*x+Vector(0,0,.4)
            local t=util.TraceHull({start=a,endpos=a+Vector(0,0,size[3]-.8),
                mins=-bounds,maxs=bounds,mask=MASK_SOLID})
            if t.Hit or t.StartSolid then return end
        end
    end
    return pos,yaw
end

-- Demi-largeur, demi-profondeur et hauteur pour la prévisualisation guidée.
S.GuideSizes={
    desk_compact={24,12,43},desk={27,14,45},desk_festival={33,16,51},
    speaker_compact={8,8,36},speaker={11,11,44},speaker_festival={20,11,17},
    sub_compact={10,11,24},sub={16,15,31},sub_festival={24,17,25},
    wash_compact={8,5,14},wash={11,6,17},wash_festival={15,6,18},
    head_compact={7,7,21},head={11,10,29},head_festival={13,12,36},
    projector={11,7,11},laser_compact={9,6,10},laser={11,7,11},laser_festival={12,9,14},
    strobe_compact={9,4,12},strobe={16,5,13},strobe_festival={20,5,14},
    fog_compact={8,11,13},fog={9,14,16},fog_festival={12,16,18},
    confetti_compact={7,10,19},confetti={10,13,27},confetti_festival={15,18,39},
    flame_compact={10,8,13},flame={11,10,17},flame_festival={24,10,21},
    sparks_compact={6,8,19},sparks={9,9,27},sparks_festival={13,11,36},
    bar_compact={13,3,5},bar={23,4,6},bar_festival={43,4,7},
    voxhf={8,4,9},mic={7,7,64},supply={15,10,21},dmx={18,10,5},
    tower={12,12,80},steps={20,18,16},ledwall={20,3,40},podium={40,20,20},
    truss={40,6,12},case={18,10,22}
}
-- Même point contrôlé au clic et à la réception. Ne jamais accepter le sol annoncé sans trace.
function S.GuideTrace(p,point,turn)
    if not point then
        local eye=p:GetEyeTrace()
        if turn==nil then return eye end
        return {Hit=eye.Hit,HitPos=eye.HitPos,HitNormal=eye.HitNormal,HitSky=eye.HitSky,
            Entity=eye.Entity,HitWorld=eye.HitWorld,lpTurn=turn}
    end
    local from=p:EyePos()
    if from:DistToSqr(point)>200^2 then return {Hit=false} end
    local up=Vector(0,0,1)
    local tr=util.TraceLine({start=point+up*4,endpos=point-up*8,filter=p,mask=MASK_SOLID})
    if not tr.Hit or tr.StartSolid or tr.HitSky or tr.HitNormal.z<.95 then return {Hit=false} end
    local sight=util.TraceLine({start=from,endpos=tr.HitPos+up*.5,filter=p,mask=MASK_SOLID})
    if sight.Hit or sight.StartSolid then return {Hit=false} end
    tr.lpTurn=turn
    return tr
end
function S.GuideSpot(p,tr,item)
    if not tr.Hit or tr.HitSky or tr.HitNormal.z<.95 or p:EyePos():DistToSqr(tr.HitPos)>200^2 then
        return "Visez une surface plane à moins de 200 unités."
    end
    if S.StructureSizes[item.id] and not (IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC())) then
        local pos,yaw=S.Placement(p,item.id,tr)
        if not pos or p:EyePos():DistToSqr(pos)>200^2 then return "Zone occupée ou trop éloignée." end
        return nil,pos,yaw
    end
    if IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity.LPDevice) then
        return "Choisissez une surface libre à côté du matériel."
    end
    local size=S.GuideSizes[item.id]
    local yaw=math.rad(tr.lpTurn or p:EyeAngles().y)
    local c,s=math.abs(math.cos(yaw)),math.abs(math.sin(yaw))
    local x,y=c*size[2]+s*size[1],s*size[2]+c*size[1]
    local pos=tr.HitPos+Vector(0,0,1)
    local hit=util.TraceHull({start=pos,endpos=pos+Vector(0,0,size[3]-1),
        mins=Vector(-x,-y,0),maxs=Vector(x,y,.5),mask=MASK_SOLID})
    if hit.Hit or hit.StartSolid then return "Pas assez de place. Écartez-vous des obstacles." end
    if tr.lpTurn then return nil,tr.HitPos,tr.lpTurn end
    if item.id=="projector" then return nil,tr.HitPos,p:EyeAngles().y end
end

