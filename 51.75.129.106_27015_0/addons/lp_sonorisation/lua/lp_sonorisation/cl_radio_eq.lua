-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/cl_radio_eq.lua
-- Filtrage local du direct. Le lecteur natif reste audible jusqu'au premier
-- échantillon du navigateur. Une seule sortie est ouverte à la fois.
local S=LP_Sono
local enabled=CreateClientConVar("lp_sono_radio_eq","1",true,false,"Égaliseur des radios via le navigateur intégré",0,1)
local master=GetConVar("volume")
local background=GetConVar("snd_mute_losefocus")
local active,retry={},{}
local html=[=[<!doctype html><meta name="referrer" content="no-referrer">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'unsafe-inline'; media-src LP_AUDIO_ORIGIN">
<script>
var a=new Audio(),c=new AudioContext(),src=c.createMediaElementSource(a);
a.crossOrigin="anonymous";
var mono=c.createGain();mono.channelCount=1;mono.channelCountMode="explicit";src.connect(mono);
// Linkwitz-Riley 24 dB/octave. Compensation de phase de la voie basse.
function filter(input,type,f,q){
 var b=c.createBiquadFilter();b.type=type;b.frequency.value=f;b.Q.value=q;
 input.connect(b);return b;
}
function split(input,type,f){
 return filter(filter(input,type,f,-3.0103),type,f,-3.0103);
}
var topBand=split(mono,"highpass",200),an=c.createAnalyser();
function part(input){
 var g=c.createGain();input.connect(g);g.connect(an);return g.gain;
}
var lo=part(filter(split(mono,"lowpass",200),"allpass",4000,Math.SQRT1_2)),
 mid=part(split(topBand,"lowpass",4000)),hi=part(split(topBand,"highpass",4000));
var pan=c.createStereoPanner(),out=c.createGain();out.gain.value=0;
an.connect(pan);pan.connect(out);out.connect(c.destination);
an.fftSize=1024;an.smoothingTimeConstant=0;an.minDecibels=-100;an.maxDecibels=0;
var input=c.createAnalyser();input.fftSize=1024;mono.connect(input);
var wave=new Float32Array(1024),bins=new Uint8Array(512),last=0;
function mix(l,m,h,v,p){
 last=Date.now();
 [lo,mid,hi,out.gain,pan.pan].forEach(function(param,i){
  param.setTargetAtTime([l,m,h,v,p][i],c.currentTime,.015);
 });
}
a.onerror=function(){console.log("eqfail")};
function start(url){a.src=url;c.resume();a.play().catch(a.onerror)}
setInterval(function(){
 if(last && Date.now()-last>1200){out.gain.cancelScheduledValues(0);out.gain.value=0;last=0}
 if(c.state!="running" || a.paused || a.readyState<2)return;
 an.getFloatTimeDomainData(wave);an.getByteFrequencyData(bins);
 var peak=0;for(var i=0;i<wave.length;i++)peak=Math.max(peak,Math.abs(wave[i]));
 input.getFloatTimeDomainData(wave);
 var raw=0;for(var j=0;j<wave.length;j++)raw=Math.max(raw,Math.abs(wave[j]));
 console.log("eq:"+a.currentTime.toFixed(3)+":"+peak.toFixed(5)+":"+raw.toFixed(5)+":"+btoa(String.fromCharCode.apply(null,bins)));
},50);
console.log("eqinit");
</script>]=]
local db={[0]=0}
for i=1,255 do db[i]=10^((i/255-1)*5) end
local Channel={}
Channel.__index=Channel
function Channel:IsValid() return IsValid(self.panel) end
function Channel:Stop()
    active[self]=nil
    if IsValid(self.panel) then self.panel:Remove() end
    self.panel=nil
end
function Channel:GetState() return GMOD_CHANNEL_PLAYING end
function Channel:GetTime() return self.time end
function Channel:GetLength() return 0 end
function Channel:GetVolume() return self.volume or 0 end
function Channel:SetVolume(v) self.volume=v end
function Channel:GetLevel() return self.peak,self.peak end
function Channel:FFT(t,size)
    local data=self.data
    if size==FFT_256 then
        for i=1,12 do
            local j=(i-1)*4+1
            t[i]=db[math.max(data:byte(j,j+3))]
        end
    else
        for i=1,410 do t[i]=db[data:byte(i)] end
    end
end
local function spawn(s)
    local host=s.url:match("^https://([%w%.%-]+)/")
    if not host or not S.ValidSource(s.url) then return end
    local p=vgui.Create("DHTML")
    if not IsValid(p) then return end
    local ch=setmetatable({panel=p,deadline=RealTime()+12,time=0,peak=0},Channel)
    active[ch]=true
    p:SetSize(8,8)
    p:SetPos(-32,-32)
    p:SetPaintedManually(true)
    p:SetMouseInputEnabled(false)
    p:SetKeyboardInputEnabled(false)
    p:SetAllowLua(false)
    p.ConsoleMessage=function(_,msg)
        if msg=="eqinit" then p:QueueJavascript("start("..string.format("%q",s.url)..")") return end
        if msg=="eqfail" then ch.failed=true return end
        local time,peak,input,raw=msg:match("^eq:([%d.]+):([%d.]+):([%d.]+):(.+)$")
        if not time or tonumber(time)<=ch.time then return end
        local data=util.Base64Decode(raw)
        if not data or #data~=512 then return end
        ch.time,ch.peak,ch.inputPeak=tonumber(time),tonumber(peak),tonumber(input)
        if ch.data or ch.peak>0 then ch.data,ch.deadline=data,RealTime()+4 end
    end
    -- L'URL validée est passée comme donnée, sans insertion dans la page.
    p:SetHTML((html:gsub("LP_AUDIO_ORIGIN","https://"..host)))
    return ch
end
function S.StopRadioEQ(s)
    if s.web then s.web:Stop() s.web=nil end
end
function S.StopRadioBrowsers()
    for ch in pairs(active) do ch:Stop() end
end
hook.Add("ShutDown","LPSono.RadioEQ",S.StopRadioBrowsers)
function S.RadioEQ(d,s,gain)
    local now=RealTime()
    local wanted=s.lowBoost~=nil and s.lowBoost~=1 or d:GetEQLow()~=12 or d:GetEQMid()~=12 or d:GetEQHigh()~=12
    local allowed=vgui and enabled:GetBool() and s.url:sub(1,8)=="https://" and (retry[s.url] or 0)<=now
    local ch=s.web
    if not ch then
        if not wanted then s.eqStatus=nil return end
        if gain<=0 then s.eqStatus="Sortie coupée" return end
        if not allowed then s.eqStatus="EQ indisponible" return end
        for url,t in pairs(retry) do if t<=now then retry[url]=nil end end
        if table.Count(active)>=2 then s.eqStatus="EQ occupé" return end
        ch=spawn(s)
        if not ch then retry[s.url]=now+60 s.eqStatus="EQ indisponible" return end
        s.web=ch
    end
    if not allowed or ch.failed or not ch:IsValid() or now>ch.deadline then
        if allowed then retry[s.url]=now+60 end
        s.eqStatus="EQ indisponible"
        S.StopRadioEQ(s)
        if s.ch==ch then s.deadline=0 return true end
        return
    end
    if not ch.data then
        if not wanted then S.StopRadioEQ(s) s.eqStatus=nil else s.eqStatus="Connexion EQ…" end
        return
    end
    if s.ch~=ch then
        s.ch:Stop()
        s.parts[1],s.ch,s.output=ch,ch,nil
        s.radioPeak,s.radioTrim=nil,nil
    end
    s.eqStatus="EQ actif"
    local v=gain*(master and master:GetFloat() or 1)
    if background and background:GetBool() and not system.HasFocus() then v=0 end
    ch:SetVolume(gain)
    local command=string.format("mix(%.5f,%.5f,%.5f,%.5f,%.3f)",S.BandGain(d,1)*.5*(s.lowBoost or 1),
        S.BandGain(d,2)*.5,S.BandGain(d,3)*.5*(s.clarity or 1),math.Clamp(v,0,6),s.pan or 0)
    if command~=ch.last or now>=(ch.next or 0) then
        ch.panel:QueueJavascript(command)
        ch.last,ch.next=command,now+.4
    end
    return true
end

