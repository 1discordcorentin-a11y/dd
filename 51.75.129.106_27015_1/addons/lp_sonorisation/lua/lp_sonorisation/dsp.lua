-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/dsp.lua
local S=LP_Sono
local bands={"EQLow","EQMid","EQHigh"}
function S.CloseDeck(s)
    if not s then return end
    s.failed=true
    if s.web then S.StopRadioEQ(s) end
    for _,ch in pairs(s.parts) do if IsValid(ch) then ch:Stop() end end
    s.parts={} s.ch=nil
end
-- Le début et la fin d’une boucle sont voisins.
function S.LoopDistance(a,b,length)
    return math.abs((a-b+length*.5)%length-length*.5)
end
function S.Align(s)
    if s.blocs then return false end   -- 31/12 : flux lu par blocs, SetTime impossible
    local length=s.ch:GetLength()
    if length<=0 then return false end
    local pos=math.max(0,((s.hold>0 and s.hold or CurTime())-s.start)*s.rate)%length
    for _,ch in ipairs(s.parts) do
        ch:SetPlaybackRate(s.rate)
        ch:SetTime(pos)
    end
    return true
end
-- Le préparateur limite la somme des bandes à 0,44. À EQ neutre
-- on retrouve une crête nominale de 0,88 au lieu de 0,22.
local function bandGain(d,i)
    local v=d["Get"..bands[i]](d)
    return v==0 and 0 or 2*10^((v-12)/20)
end

S.BandGain=bandGain

-- Somme prudente des crêtes, pas une mesure PCM du mix final.
function S.PeakEstimate(d,s)
    local peak=0
    for i,part in ipairs(s.parts) do
        local l,r=part:GetLevel()
        peak=peak+math.max(l or 0,r or 0)*(s.count==1 and 1 or bandGain(d,i)*(i==1 and (s.lowBoost or 1) or 1))
    end
    return peak
end
function S.Output(d,s,gain)
    if s.live and s.count==1 and S.RadioEQ then
        local silent=d:GetEQLow()==0 and d:GetEQMid()==0 and d:GetEQHigh()==0
        if S.RadioEQ(d,s,silent and 0 or gain) then return end
        if silent then gain=0 end
    end
    local pan=s.pan or 0
    if s.lastPan~=pan then
        for _,part in ipairs(s.parts) do part:SetPan(pan) end
        s.lastPan=pan
    end
    if s.count==1 then
        if s.output~=gain then s.ch:SetVolume(gain) s.output=gain end
        return
    end
    for i,ch in ipairs(s.parts) do
        local eq=i==1 and (s.lowBoost or 1) or i==3 and (s.clarity or 1) or 1
        local g=gain*bandGain(d,i)*eq
        if s.last[i]~=g then ch:SetVolume(g) s.last[i]=g end
    end
end

-- Un seul spectre par régie et par cycle du mix, partagé par tous les appareils.
local edges={2,3,4,5,6,7,9,11,14,17,21,26,32,40,49,60,74,91,112,138,170,210,260,325,410}
function S.AddSpectrum(bus,d,s,weight)
    if weight<=0 then return end
    local bins=bus.bins
    local fft=s.visualFFT or {}
    s.visualFFT=fft
    for part,ch in ipairs(s.parts) do
        local gain=weight*(s.count==1 and 1 or bandGain(d,part)*(part==1 and (s.lowBoost or 1) or 1))
        if gain>0 then
            ch:FFT(fft,FFT_1024)
            for i=1,24 do
                local sum=0
                for j=edges[i],edges[i+1]-1 do
                    local v=fft[j] or 0
                    sum=sum+v*v
                end
                bins[i]=bins[i]+math.sqrt(sum)*gain
            end
        end
    end
end
function S.FinishSpectrum(bus,now)
    local bass,energy=0,0
    local bars=bus.bars or {}
    bus.bars=bars
    for i=1,24 do
        local v=bus.bins[i]
        if i<=4 then bass=bass+v end
        energy=energy+v
        local height=math.min(1,math.sqrt(v*3))
        bars[i]=math.max(height,(bars[i] or 0)*.72)
    end
    local avg=bus.avgBass or 0
    bus.avgBass=avg*.86+bass*.14
    if bass>.015 and bass>avg*1.55 and now>=(bus.nextHit or 0) then
        bus.hitUntil=now+.085
        bus.nextHit=now+.60
    end
    -- Le fond continu reste sous les attaques, même sur une radio compressée.
    local attack=math.max(0,bass-avg)/(.06+avg)
    bus.pulse=math.min(1,.38*bass+.14*energy+.65*attack)
    bus.signal=energy>.0005
    if not bus.signal then
        bus.hitUntil=nil
        for i=1,24 do bars[i]=0 end
    end
end
function S.WallBand(bus,i,n)
    if not bus or not bus.signal then return 0 end
    local h=0
    for j=1+i*24/n,(i+1)*24/n do h=math.max(h,bus.bars[j]) end
    return h
end

-- Mesure les transitoires du fichier non préparé, seulement pendant l'analyse.
function S.Analyse(s)
    if s.count~=1 or (not s.live and s.tempo) then return end
    local t=s.live and RealTime() or s.ch:GetTime()
    if s.live and s.measured and t-s.measured>12 then s.tempo=nil end
    local a=s.analysis
    if not a or t<a.t or t-a.t>.4 then
        a={t=t,avg=0,last=-1,peaks={},start=t}
        s.analysis=a
    end
    a.t=t
    s.ch:FFT(s.fft,FFT_256)
    local energy=0
    for i=2,12 do energy=energy+(s.fft[i] or 0)^2 end
    a.avg=a.avg*.86+energy*.14
    if energy<.0001 or energy<1.6*a.avg or t-a.last<.26 then return end
    a.last=t
    local peaks=a.peaks
    peaks[#peaks+1]=t
    if #peaks>48 then table.remove(peaks,1) end
    if #peaks<12 or t-a.start<8 then return end
    if s.live and (a.nextEstimate or 0)>t then return end
    a.nextEstimate=t+2
    local best=0
    for bpm=80,170 do
        local x,y=0,0
        for _,pt in ipairs(peaks) do
            local angle=pt*bpm*math.pi/30
            x=x+math.cos(angle) y=y+math.sin(angle)
        end
        local score=(x*x+y*y)/(#peaks)^2
        if score>best then
            best=score
            if best>.50 then s.measured=t s.tempo=bpm s.offset=(math.atan2(y,x)/(2*math.pi)%1)*60/bpm end
        end
    end
end

