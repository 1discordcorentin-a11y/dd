-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/cl_visual.lua
local S=LP_Sono
local defaultWall=S.DrawWall
local remote=CreateClientConVar("lp_sono_media","1",true,false,"Images et vidéos distantes sur les écrans",0,1)
local pool={}
local videoMix={}
local gameVolume=GetConVar("volume")
local muteBackground=GetConVar("snd_mute_losefocus")
local function online()
    return remote:GetBool() and GetConVar("lp_sono_online"):GetBool()
end
local function release(key,item)
    if IsValid(item.panel) then item.panel:Remove() end
    if item.audioDesk and videoMix[item.audioDesk]==item then videoMix[item.audioDesk]=nil end
    pool[key]=nil
end
function S.StopVisuals()
    for key,item in pairs(pool) do release(key,item) end
end
hook.Add("ShutDown","LPSono.Media",S.StopVisuals)
local youtubeErrors={
    [2]="Lien YouTube invalide",[5]="Vidéo incompatible avec le navigateur du jeu",
    [100]="Vidéo YouTube privée ou supprimée",[101]="Intégration interdite par l’auteur",
    [150]="Intégration interdite par l’auteur",[153]="Référent HTTPS manquant pour le lecteur"
}
local embedErrors={
    ["missing"]="Page du lecteur introuvable sur le site",["sdk-error"]="Lecteur du fournisseur inaccessible",
    autoplay="Lecture automatique bloquée par le navigateur",["bad-link"]="Lien du lecteur invalide"
}
-- Les lecteurs intégrés reçoivent uniquement un identifiant contrôlé.
local function create(item)
    local p=vgui.Create("DHTML")
    if not IsValid(p) then item.error="Navigateur indisponible" return end
    item.panel=p
    p:SetSize(item.provider and 768 or 512,item.provider and 432 or 512)
    p:SetPos(-1024,-768)
    p:SetPaintedManually(true)
    p:SetMouseInputEnabled(false)
    p:SetKeyboardInputEnabled(false)
    p:SetAllowLua(false)
    p.ConsoleMessage=function(_,msg)
        local w,h=msg:match("^lpready:(%d+):(%d+)$")
        local stage=msg:match("^lpembed:([a-z%-]+)$")
        local code=tonumber(msg:match("^lpyoutube:(%d+)$"))
        if w and tonumber(h)>0 and tonumber(w)>0 then
            item.ratio,item.error=tonumber(w)/tonumber(h),nil
        elseif item.provider and stage then
            if embedErrors[stage] then item.error=embedErrors[stage]
            elseif stage=="boot" then item.playerStep=item.playerStep or "boot"
            elseif stage=="sdk" or stage=="player" then item.playerStep=stage end
        elseif item.provider=="youtube" and code then
            item.error=youtubeErrors[code] or "Erreur YouTube ("..code..")"
        elseif msg=="lpoffline" then item.error="Chaîne hors ligne"
        elseif msg=="lpblocked" then item.error="Lecture intégrée refusée"
        elseif msg=="lperror" then item.error="Média illisible" end
        local duration=msg:match("^lpduration:([%d%.]+)$")
        if duration then item.duration=tonumber(duration) end
    end
    if item.provider then
        local expected=S.MediaPlayer:match("^[^#]+")
        local original=p.OnDocumentReady
        p.OnDocumentReady=function(self,url)
            if original then original(self,url) end
            if type(url)~="string" or url:match("^[^#]+")~=expected then return end
            p:QueueJavascript([[console.log(document.querySelector('meta[name="lp-scene-player"]') ||
                document.title === "Liberty Paris • Écran de scène" ? "lpembed:boot" : "lpembed:missing");]])
        end
        local offset=math.floor(math.max(0,CurTime()-item.start))
        p:OpenURL(expected.."#"..item.provider.."/"..item.id.."/"..offset)
        return
    end
    local host=item.url:match("^https://([%w%.%-]+)/")
    local url=item.url:gsub("&","&amp;")
    local video=item.mode=="video"
    local tag=video and '<video muted loop playsinline autoplay id="m"></video>' or '<img id="m">'
    p:SetHTML([[<!doctype html><meta name="referrer" content="no-referrer">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src https://]]..host..[[; media-src https://]]..host..[[">
<style>body{margin:0;background:black}#m{width:100%;height:100%;object-fit:contain;position:absolute}</style>]]..tag..[[
<script>var m=document.getElementById("m");
m.onerror=function(){console.log('lperror')};
m.onload=function(){console.log('lpready:'+m.naturalWidth+':'+m.naturalHeight)};
m.onloadedmetadata=function(){
 if(!m.videoWidth)return;
 console.log('lpready:'+m.videoWidth+':'+m.videoHeight);
 if(isFinite(m.duration))console.log('lpduration:'+m.duration.toFixed(3));
};
var lastMix=0;
function lpVideoMix(elapsed,paused,gain){
 if(!isFinite(m.duration)||m.duration<=0)return;
 var pos=elapsed%m.duration,delta=Math.abs(m.currentTime-pos);
 if(Math.min(delta,m.duration-delta)>(paused ? .1 : .4))m.currentTime=pos;
 if(paused)m.pause();
 else if(m.paused){var play=m.play();if(play)play.catch(function(){});}
 m.volume=gain;m.muted=gain<=0;lastMix=Date.now();
}
if(m.tagName==='VIDEO')setInterval(function(){if(Date.now()-lastMix>700)m.muted=true;},200);
m.muted=true;</script><div id="src" data-src="]]..url..[["></div>
<script>m.src=document.getElementById("src").getAttribute("data-src");</script>]])
end
-- Un décodeur par source et départ commun. Les écrans hors champ cessent de le solliciter.
hook.Add("Think","LPSono.Media",function()
    if not next(pool) then return end
    local now=RealTime()
    for key,item in pairs(pool) do
        if not online() or now-item.last>3 then release(key,item)
        elseif not item.error and now>=item.update then
            if not item.panel then create(item) end
            local p=item.panel
            if IsValid(p) then
                if not item.ratio and now-item.first>(item.provider and 30 or 18) then
                    item.error=not item.provider and "Chargement impossible" or not item.playerStep and
                        "Page du lecteur inaccessible sur le site" or item.playerStep=="boot" and
                        "Le fournisseur n’a pas chargé son lecteur" or "Le lecteur n’a pas démarré la vidéo"
                end
                if not item.provider and item.mode=="video" and item.ratio and now>=item.sync then
                    local elapsed,paused,gain=math.max(0,CurTime()-item.start),false,0
                    local d=IsValid(item.scope) and S.VideoDesk(item.scope)
                    local _,url,start,scope
                    if IsValid(d) then _,url,start,scope=S.VideoSoundSource(d) end
                    local follows=scope==item.scope and url==item.url and start==item.start
                    if follows then
                        elapsed,paused=S.VideoPosition(d,CurTime())
                        if videoMix[d]==item and (item.audioAt or 0)>now then gain=item.gain end
                    end
                    item.sync=now+(follows and .2 or 1)
                    local command=string.format("lpVideoMix(%.3f,%s,%.4f)",elapsed,tostring(paused),math.Clamp(gain,0,1))
                    p:QueueJavascript(command)
                end
                if item.lastDraw and now-item.lastDraw<.5 then
                    p:UpdateHTMLTexture()
                    item.mat=p:GetHTMLMaterial()
                end
            end
            item.update=now+(item.mode=="image" and item.ratio and item.mat and 1 or .05)
        end
    end
end)
local function mediaKey(mode,url,start,scope)
    return mode.."|"..(mode=="video" and start or 0).."|"..(mode=="video" and IsValid(scope) and scope:EntIndex() or 0).."|"..url
end

function S.ReleaseVisualPreview(mode,url,start)
    if mode~="video" then return end
    local key=mediaKey(mode,url,start)
    if pool[key] then release(key,pool[key]) end
end

local function media(mode,url,start,scope,visual)
    if not online() then return nil,"Médias désactivés" end
    local key=mediaKey(mode,url,start,scope)
    local item=pool[key]
    local now=RealTime()
    if not item then
        local err=S.VisualError(mode,url)
        if err then return nil,err end
        local n=0
        for _ in pairs(pool) do n=n+1 end
        if n>=4 then return nil,"Limite de 4 médias" end
        item={mode=mode,url=url,start=start,scope=scope,first=now,update=0,sync=0}
        item.provider,item.id=S.VisualProvider(url)
        pool[key]=item
    end
    item.last=now
    if visual then item.lastDraw=now end
    return item
end

function S.ClearVideoSound(d)
    local item=videoMix[d]
    if item then item.audioAt,item.sync=0,0 end
    videoMix[d]=nil
    if IsValid(d) then d.lpVideoError=nil end
end

function S.MixVideoSound(d,url,start,scope,gain)
    local item,err=media("video",url,start,scope,false)
    if videoMix[d]~=item then S.ClearVideoSound(d) end
    videoMix[d]=item
    d.lpVideoError=err
    if not item then return end
    item.audioDesk=d
    local output=gain*(gameVolume and gameVolume:GetFloat() or 1)
    if muteBackground and muteBackground:GetBool() and not system.HasFocus() then output=0 end
    if math.abs((item.gain or 0)-output)>.005 then item.sync=0 end
    item.gain,item.audioAt=output,RealTime()+.3
end

function S.VideoSoundStatus(d)
    local item=videoMix[d]
    if not item then return d.lpVideoError,0 end
    local err=item.error
    if not err and not item.ratio then err="Chargement…" end
    return err,item.duration or 0
end

local function visualMedia(mode,url,start,scope)
    local item,err=media(mode,url,start,scope,true)
    if not item then return nil,err end
    if item.error then return nil,item.error end
    if not item.ratio or not item.mat then
        local status=item.provider and (item.playerStep and "Connexion au lecteur…" or "Ouverture de la page du lecteur…")
        return nil,status or "Chargement…"
    end
    return item
end
local function message(value,x,y,w,h,light)
    if x==0 and y==0 then
        draw.SimpleText(S.UI.fit(value,"LP.Lead",w-16),"LP.Lead",w/2,h/2,Color(light,light,light),1,1)
        return
    end
    surface.SetFont("LP.Title")
    local tw,th=surface.GetTextSize(value)
    local scale=math.min(w*.90/math.max(1,tw),h*.46/math.max(1,th))
    local matrix=Matrix()
    matrix:Translate(Vector(x+w/2,y+h/2,0))
    matrix:Scale(Vector(scale,scale,1))
    cam.PushModelMatrix(matrix,true)
    surface.SetTextColor(light,light,light,255)
    surface.SetTextPos(-tw/2,-th/2)
    surface.DrawText(value)
    cam.PopModelMatrix()
end
function S.PaintVisual(mode,value,start,d,x,y,w,h,gain,hue,preview)
    surface.SetDrawColor(0,0,0,255)
    surface.DrawRect(x,y,w,h)
    local light=255*gain
    if mode=="black" then return end
    if mode=="image" or mode=="video" then
        local item,err=visualMedia(mode,value,start,not preview and d or nil)
        if not item then message(err,x,y,w,h,light) return err end
        local r=item.ratio
        local a,b=math.min(w,h*r),math.min(h,w/r)
        local u,v=math.min(1,r)*.5,math.min(1,1/r)*.5
        surface.SetDrawColor(light,light,light,255)
        surface.SetMaterial(item.mat)
        if item.provider then
            surface.DrawTexturedRect(x+(w-a)/2,y+(h-b)/2,a,b)
            return
        end
        surface.DrawTexturedRectUV(x+(w-a)/2,y+(h-b)/2,a,b,.5-u,.5-v,.5+u,.5+v)
        return
    end
    local beat=S.ShowBeat(d,CurTime())
    local bars=mode=="solid" and 1 or mode=="auto" and 24 or 36
    local audio=mode=="auto" and S.Audio[S.Clock(d)]
    for i=0,bars-1 do
        local t=i/bars
        local col=HSVToColor((hue+(bars==1 and 0 or t*155+beat*10))%360,.82,mode=="title" and .38 or 1)
        local height=h
        if mode=="auto" and d:GetReactive() and d:GetScene()~="Fixe" then height=h*S.WallBand(audio,i,bars)
        elseif mode=="wave" or (mode=="auto" and d:GetScene()~="Fixe") then height=h*(.55+.28*math.sin(9*t+beat*1.57)+.14*math.cos(15*t-beat*3.14)) end
        surface.SetDrawColor(col.r*gain,col.g*gain,col.b*gain,255)
        surface.DrawRect(x+t*w,y+h-height,math.ceil(w/bars),height)
    end
    if mode=="title" then message(value,x,y,w,h,light) end
end
local tile={w=40,h=40}
function S.DrawWall(e)
    if e.LPProduct=="projector" then return end
    local mode,value,start=S.VisualState(e)
    if mode=="auto" then return defaultWall(e) end
    if not S.EffectsEnabled() or not S.MotionEnabled() or e:GetMuted() or not S.On(e) or e:GetTrim()==0 then return end
    local d=e:GetDesk()
    if not IsValid(d) or not S.On(d) or d:GetBlackout() or d:GetPower()==0 then return end
    local gain,hue=S.LightWallLevel(e,d,CurTime())
    if gain<=0 then return end
    local eye=EyePos()-e:GetPos()
    local size=S.Product(e).wall or tile
    if eye:Dot(e:GetForward())<=0 or eye:LengthSqr()>(size==tile and 1800 or 4000)^2 then return end
    if (mode=="image" or mode=="video") and remote:GetBool() and not online() and S.OfferInternet
        and not S.VisualError(mode,value) then S.OfferInternet() end
    local a=e:GetAngles()
    a:RotateAroundAxis(a:Up(),90)
    a:RotateAroundAxis(a:Forward(),90)
    local w,h=size.w*5-6,size.h*5-6
    cam.Start3D2D(e:LocalToWorld(Vector(2.32,0,size.h/2)),a,.2)
    S.PaintVisual(mode,value,start,d,-w/2,-h/2,w,h,gain,hue)
    cam.End3D2D()
end
-- Projection sur un pan vertical. Vérifier la surface centrale et les quatre coins
-- à fréquence réduite pour ne pas projeter dans le vide au bord d'un mur.
local function aim(e)
    local pos=e:LocalToWorld(Vector(7,0,6))
    local dir=e:GetForward()
    local tr=util.TraceLine({start=pos,endpos=pos+dir*1000+Vector(0,0,235),filter=e,mask=MASK_SOLID})
    if not tr.Hit or tr.HitSky or tr.StartSolid or tr.HitNormal:Dot(dir)>-.92 or math.abs(tr.HitNormal.z)>.03 then return end
    local normal=tr.HitNormal
    local center=tr.HitPos
    local width=math.min(400,pos:Distance(center)*.68)
    if width<36 then return end
    local a=normal:Angle()
    local right,up=a:Right(),a:Up()
    for i=-1,1,2 do
        for j=-1,1,2 do
            local corner=center+right*(width*.5*i)+up*(width*.28125*j)
            local hit=util.TraceLine({start=corner+normal*3,endpos=corner-normal*3,filter=e,mask=MASK_SOLID})
            if not hit.Hit or hit.HitSky or hit.StartSolid or hit.HitNormal:Dot(normal)<.995 or hit.HitPos:DistToSqr(corner)>1 then return end
        end
    end
    a:RotateAroundAxis(a:Up(),90)
    a:RotateAroundAxis(a:Forward(),90)
    return {pos=center+normal*.42,normal=normal,angle=a,width=width}
end
local function project(d,e,now)
    if e:GetMuted() or e:GetTrim()==0 or not S.On(e) or EyePos():DistToSqr(e:GetPos())>4000^2 then return end
    if now>=(e.lpAimAt or 0) then
        e.lpAimAt=now+.25
        e.lpSurface=aim(e)
    end
    local hit=e.lpSurface
    if not hit or (EyePos()-hit.pos):Dot(hit.normal)<=0 then return end
    local mode,value,start=S.VisualState(e)
    local gain,hue=S.LightWallLevel(e,d,now)
    if gain<=0 then return end
    if (mode=="image" or mode=="video") and remote:GetBool() and not online() and S.OfferInternet
        and not S.VisualError(mode,value) then S.OfferInternet() end
    cam.Start3D2D(hit.pos,hit.angle,hit.width/800)
    S.PaintVisual(mode,value,start,d,-400,-225,800,450,gain,hue)
    cam.End3D2D()
end
hook.Add("PostDrawTranslucentRenderables","LPSono.Projection",function(depth,sky)
    if depth or sky or not S.EffectsEnabled() or not S.MotionEnabled() then return end
    for d,devices in pairs(S.Devices) do
        if IsValid(d) and S.On(d) and not d:GetBlackout() and d:GetPower()>0 then
            for _,e in ipairs(devices) do
                if IsValid(e) and e.LPProduct=="projector" and e:GetDesk()==d then project(d,e,CurTime()) end
            end
        end
    end
end)

