-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/light_program.lua
local S=LP_Sono
S.LightTracks={
    {kind="head",name="Lyres",hue=190}, {kind="wash",name="PAR",hue=235},
    {kind="bar",name="Barres LED",hue=155}, {kind="laser",name="Lasers",hue=335},
    {kind="strobe",name="Flashs",hue=48}, {kind="fog",name="Fumée",hue=26},
    {kind="ledwall",name="Écrans",hue=270}, {kind="confetti",name="Confettis",hue=315},
    {kind="flame",name="Flammes",hue=17}, {kind="sparks",name="Étincelles",hue=52}
}
S.LightTrackByKind={}
for i,track in ipairs(S.LightTracks) do S.LightTrackByKind[track.kind]=i end
S.LightMotions={"Fixe","Balayage","Au rythme"}
S.LightClipLimit=44
S.LightTimeLimit=9000 -- Dixièmes de seconde.

-- Piste, départ et durée en secondes, niveau, teinte, mouvement, fondu.
S.LightTemplates={
    {name="Discours",level="Simple",note="Lumière stable pour une prise de parole.",hue=38,clips={
        {1,0,45,65,38,1,true}, {2,0,45,80,40,1,true}, {3,0,45,45,28,1,true}
    }},
    {name="Cocktail",level="Simple",note="Deux ambiances douces pour l’accueil.",hue=42,clips={
        {1,0,15,42,42,1,true}, {1,15,15,50,24,1,true}, {2,0,30,65,40,1,true},
        {3,0,15,50,350,1,true}, {3,15,15,55,26,1,true}
    }},
    {name="Entrée sur scène",level="Intermédiaire",note="Ouverture, montée, puis plein feu.",hue=200,clips={
        {1,0,6,40,208,1,true}, {1,6,8,78,200,2,true}, {1,14,6,92,42,1,true},
        {2,0,14,50,223,1,true}, {2,14,6,90,42,1,true}, {3,4,10,62,188,2,true},
        {6,5,3,44,360,1,true}, {7,0,20,76,360,1,true}
    }},
    {name="Club",level="Intermédiaire",note="Balayages au rythme et finale confettis.",hue=265,clips={
        {1,0,8,65,265,2,true}, {1,8,8,84,310,3,false}, {1,16,8,75,195,3,true},
        {2,0,12,56,260,1,true}, {2,12,12,68,335,2,true}, {3,0,12,65,302,2,true},
        {3,12,12,80,180,3,true}, {4,8,8,58,312,2,true}, {4,16,8,65,183,3,true},
        {6,7,2,42,360,1,true}, {8,23,1,80,360,1,false}
    }},
    {name="Cinéma",level="Intermédiaire",note="La salle s’atténue au moment de la projection.",hue=220,clips={
        {1,0,10,34,214,1,true}, {2,0,10,50,231,1,true}, {3,0,10,44,220,1,true},
        {7,8,52,100,360,1,true}
    }},
    {name="Finale festival",level="Complexe",note="Trois tableaux avec rupture et final.",hue=282,clips={
        {1,0,10,55,282,2,true}, {1,10,10,85,200,3,true}, {1,23,9,100,34,3,true},
        {2,0,12,60,270,1,true}, {2,12,8,75,183,2,true}, {2,23,9,100,42,1,true},
        {3,0,10,60,324,2,true}, {3,10,10,80,167,3,false}, {3,23,9,90,337,3,true},
        {4,8,10,70,312,2,true}, {4,23,9,80,145,3,true}, {5,28,3,45,360,1,false},
        {6,6,4,48,360,1,true}, {6,22,4,68,360,1,true},
        {7,0,20,75,360,1,true}, {7,23,9,100,360,1,true},
        {8,28,1.5,85,360,1,false}, {9,23,.7,75,360,1,false}, {10,25,5,75,360,1,true}
    }}
}

function S.BuildLightTemplate(template,hue,power,lengthScale,available)
    local clips,duration={},0
    local shift=hue and hue-template.hue or 0
    for _,row in ipairs(template.clips) do
        local track,at,len,level,tint,motion,fade=unpack(row)
        if not available or available[track] then
            local start=math.Round(at*10*lengthScale)
            local stop=math.Round((at+len)*10*lengthScale)
            clips[#clips+1]={track=track,at=start,len=stop-start,level=math.Clamp(math.Round(level*power),0,100),
                hue=tint==360 and tint or (tint+shift)%360,motion=motion,fade=fade==true}
            duration=math.max(duration,stop)
        end
    end
    return clips,duration/10
end

local digits="0123456789abcdefghijklmnopqrstuvwxyz"
local function base36(value,width)
    local str=""
    for i=1,width do
        local n=value%36+1
        str=digits:sub(n,n)..str
        value=math.floor(value/36)
    end
    return str
end

function S.LightClipFits(clips,clip,except)
    if clip.at<0 or clip.len<2 or clip.at+clip.len>S.LightTimeLimit then return false end
    for _,other in ipairs(clips) do
        if other~=except and other.track==clip.track and other.at<clip.at+clip.len
            and clip.at<other.at+other.len then return false end
    end
    return true
end

function S.EncodeLightPlan(clips)
    local blocks={}
    for i,c in ipairs(clips) do
        blocks[i]=base36((c.track-1)*3+c.motion-1,1)..base36(c.at,3)..base36(c.len,3)
            ..base36(c.level+(c.fade and 101 or 0),2)..base36(c.hue,2)
    end
    return table.concat(blocks)
end

function S.ParseLightPlan(raw)
    if type(raw)~="string" or #raw>S.LightClipLimit*11 or #raw%11~=0 or raw:find("[^0-9a-z]") then return end
    local clips,last={},0
    for i=1,#raw,11 do
        local preset=tonumber(raw:sub(i,i),36)
        local level=tonumber(raw:sub(i+7,i+8),36)
        local c={track=math.floor(preset/3)+1,motion=preset%3+1,at=tonumber(raw:sub(i+1,i+3),36),
            len=tonumber(raw:sub(i+4,i+6),36),level=level%101,fade=level>=101,hue=tonumber(raw:sub(i+9,i+10),36)}
        if not S.LightTracks[c.track] or level>201 or c.hue>360 or not S.LightClipFits(clips,c) then return end
        if c.track>=5 and c.motion~=1 then return end
        clips[#clips+1]=c
        last=math.max(last,c.at+c.len)
    end
    return clips,last/10
end

function S.LightPosition(d,now)
    local mode=d:GetLightMode()
    if mode==0 then return end
    if mode==1 then return math.max(0,now-d:GetLightStart()),true end
    local clock=d:GetLightClock()
    if not IsValid(clock) or not S.On(clock) then return end
    local side=mode==2 and "A" or "B"
    local suffix=side=="A" and "" or "B"
    local hold=clock["GetHold"..side](clock)
    local rate=S.Rate(clock,side)
    local elapsed=math.max(0,((hold>0 and hold or now)-clock["GetStarted"..suffix](clock))*rate)
    return elapsed,hold==0,clock,side
end

function S.LightCue(d,kind,now)
    local track=S.LightTrackByKind[kind]
    if not track or not d.GetLightMode or d:GetLightMode()==0 then return end
    local position,moving=S.LightPosition(d,now)
    local raw=d:GetLightPlan()
    if d.lpLightParsed~=raw then
        local clips=S.ParseLightPlan(raw) or {}
        local byTrack={}
        for _,c in ipairs(clips) do
            byTrack[c.track]=byTrack[c.track] or {}
            table.insert(byTrack[c.track],c)
        end
        d.lpLightParsed,d.lpLightTracks=raw,byTrack
    end
    local clips=d.lpLightTracks[track]
    if not clips then return end
    if position and (moving or (kind~="fog" and kind~="strobe" and not S.StageFX[kind])) then
        for _,c in ipairs(clips) do
            if position*10>=c.at and position*10<c.at+c.len then return c,true,position end
        end
    end
    return nil,true
end

function S.LightCueLevel(c,position)
    if not c.fade then return c.level end
    local elapsed=position*10-c.at
    local ramp=math.min(10,c.len*.25)
    return c.level*math.Clamp(math.min(elapsed,c.len-elapsed)/ramp,0,1)
end

function S.StageFXReady(e,d)
    return IsValid(d) and e:GetDesk()==d and S.On(d) and not d:GetBlackout() and d:GetPower()>0
        and S.On(e) and not e:GetMuted() and e:GetTrim()>0
end

function S.StageFXOutput(e,d,now)
    if not S.StageFXReady(e,d) then return 0 end
    local manual=S.EffectTimeLeft(e,d,now)>0
    local cue,_,position=S.LightCue(d,e.LPKind,now)
    local level=manual and 100 or cue and S.LightCueLevel(cue,position) or 0
    local tint=cue and cue.hue or 360
    if tint==360 and e:GetTint()>=0 then tint=e:GetTint() end
    return level*e:GetTrim()*d:GetPower()/1000000,tint
end

function S.LightCueBeat(d,position)
    local clock=d:GetLightClock()
    if IsValid(clock) and d:GetLightMode()>=2 then
        local url=d:GetLightMode()==2 and clock:GetSource() or clock:GetSourceB()
        local bpm,offset=S.Grid(url)
        if bpm then return (position-(offset or 0))*bpm/60 end
    end
    return position*d:GetBPM()/60
end

function S.LightWallLevel(e,d,now)
    local cue,controlled,position=S.LightCue(d,"ledwall",now)
    local gain=e:GetTrim()*d:GetPower()/10000
    local hue=e:GetTint()<0 and d:GetHue() or e:GetTint()
    if controlled then
        gain=cue and gain*S.LightCueLevel(cue,position)/100 or 0
        if cue and cue.hue<360 then hue=cue.hue end
    end
    return gain,hue
end

S.DMXOps.lightSave=true
S.DMXOps.lightGo=true
S.DMXOps.lightStop=true
S.DMXOps.lightDirect=true
S.DMXOps.stageFX=true

