-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/client.lua
local S = LP_Sono
local volume = CreateClientConVar("lp_sono_volume","1",true,false,"Volume personnel",0,1)
local online = CreateClientConVar("lp_sono_online","1",true,false,"Flux distants",0,1)
-- 31/12 (décision de Nika) : plus de message « Diffusions Internet ». Les flux Internet sont activés d'office, une seule fois,
-- y compris chez les joueurs qui avaient l'ancienne valeur enregistrée (0). Le joueur peut toujours les couper dans le panneau
-- de sonorisation (« Autoriser les flux Internet ») : son choix est alors conservé, on ne le réactive plus.
local dOffice = CreateClientConVar("lp_sono_online_office","0",true,false,"Activation d'office des flux déjà faite",0,1)
if not dOffice:GetBool() then
    online:SetBool(true)
    dOffice:SetBool(true)
end
function S.OfferInternet() end   -- ancien message de demande, retiré : les appels existants ne font plus rien
S.Devices, S.Audio, S.LightGroups, S.FogMachines, S.StageFXMachines = {}, {}, {}, {}, {}
local speakers={}
local known,nextFull={},0
S.Known=known
hook.Add("NetworkEntityCreated","LP_SonoTrack",function(e)
    if e.LPDevice then known[e]=true end
end)
local function close(bus,key)
    local s = bus[key]
    bus[key] = nil
    S.CloseDeck(s)
end
local function release(d)
    if S.ClearVideoSound then S.ClearVideoSound(d) end
    local bus = S.Audio[d]
    if not bus then return end
    close(bus,"A")
    close(bus,"B")
    S.Audio[d] = nil
end
hook.Add("EntityRemoved","LP_SonoStop",function(e)
    known[e]=nil
    release(e)
end)
function S.StopAll()
    for d in pairs(S.Audio) do release(d) end
end
hook.Add("ShutDown","LP_SonoStop",S.StopAll)

local function open(d,bus,key,url,live,start,hold)
    local s = {url=url,start=start,live=live,hold=hold,status="Connexion…",deadline=RealTime()+25,fft={}}
    local files=S.Stems[url] or {url}
    s.parts,s.count,s.ready,s.rate,s.last={},#files,0,S.Rate(d,key),{}
    s.tempo,s.offset=S.Grid(url)
    bus[key] = s
    local function loaded(i,ch,code)
        if s.failed or bus[key] ~= s or not IsValid(d) or (key=="A" and d:GetSource() or d:GetSourceB()) ~= url
            or volume:GetFloat()<=0 or (url:sub(1,6)~="sound/" and not online:GetBool()) then
            if IsValid(ch) then ch:Stop() end
            return
        end
        if not IsValid(ch) then
            S.CloseDeck(s)
            s.status = "Erreur audio "..tostring(code)
            s.deadline = RealTime()+30
            return
        end
        ch:SetVolume(0)
        -- 31/12 : un flux continu (radio en ligne) reste lu par blocs même avec « noblock » : ni boucle ni calage possibles,
        -- et EnableLooping plante. On le lit alors tel quel, comme un direct.
        if ch:IsBlockStreamed() then s.blocs=true end
        if not live and not s.blocs then ch:EnableLooping(true) end
        s.parts[i]=ch
        s.ready=s.ready+1
        if s.ready<s.count then return end
        s.ch=s.parts[1]
        s.status=(live or s.blocs) and "En direct" or s.count==3 and "EQ 3 bandes" or "Lecture en boucle"
        if not live then s.aligned=S.Align(s) end
        if s.hold==0 then for _,part in ipairs(s.parts) do part:Play() end end
        s.deadline = RealTime()+5
    end
    local play = url:sub(1,6) == "sound/" and sound.PlayFile or sound.PlayURL
    -- Le canal natif applique la balance calculée par la couverture.
    for index,path in ipairs(files) do
        local i=index
        play(path,live and "mono noplay" or "mono noplay noblock",function(ch,code) loaded(i,ch,code) end)
    end
end

-- Réserve pour les directs faibles uniquement au-delà du repère 100 %.
-- Le signal est mesuré avant la distance, les obstacles et les réglages du DJ.
function S.RadioGain(s,peak,fader,now)
    if peak>=(s.radioPeak or 0) then
        s.radioPeak=peak
        s.radioHold=now+5
    elseif now>s.radioHold then
        s.radioPeak=math.max(peak,s.radioPeak*.995)
    end
    if peak<=.006 then return math.min(s.radioTrim or 1,1+math.max(0,fader-1)/2) end
    local target=1
    if peak>.006 and fader>1 then
        target=1+math.Clamp(.55/s.radioPeak-1,0,1)*math.min(1,(fader-1)/2)
    end
    local prev=s.radioTrim or 1
    -- Montée lente, retrait immédiat du supplément sur une crête forte.
    s.radioTrim=math.min(target,prev+.0125)
    return s.radioTrim
end

local function deck(d,bus,key,url,live,start,level,low,fader)
    if not S.ValidSource(url) or (not online:GetBool() and url:sub(1,6)~="sound/") then
        close(bus,key)
        return
    end
    local s = bus[key]
    local hold=d["GetHold"..key](d)
    if not s or s.url~=url or s.live~=live or (live and s.start~=start) or
        (RealTime()>s.deadline and (not IsValid(s.ch) or (s.hold==0 and s.ch:GetState()==GMOD_CHANNEL_STOPPED))) then
        close(bus,key)
        open(d,bus,key,url,live,start,hold)
        return
    end
    local rate=S.Rate(d,key)
    if s.ch then
        for _,part in ipairs(s.parts) do
            if not IsValid(part) or (s.hold==0 and RealTime()>s.deadline and part:GetState()==GMOD_CHANNEL_STOPPED) then
                close(bus,key) return
            end
        end
    end
    if not live and (s.start~=start or s.hold~=hold or s.rate~=rate) then
        s.rate=rate
        local wasPaused=s.hold>0
        s.start,s.hold=start,hold
        if IsValid(s.ch) then
            if hold>0 and not wasPaused then for _,part in ipairs(s.parts) do part:Pause() end end
            s.aligned=S.Align(s)
            if wasPaused and hold==0 then
                for _,part in ipairs(s.parts) do part:Play() end
                s.deadline=RealTime()+5
            end
        end
    end
    if not IsValid(s.ch) then return end
    if not live and not s.aligned then s.aligned=S.Align(s) end
    if hold>0 then s.peak=0 return end
    if not live and s.aligned and RealTime()>=(s.driftAt or 0) then
        s.driftAt=RealTime()+3
        local length=s.ch:GetLength()
        if length>0 then
            local delta=S.LoopDistance(math.max(0,(CurTime()-s.start)*rate),s.ch:GetTime(),length)
            if delta>.14 then s.aligned=S.Align(s) end
        end
    end
    if s.count>1 and RealTime()>=(s.checkAt or 0) then
        s.checkAt=RealTime()+2
        local pos,length=s.ch:GetTime(),s.ch:GetLength()
        for i=2,s.count do
            local part=s.parts[i]
            if length>0 and S.LoopDistance(part:GetTime(),pos,length)>.025 then part:SetTime(pos) end
        end
    end
    -- Le renfort des caissons et les membranes suivent les graves après EQ.
    local bassGain=s.count==3 and S.BandGain(d,1)*.5 or (s.web==s.ch and d:GetEQLow()==0) and 0 or 1
    if bassGain>0 and level>0 and (low>0 or d.lpMotion) then
        s.ch:FFT(s.fft,FFT_256)
        s.bass=math.Clamp(((s.fft[2] or 0)+(s.fft[3] or 0))*3*bassGain,0,1)
    else s.bass=0 end
    local monitor=IsValid(S.Frame) and S.OpenDesk==d and S.MixVisible
    if monitor and S.Analysing then S.Analyse(s) end
    if monitor or (live and fader>1) then s.peak=S.PeakEstimate(d,s) end
    s.trim=1
    if live and fader>1 then
        s.trim=S.RadioGain(s,s.web and s.web.inputPeak or s.peak,fader,RealTime())
    else
        s.radioTrim=1
    end
    bus.bass = math.max(bus.bass,level*fader*s.bass)
    local gain = level*d:GetMaster()/100
    -- Réserver la marge avant les deux volumes. Baisser A ne doit pas
    -- faire remonter B, même si les deux sources satureraient ensemble.
    gain=math.min(1,gain)
    bus.fullLevel=bus.fullLevel+gain
    bus.levels[key]=gain*fader*s.trim
end

local function mix(d,list,ear)
    if not S.On(d) or volume:GetFloat()<=0 then return release(d) end
    local video,url,start,scope=S.VideoSoundSource(d)
    if d:GetSource()=="" and d:GetSourceB()=="" and not video then return release(d) end
    local cue = S.CueDesk==d and S.Cue or nil
    if #list==0 and not cue then return release(d) end
    local a,b,inRange,v=S.Coverage(d,list,ear,video~=nil)
    if not inRange and not cue then return release(d) end
    if inRange and not online:GetBool() then
        local function remote(source) return source:sub(1,8)=="https://" and S.ValidSource(source) end
        if (a.level>0 and remote(d:GetSource())) or (b.level>0 and remote(d:GetSourceB()))
            or (v and v.level>0 and url and not d:GetVideoMuted()) then S.OfferInternet() end
    end
    local bus = S.Audio[d] or {}
    S.Audio[d] = bus
    bus.subReach=(a.level>0 and a.low>0) or (b.level>0 and b.low>0)
    bus.bass = 0
    bus.levels=bus.levels or {}
    bus.levels.A,bus.levels.B=0,0
    bus.fullLevel=0
    if a.routed or cue=="A" then
        deck(d,bus,"A",d:GetSource(),d:GetLive(),d:GetStarted(),a.level,a.low,d:GetGainA()/100)
    else close(bus,"A") end
    if b.routed or cue=="B" then
        deck(d,bus,"B",d:GetSourceB(),d:GetLiveB(),d:GetStartedB(),b.level,b.low,d:GetGainB()/100)
    else close(bus,"B") end
    local videoLevel=0
    if v and S.On(scope) and d:GetVideoHold()==0 and not d:GetVideoMuted() then
        videoLevel=math.min(1,v.level*d:GetMaster()/100)*d:GetVideoGain()/100
        bus.fullLevel=bus.fullLevel+videoLevel
    end
    local scale=1/math.max(1,bus.fullLevel)
    local personal=volume:GetFloat()
    if v and (v.level>0 or cue=="V") and S.On(scope) and S.MixVideoSound then
        local output=videoLevel*scale*(1-(d.lpDucking or 0))
        if cue then output=cue=="V" and d:GetVideoHold()==0 and .6 or 0 end
        S.MixVideoSound(d,url,start,scope,output*personal)
    elseif S.ClearVideoSound then S.ClearVideoSound(d) end
    local monitor=IsValid(S.Frame) and S.OpenDesk==d and S.MixVisible
    local peak=0
    local reactive=d:GetReactive() or d.lpClockUsed
    if reactive then
        bus.bins=bus.bins or {}
        for i=1,24 do bus.bins[i]=0 end
    else
        bus.signal,bus.pulse,bus.hitUntil=false,0,nil
    end
    for key,gain in pairs(bus.levels) do
        local state=bus[key]
        if state and IsValid(state.ch) then
            local output=gain*scale*(1-(d.lpDucking or 0))
            state.roomGain=output
            if reactive and output>0 and state.hold==0 then
                S.AddSpectrum(bus,d,state,output)
            end
            if monitor then
                state.roomPeak=(state.peak or 0)*output
                peak=peak+state.roomPeak
            end
            if cue then
                output=cue==key and state.hold==0 and 0.6 or 0
            end
            local coverage=key=="A" and a or b
            local clarity=coverage.high or 1
            state.pan=cue and 0 or coverage.pan
            state.clarity=cue and 1 or clarity
            -- Façade seule à -10 dB environ. Les caissons complètent le grave
            -- sans consommer la marge des médiums ni changer le fondu A/B.
            state.lowBoost=cue and 1 or math.min(1.65,(.32+1.12*coverage.low)*(1+.18*(1-clarity)))
            S.Output(d,state,output*personal)
        end
    end
    if reactive then S.FinishSpectrum(bus,CurTime()) end
    if monitor then
        bus.roomPeak=peak
        if peak>=1 then bus.clipUntil=RealTime()+1.2 end
    end
end

timer.Create("LP_SonoScan",0.4,0,function()
    local now=RealTime()
    -- Le balayage de secours couvre le rechargement Lua et les arrivées en cours de partie.
    if now>=nextFull then
        for _,e in ipairs(ents.FindByClass("lp_sono_*")) do
            if e.LPDevice then known[e]=true end
        end
        nextFull=now+5
    end
    local groups,lights,audio,fog,stageFX = {},{},{},{},{}
    for e in pairs(known) do
        if not IsValid(e) then known[e]=nil
        elseif e.LPKind=="desk" then
            groups[e]=groups[e] or {}
        elseif e.LPDevice then
            if e.LPKind=="fog" then fog[#fog+1]=e end
            if S.StageFX[e.LPKind] then stageFX[#stageFX+1]=e end
            local d = e:GetDesk()
            if IsValid(d) and d.LPKind == "desk" then
                groups[d] = groups[d] or {}
                table.insert(groups[d],e)
                local set=S.IsAudio(e) and audio or lights
                if e.LPKind~="mic" and e.LPKind~="ledwall" and e.LPKind~="fog" and not S.StageFX[e.LPKind] then
                    set[d]=set[d] or {}
                    table.insert(set[d],e)
                end
            end
        end
    end
    for d in pairs(groups) do d.lpClockUsed=nil d.lpMotion=nil end
    if S.MotionEnabled and S.MotionEnabled() then
        for d,list in pairs(groups) do
            for _,e in ipairs(list) do
                if S.IsAudio(e) and EyePos():DistToSqr(e:GetPos())<340^2 then d.lpMotion=true break end
            end
        end
    end
    for d in pairs(groups) do
        local source=S.Clock(d)
        if source~=d and d:GetReactive() then source.lpClockUsed=true end
    end
    S.Devices,S.LightGroups,S.FogMachines,S.StageFXMachines,speakers=groups,lights,fog,stageFX,audio
    for d in pairs(S.Audio) do if not groups[d] then release(d) end end
end)
-- Le moteur vocal expose un seul canal par joueur. Limiter la correction à
-- la parole dans la zone des enceintes et conserver le réglage de l'auditeur.
local voiceLevels={}
local function restoreVoice(p)
    local v=voiceLevels[p]
    if v and not v.external and IsValid(p) and math.abs(p:GetVoiceVolumeScale()-v.applied)<.0001 then
        p:SetVoiceVolumeScale(v.original)
    end
    voiceLevels[p]=nil
end
function S.ResetVoices()
    for p in pairs(voiceLevels) do restoreVoice(p) end
end
hook.Add("PlayerEndVoice","LPSono.VoiceEnd",restoreVoice)
hook.Add("ShutDown","LPSono.VoiceReset",S.ResetVoices)
hook.Add("PreCleanupMap","LPSono.VoiceReset",S.ResetVoices)
local function adjust(p,gain)
    local v=voiceLevels[p]
    local current=p:GetVoiceVolumeScale()
    if v and math.abs(current-v.applied)>.0001 then v.external=true end
    if v and v.external then return end
    if gain>=1 then restoreVoice(p) return end
    if not v then
        if current<=0 then return end
        v={original=current,applied=current}
        voiceLevels[p]=v
    end
    local level=v.original*gain
    if math.abs(level-v.applied)>.0001 then
        p:SetVoiceVolumeScale(level)
        v.applied=p:GetVoiceVolumeScale()
    end
end
-- Aucun enregistrement vocal. Un seul gain par locuteur sur le client.
function S.FeedbackRisk(m,devices)
    local p=m:GetAnnouncer()
    if not IsValid(p) or not p.EyePos then return false end
    local pos=m.LPProduct=="voxhf" and p:EyePos() or m:WorldSpaceCenter()
    for _,e in ipairs(devices) do
        if IsValid(e) and e.LPKind=="speaker" and e:GetDesk()==m:GetDesk() and S.On(e)
            and not e:GetMuted() and e:GetTrim()>40 and S.FoldGain(e,m)>0 then
            local d,z=m:GetDesk(),e:GetSoundZone()
            if d["GetZoneMute"..z](d)==0 and d["GetZoneLevel"..z](d)>0 then
                local delta=pos-S.SoundOrigin(e)
                local dist=delta:Length()
                if dist<120 and (dist<10 or S.SoundDot(e,delta,dist)>.65) then return true end
            end
        end
    end
    return false
end
local function mixVoice(d,m,p,listener,level,priority)
    local gain=S.MicGain(d,m)*level*S.HFSignal(m,p)
    if priority and m.GetVoicePriority and m:GetVoicePriority()==0 then gain=gain*.32 end
    if m.GetVoiceSafe and m:GetVoiceSafe()==1 then
        if m.lpRisk then gain=gain*.5 end
        gain=math.min(gain,.92/math.max(.01,p:VoiceVolume()))
    end
    if not S.RadioPass(m,p,CurTime()) then gain=.015 end
    if p~=listener then
        local nextGain=math.Clamp(gain,.005,1)
        local v=voiceLevels[p]
        if v and v.original>0 and nextGain>.02 then
            nextGain=math.Approach(v.applied/v.original,nextGain,.24)
        end
        adjust(p,nextGain)
        if voiceLevels[p] then voiceLevels[p].active=true end
    end
end
function S.MixVoices(listener,now)
    for _,v in pairs(voiceLevels) do v.active=false end
    local ear=listener:GetPos()
    for d,devices in pairs(S.Devices) do
        if IsValid(d) then
            local priority,cut=false,0
            local enabled=S.On(d) and d:GetMaster()>0 and d:GetMicMaster()>0
            if enabled then
                for _,m in ipairs(devices) do
                    if IsValid(m) and m.LPKind=="mic" then
                        m.lpSpeaker=nil
                        local p=m:GetAnnouncer()
                        if m:GetDesk()==d and S.On(m) and not m:GetMuted() and m:GetTrim()>0 and m:GetMicLevel()>0
                            and IsValid(p) and p:IsSpeaking() and (p==listener or (not p:IsMuted() and p:GetVoiceVolumeScale()>0)) then
                            local covered,level=S.MicCovered(d,m,ear,devices,true)
                            if covered then
                                m.lpSpeaker,m.lpLevel=p,level
                                if (m.lpRiskAt or 0)<=now then
                                    m.lpRiskAt=now+.3
                                    m.lpRisk=S.FeedbackRisk(m,devices)
                                end
                                if p:VoiceVolume()>.005 and S.RadioPass(m,p,CurTime()) then
                                    if p~=listener and m.GetVoiceReceived and (not m:GetVoiceReceived() or m.lpReceiptAt)
                                        and (m.lpReceiptAt or 0)<=now and S.MicGain(d,m)*level*S.HFSignal(m,p)>.005 then
                                        m.lpReceiptAt=now+1
                                        net.Start("lp_sono_heard")
                                        net.WriteUInt(p:EntIndex(),16)
                                        net.SendToServer()
                                    end
                                    if m.GetVoicePriority and m:GetVoicePriority()==1 then priority=true end
                                    local v=m.GetVoiceCut and m:GetVoiceCut() or 101
                                    cut=math.max(cut,v==101 and d:GetMicDuck() or v)
                                    if m.lpRisk and m:GetVoiceSafe()==0 and (d.lpWhistle or 0)<now and p~=listener then
                                        d.lpWhistle=now+8
                                        sound.Play("buttons/blip1.wav",listener:EyePos(),45,125,.025)
                                    end
                                end
                            end
                        end
                    end
                end
                for _,m in ipairs(devices) do
                    if IsValid(m) and m.LPKind=="mic" and m.lpSpeaker then
                        mixVoice(d,m,m.lpSpeaker,listener,m.lpLevel,priority)
                    end
                end
            end
            if cut>0 then d.lpTalkUntil,d.lpCut=now+.3,cut/100 end
            local wanted=enabled and (d.lpTalkUntil or 0)>now and d.lpCut or 0
            local current=d.lpDucking or 0
            d.lpDucking=math.Approach(current,wanted,wanted>current and .12 or .055)
        end
    end
    for p,v in pairs(voiceLevels) do if not v.active then restoreVoice(p) end end
end
timer.Create("LP_SonoVoices",.075,0,function()
    local listener=LocalPlayer()
    if IsValid(listener) then S.MixVoices(listener,RealTime()) else S.ResetVoices() end
end)
local empty={}
timer.Create("LP_SonoMix",0.05,0,function()
    if not IsValid(LocalPlayer()) then return end
    local ear=EyePos()
    S.TraceAudio(ear)
    for d in pairs(S.Devices) do
        if IsValid(d) then mix(d,speakers[d] or empty,ear)
        else release(d) end
    end
end)

-- Diagnostic local uniquement, pendant la prise de parole.
concommand.Add("lp_sono_micro_check",function()
    local listener=LocalPlayer()
    if not IsValid(listener) then return end
    local found=false
    for d,devices in pairs(S.Devices) do
        if IsValid(d) then
            for _,m in ipairs(devices) do
                if IsValid(m) and m.LPKind=="mic" and m:GetDesk()==d then
                    found=true
                    local p=m:GetAnnouncer()
                    local covered,level=S.MicCovered(d,m,listener:GetPos(),devices,true)
                    local state="micro fermé"
                    if IsValid(p) then
                        if p==listener then state="vous parlez sur ce micro"
                        elseif p:IsMuted() or p:GetVoiceVolumeScale()<=0 then state="joueur muet sur ce poste"
                        elseif not covered then state="hors couverture ou sortie coupée"
                        elseif not p:IsSpeaking() then state="aucune voix reçue ici"
                        else state=string.format("voix reçue ici, entrée %.1f %%, volume joueur %.1f %%",p:VoiceVolume()*100,p:GetVoiceVolumeScale()*100) end
                    end
                    print(string.format("[LP] Micro #%d | %s | couverture %.0f %% | gain micro %.0f %% | relais public %s",
                        m:EntIndex(),state,level*100,S.MicGain(d,m)*100,m:GetVoiceRouted() and "oui" or "non"))
                end
            end
        end
    end
    if not found then print("[LP] Aucun micro relié visible sur ce poste.") end
end)

-- Relevé ponctuel, sans URL ni modification du mix.
concommand.Add("lp_sono_audio_check",function()
    local found=false
    print(string.format("[LP] Volume personnel %.0f %%",volume:GetFloat()*100))
    for d,bus in pairs(S.Audio) do
        if IsValid(d) then
            for _,key in ipairs({"A","B"}) do
                local s=bus[key]
                if s and IsValid(s.ch) then
                    found=true
                    local peak=S.PeakEstimate(d,s)
                    local speaker=bus["anchor"..key]
                    print(string.format("[LP] #%d %s | entrée %.1f %% | façade #%d | gain radio x%.2f | gain salle x%.2f | crête estimée %.1f %% | canal 1 x%.2f%s",
                        d:EntIndex(),key,peak*100,IsValid(speaker) and speaker:EntIndex() or 0,s.trim or 1,s.roomGain or 0,
                        peak*(s.roomGain or 0)*100,s.ch:GetVolume(),S.CueDesk==d and S.Cue and " | préécoute" or ""))
                end
            end
        end
    end
    if not found then print("[LP] Aucun canal chargé ici. Vérifiez la source, la zone, la portée et l’alimentation.") end
end)

