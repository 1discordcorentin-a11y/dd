-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/cl_light_program.lua
local S,U=LP_Sono,LP_Sono.UI
local tracks=S.LightTracks
local drafts=setmetatable({},{__mode="k"})
local colors={}
for i,track in ipairs(tracks) do colors[i]=HSVToColor(track.hue,.47,1) end
local views={10,20,40,80,160}
local projectPath="lp_sonorisation/light_projects.json"
local function widget(parent,class,x,y,w,h)
    local control=vgui.Create(class,parent)
    control:SetPos(x,y)
    control:SetSize(w,h)
    return control
end
local function button(parent,x,y,w,h,title,click,on)
    local control=widget(parent,"DButton",x,y,w,h)
    control:SetText("")
    control.Paint=function(self,a,b) U.button(self,a,b,title,on and on()) end
    control.DoClick=click
    return control
end
local function label(parent,x,y,w,title)
    local control=widget(parent,"DLabel",x,y,w,20)
    control:SetFont("LP.Note")
    control:SetTextColor(U.soft)
    control:SetText(title)
    return control
end
local function combo(parent,x,y,w,options,callback)
    local control=widget(parent,"DComboBox",x,y,w,28)
    U.input(control,true)
    control:SetSortItems(false)
    for i,option in ipairs(options) do control:AddChoice(option,i) end
    control.OnSelect=function(_,_,_,i) callback(i) end
    return control
end
local function formatTime(t)
    local ticks=math.max(0,math.Round(t*10))
    return string.format("%02d:%02d.%d",math.floor(ticks/600),math.floor(ticks/10)%60,ticks%10)
end
local function near(d)
    local eye=EyePos()
    return IsValid(d) and d.LPKind=="desk" and eye:DistToSqr(d:NearestPoint(eye))<175^2
end

function S.OpenLightProgram(d)
    if not near(d) then
        local target=LocalPlayer():GetEyeTrace().Entity
        d=near(target) and target or S.LastDesk
    end
    if not near(d) then
        notification.AddLegacy("Approchez-vous d’une régie DJ ou DMX et visez-la.",NOTIFY_HINT,5)
        return
    end
    if IsValid(S.Frame) then S.Frame:Remove() end
    local w,screenHeight=math.min(1160,ScrW()-12),math.min(724,ScrH()-12)
    local h=math.max(668,screenHeight)
    local f=vgui.Create("DFrame")
    S.Frame,S.LastDesk=f,d
    f:SetSize(w,screenHeight) f:Center() f:SetTitle("") f:ShowCloseButton(false) f:MakePopup()
    local body=f
    if h>screenHeight then
        local scrollPanel=widget(f,"DScrollPanel",0,0,w,screenHeight)
        U.scroll(scrollPanel)
        w=w-12
        body=widget(scrollPanel,"DPanel",0,0,w,h)
    end
    local clock=S.Clock(d)
    local draft=drafts[d]
    if not draft then
        local defaultMode=clock.LPProduct~="dmx" and clock:GetSource()~="" and not clock:GetLive() and 2 or 1
        draft={base=d:GetLightPlan(),revision=d:GetLightRevision(),mode=defaultMode}
        draft.clips=S.ParseLightPlan(draft.base) or {}
        drafts[d]=draft
    end
    local selected,drag,status,selectedTrack=nil,nil,"",1
    local cursor,scroll,zoom=0,0,2
    local snap=true
    local function send(op,write)
        if not near(d) then return end
        net.Start("lp_sono_action")
        net.WriteEntity(d) net.WriteString(op)
        if write then write() end
        net.SendToServer()
    end
    local function submit(op)
        local raw=S.EncodeLightPlan(draft.clips)
        if d:GetLightRevision()~=draft.revision then
            status="Une autre version est sur la régie. Cliquez sur Recharger."
            return
        end
        send(op,function() net.WriteUInt(draft.revision,16) net.WriteUInt(draft.mode,2) net.WriteString(raw) end)
        draft.pending=raw
    end
    local function visibleTime()
        return S.LightPosition(d,CurTime()) or cursor/10
    end
    local function edit(c,at,len)
        local candidate={track=c.track,at=at,len=len}
        if not S.LightClipFits(draft.clips,candidate,c) then
            status="Laissez assez de place entre les blocs d’une même piste."
            return false
        end
        c.at,c.len=at,len
        status=""
        return true
    end
    local function add(track,at)
        if #draft.clips>=S.LightClipLimit then status="44 blocs maximum par programme." return end
        local stageFX=S.StageFX[tracks[track].kind]
        local len=stageFX and math.Round(stageFX.duration*10) or (track>=5 and 20 or 40)
        local nextAt=S.LightTimeLimit
        for _,c in ipairs(draft.clips) do
            if c.track==track and c.at>=at then nextAt=math.min(nextAt,c.at) end
        end
        local c={track=track,at=at,len=math.min(len,nextAt-at),level=track==5 and 45 or 75,
            hue=stageFX and 360 or tracks[track].hue,motion=1}
        if not S.LightClipFits(draft.clips,c) then status="Placez le curseur dans une zone libre de cette piste." return end
        draft.clips[#draft.clips+1]=c
        selected,selectedTrack,cursor,status=c,track,at,""
    end
    local function removeClip()
        for i,c in ipairs(draft.clips) do
            if c==selected then table.remove(draft.clips,i) break end
        end
        selected=nil
    end
    local function beatGrid()
        local source=S.Clock(d)
        if draft.mode>1 and source.LPProduct~="dmx" then
            local url=draft.mode==2 and source:GetSource() or source:GetSourceB()
            local bpm,offset=S.Grid(url)
            if bpm then return 60/bpm,offset or 0 end
        end
        return 60/d:GetBPM(),0
    end
    local function quantize(ticks)
        if not snap then return math.Clamp(math.Round(ticks),0,S.LightTimeLimit-2) end
        local beat,offset=beatGrid()
        local snapped=offset+math.Round((ticks/10-offset)/beat)*beat
        return math.Clamp(math.Round(snapped*10),0,S.LightTimeLimit-2)
    end

    local live=function() return d:GetLightMode()>0 end
    body.Paint=function(_,a,b)
        U.shell(a,b)
        U.header("Ingénieur lumière",S.Product(d).ref,a,295)
        local message=status
        if message=="" then
            if d:GetBlackout() then message="Noir total"
            elseif not S.On(d) then message="Régie hors tension"
            elseif live() then
                local _,moving=S.LightPosition(d,CurTime())
                message=(moving and "En salle  •  " or "Platine en pause  •  ")..formatTime(visibleTime())
            elseif #draft.clips==0 then message="Partez d’un modèle ou cliquez sur une piste pour ajouter un effet."
            else message="Cliquez sur la règle pour déplacer l’aperçu." end
        end
        draw.SimpleText(U.fit(message,"LP.Note",a-34),"LP.Note",18,60,U.soft)
    end
    button(body,w-296,14,132,34,"Appareils",function() S.OpenDeskPanel(d,3) end)
    button(body,w-156,14,102,34,"Noir total",function() send("black") end,function() return d:GetBlackout() end)
    button(body,w-47,14,32,34,"×",function() f:Close() end)

    local laneLabel,ruler,laneH=106,32,22
    local timelineHeight,footer=ruler+#tracks*laneH+8,42
    local timelineTop=h-timelineHeight-footer-9
    local side=math.floor(math.Clamp(w*.40,260,440))
    local stageW=w-side-37
    local stageH=timelineTop-126
    local mode=combo(body,17,85,130,{"Sans musique","Suivre platine A","Suivre platine B"},function(i) draft.mode=i end)
    mode:SetTooltip("Source utilisée pour cadencer le programme.")
    mode:ChooseOptionID(draft.mode)
    local go=button(body,154,85,89,28,"Diffuser",function() submit("lightGo") end,function() return not live() end)
    local stop=button(body,249,85,77,28,"Arrêter",function() send("lightStop") end)
    local save=button(body,332,85,107,28,"Enregistrer",function() submit("lightSave") end)
    local reload=button(body,445,85,94,28,"Recharger",function()
        draft.base,draft.revision=d:GetLightPlan(),d:GetLightRevision()
        draft.clips=S.ParseLightPlan(draft.base) or {}
        selected,drag,status=nil,nil,"Version de la régie chargée."
    end)
    if w<567 then reload:SetPos(w-112,54) end

    local map=widget(body,"DPanel",17,119,stageW,stageH)
    local layout,nextLayout={},0
    map.Paint=function(_,a,b)
        draw.RoundedBox(8,0,0,a,b,U.panel)
        draw.SimpleText(live() and "En salle" or "Aperçu de la scène", "LP.Button",12,8,U.white)
        draw.SimpleText(formatTime(visibleTime()),"LP.Tag",a-12,9,U.primary,TEXT_ALIGN_RIGHT)
        if #layout==0 then
            draw.SimpleText("Reliez vos appareils à cette régie.","LP.Note",a/2,b/2,U.soft,1,1)
            return
        end
        local active,position={},visibleTime()
        local dims={}
        for _,c in ipairs(draft.clips) do
            dims[c.track]=true
            if position*10>=c.at and position*10<c.at+c.len then active[c.track]=c end
        end
        surface.SetDrawColor(U.rail)
        surface.DrawLine(a/2,36,a/2,b-13)
        surface.DrawLine(14,(b+28)/2,a-14,(b+28)/2)
        for _,node in ipairs(layout) do
            local e,i=node.entity,node.track
            if IsValid(e) then
                local cue,controlled=active[i],dims[i]
                if live() then cue,controlled=S.LightCue(d,e.LPKind,CurTime()) end
                local level=controlled and (cue and S.LightCueLevel(cue,position) or 0) or 36
                if not S.On(e) or e:GetMuted() or d:GetBlackout() or not S.On(d) then level=0 end
                level=level*e:GetTrim()*d:GetPower()/10000
                local x,y=19+node.x*(a-38),40+node.y*math.max(1,b-57)
                local tint=cue and cue.hue<360 and HSVToColor(cue.hue,.55,1) or colors[i]
                draw.RoundedBox(5,x-8,y-7,16,14,level>0 and Color(tint.r,tint.g,tint.b,85+level*1.7) or U.rail)
            end
        end
    end

    local right=widget(body,"DPanel",w-side-17,119,side,stageH)
    right.Paint=function(_,a,b) draw.RoundedBox(8,0,0,a,b,U.panel) end
    local direct=widget(right,"DPanel",0,32,side,stageH-32)
    local inspector=widget(right,"DPanel",0,32,side,stageH-32)
    direct.Paint,inspector.Paint=nil,nil
    local showInspector=false
    button(right,7,5,(side-20)/2,24,"En direct",function() showInspector=false end,function() return not showInspector end)
    button(right,side/2+3,5,(side-20)/2,24,"Modifier le bloc",function() showInspector=true end,function() return showInspector end)
    local function fader(key,value) send("fader",function() net.WriteString(key) net.WriteUInt(value,12) end) end
    local liveScene=combo(direct,8,7,math.floor(side*.48),S.Scenes,function(i)
        send("scene",function() net.WriteUInt(i,3) end)
    end)
    button(direct,math.floor(side*.5),7,math.floor(side*.48)-1,28,"Suivre la musique",function() send("react") end,function() return d:GetReactive() end)
    local trackNames={}
    for i,track in ipairs(tracks) do trackNames[i]=track.name end
    local liveTrack=1
    combo(direct,8,43,math.floor(side*.48),trackNames,function(i) liveTrack=i end):ChooseOptionID(1)
    combo(direct,math.floor(side*.5),43,math.floor(side*.48)-1,{"Niveau 0 %","Niveau 25 %","Niveau 50 %","Niveau 75 %","Niveau 100 %"},function(i)
        send("lightDirect",function() net.WriteUInt(liveTrack,4) net.WriteUInt((i-1)*25,7) end)
    end):SetValue("Niveau du groupe")
    button(direct,8,79,math.floor(side*.48),28,"Fumée · 2 s",function() send("burst") end)
    combo(direct,math.floor(side*.5),79,math.floor(side*.48)-1,{"Puissance 0 %","Puissance 25 %","Puissance 50 %","Puissance 75 %","Puissance 100 %"},function(i)
        fader("Power",(i-1)*25)
    end):SetValue("Puissance générale")
    local tempo=widget(direct,"DNumberWang",8,115,math.floor(side*.23),24)
    if tempo.DrawTextEntryText then U.input(tempo) end
    tempo:SetMinMax(50,200) tempo:SetDecimals(0) tempo:SetValue(d:GetBPM())
    tempo:SetTooltip("Tempo manuel. La grille du morceau est prioritaire pour une platine.")
    button(direct,math.floor(side*.25),115,math.floor(side*.23),24,"BPM",function()
        local bpm=math.Clamp(math.Round(tonumber(tempo:GetValue()) or d:GetBPM()),50,200)
        fader("BPM",bpm)
        send("beat")
    end)
    combo(direct,math.floor(side*.5),113,math.floor(side*.48)-1,{"Fumée 0 %","Fumée 25 %","Fumée 50 %","Fumée 75 %","Fumée 100 %"},function(i)
        fader("Fog",(i-1)*25)
    end):SetValue("Fumée continue")
    local liveFX={}
    local effectWidth=(side-30)/3
    for i,track in ipairs(tracks) do
        if S.StageFX[track.kind] then
            local index=i
            local buttonControl=button(direct,8+(i-8)*(effectWidth+7),144,effectWidth,25,track.name,function()
                send("stageFX",function() net.WriteUInt(index,4) end)
            end)
            buttonControl:SetTooltip("Déclencher les appareils reliés à cette régie.")
            buttonControl:SetEnabled(false)
            liveFX[track.kind]=buttonControl
        end
    end
    local liveInfo=label(direct,8,174,side-16,"")

    local blockTitle=label(inspector,8,2,side-16,"")
    local inputs,inputLabels,syncInputs={},{},false
    local function number(x,y,width,title,min,max,decimals,apply)
        local titleLabel=label(inspector,x,y,width-48,title)
        local input=widget(inspector,"DNumberWang",x+width-49,y,49,22)
        input:SetMinMax(min,max) input:SetDecimals(decimals)
        input:SetInterval(decimals==1 and .1 or 1)
        inputs[#inputs+1]=input
        inputLabels[input]=titleLabel
        input.OnEnter=function(self) if selected then apply(tonumber(self:GetValue()) or 0) end end
        input.OnLoseFocus=input.OnEnter
        input.OnValueChanged=function(self,value)
            if selected and not syncInputs and not self:HasFocus() then apply(value) end
        end
        return input
    end
    local col=math.floor((side-24)/2)
    local at=number(8,27,col,"Départ (s)",0,900,1,function(v) edit(selected,math.Round(v*10),selected.len) end)
    local length=number(16+col,27,col,"Durée (s)",.2,900,1,function(v) edit(selected,selected.at,math.Round(v*10)) end)
    local level=number(8,54,col,"Débit / niv.",0,100,0,function(v) selected.level=math.Clamp(math.Round(v),0,100) end)
    local hue=number(16+col,54,col,"Teinte °",0,360,0,function(v) selected.hue=math.Clamp(math.Round(v),0,360) end)
    hue:SetTooltip("360 utilise la couleur de la régie. Les flashs et la fumée restent blancs.")
    local motion=combo(inspector,8,82,col,S.LightMotions,function(i) if selected and selected.track<5 then selected.motion=i end end)
    local remove=button(inspector,16+col,82,col,28,"Supprimer",removeClip)
    local fade=button(inspector,8,116,col,24,"Fondu",function() if selected then selected.fade=not selected.fade end end,
        function() return selected and selected.fade end)
    local swatches={}
    for i,value in ipairs({0,43,123,195,265,330}) do
        local hueValue=value
        local b=widget(inspector,"DButton",16+col+(i-1)*col/6,116,col/6-2,24)
        b:SetText("")
        b.Paint=function(self,a,c)
            draw.RoundedBox(4,0,2,a,c-4,HSVToColor(hueValue,.65,1))
            if self:IsHovered() or selected and selected.hue==hueValue then
                surface.SetDrawColor(U.white) surface.DrawOutlinedRect(0,2,a,c-4,2)
            end
        end
        b.DoClick=function() if selected then selected.hue=hueValue end end
        swatches[i]=b
    end

    local timeline=widget(body,"DPanel",17,timelineTop,w-34,timelineHeight)
    timeline:SetMouseInputEnabled(true)
    local function scale()
        return (timeline:GetWide()-laneLabel-12)/(views[zoom]*10)
    end
    local function clipAt(track,ticks)
        for _,c in ipairs(draft.clips) do
            if c.track==track and ticks>=c.at and ticks<c.at+c.len then return c end
        end
    end
    timeline.Paint=function(_,a,b)
        draw.RoundedBox(8,0,0,a,b,U.panel)
        local step=views[zoom]<=20 and 20 or views[zoom]*2
        local px=scale()
        for i,track in ipairs(tracks) do
            local y=ruler+(i-1)*laneH
            draw.RoundedBox(3,5,y,a-10,laneH-2,i==selectedTrack and U.focus or U.bg)
            draw.SimpleText(track.name,"LP.Tag",13,y+11,colors[i],0,1)
        end
        if snap then
            local beat,offset=beatGrid()
            if beat*10*px>=6 then
                local first=math.ceil((scroll/10-offset)/beat)
                local last=math.floor(((scroll+views[zoom]*10)/10-offset)/beat)
                for n=first,last do
                    local x=laneLabel+((offset+n*beat)*10-scroll)*px
                    surface.SetDrawColor(127,162,200,n%4==0 and 74 or 30)
                    surface.DrawLine(x,28,x,b-7)
                end
            end
        end
        for t=math.ceil(scroll/step)*step,scroll+views[zoom]*10,step do
            local x=laneLabel+(t-scroll)*px
            if x<a-50 then draw.SimpleText(formatTime(t/10),"LP.Tag",x,8,U.soft) end
            surface.SetDrawColor(U.rail)
            surface.DrawLine(x,28,x,b-7)
        end
        for _,c in ipairs(draft.clips) do
            local left=math.max(laneLabel,laneLabel+(c.at-scroll)*px)
            local rightEdge=math.min(a-8,laneLabel+(c.at+c.len-scroll)*px)
            local y=ruler+(c.track-1)*laneH+2
            if rightEdge>left then
                draw.RoundedBox(4,left,y,rightEdge-left,laneH-6,c==selected and U.primary or colors[c.track])
                if rightEdge-left>35 then
                    draw.SimpleText(U.fit(tracks[c.track].name,"LP.Tag",rightEdge-left-10),"LP.Tag",left+4,y+2,U.bg)
                end
                if c==selected then draw.RoundedBox(0,rightEdge-3,y+3,2,laneH-12,U.bg) end
            end
        end
        local x=laneLabel+(visibleTime()*10-scroll)*px
        if x>=laneLabel and x<=a-8 then
            surface.SetDrawColor(U.white)
            surface.DrawLine(x,4,x,b-7)
        end
    end
    timeline.OnMousePressed=function(self,key)
        local x,y=self:CursorPos()
        local track=math.floor((y-ruler)/laneH)+1
        local ticks=scroll+(x-laneLabel)/scale()
        if x<laneLabel then
            if tracks[track] then selectedTrack=track end
            return
        end
        if key~=MOUSE_LEFT then return end
        if y<ruler then cursor=quantize(ticks) return end
        if not tracks[track] then return end
        local c=clipAt(track,ticks)
        if not c then add(track,quantize(ticks)) showInspector=true return end
        selected,selectedTrack,cursor,showInspector=c,track,c.at,true
        local tail=(c.at+c.len-ticks)*scale()
        drag={c=c,x=x,at=c.at,len=c.len,resize=tail<7 and c.len*scale()>12}
        self:MouseCapture(true)
    end
    timeline.OnCursorMoved=function(_,x)
        if not drag or math.abs(x-drag.x)<3 then return end
        local delta=(x-drag.x)/scale()
        if drag.resize then edit(drag.c,drag.at,quantize(drag.at+drag.len+delta)-drag.at)
        elseif edit(drag.c,quantize(drag.at+delta),drag.len) then cursor=drag.c.at end
    end
    timeline.OnMouseReleased=function(self) drag=nil self:MouseCapture(false) end
    local bottom=h-39
    button(body,17,bottom,104,28,"+ Ajouter",function() add(selectedTrack,cursor) showInspector=true end)
    button(body,127,bottom,96,28,"Grille BPM",function() snap=not snap end,function() return snap end)
    button(body,229,bottom,33,28,"‹",function() scroll=math.max(0,scroll-views[zoom]*5) end)
    button(body,267,bottom,33,28,"›",function() scroll=math.min(S.LightTimeLimit-views[zoom]*10,scroll+views[zoom]*5) end)
    local zoomSelect=combo(body,307,bottom,87,{"10 s","20 s","40 s","80 s","160 s"},function(i)
        zoom=i
        scroll=math.Clamp(cursor-math.floor(views[i]*2),0,S.LightTimeLimit-views[i]*10)
    end)
    zoomSelect:ChooseOptionID(zoom)
    local function replaceDraft(clips,transport,message,after)
        local function apply()
            if not IsValid(f) then return end
            draft.clips=clips
            mode:ChooseOptionID(transport)
            selected,drag,scroll,cursor,status=nil,nil,0,0,message
            if after then after() end
        end
        if #draft.clips==0 or S.EncodeLightPlan(draft.clips)==draft.base then apply()
        else U.confirm("Remplacer le brouillon de la chronologie ?","Programme lumière","Remplacer",apply,"Annuler") end
    end
    local templateDialog
    local function templateMenu()
        if IsValid(templateDialog) then templateDialog:Remove() end
        local dw=math.min(754,ScrW()-20)
        local columns=dw>=600 and 3 or 2
        local rows=math.ceil(#S.LightTemplates/columns)
        local cardH=math.min(104,math.floor((ScrH()-20-196)/rows))
        local dh=196+rows*cardH
        local dialog=vgui.Create("DFrame")
        templateDialog=dialog
        dialog:SetSize(dw,dh) dialog:Center() dialog:SetTitle("") dialog:ShowCloseButton(false) dialog:MakePopup()
        local dialogThink=dialog.Think
        dialog.Think=function(self)
            if not IsValid(f) then self:Close() return end
            if dialogThink then dialogThink(self) end
        end
        local selectedTemplate=1
        local palette,gain,length=nil,1,1
        local linked={}
        for _,e in ipairs(S.Devices[d] or {}) do
            if IsValid(e) and e:GetDesk()==d then
                local track=S.LightTrackByKind[e.LPKind]
                if track then linked[track]=true end
            end
        end
        local onlyLinked=next(linked)~=nil
        local cardsW=(dw-32-(columns-1)*8)/columns
        local previews={}
        local help=label(dialog,16,dh-68,dw-36,"")
        local use
        local function refresh()
            for i,template in ipairs(S.LightTemplates) do
                local clips,seconds=S.BuildLightTemplate(template,palette,gain,length,onlyLinked and linked or nil)
                previews[i]={clips=clips,seconds=seconds}
            end
            local chosen=previews[selectedTemplate]
            use:SetEnabled(#chosen.clips>0)
            help:SetText(#chosen.clips==0 and "Reliez un appareil compatible ou décochez Matériel relié seulement."
                or #chosen.clips.." blocs • "..formatTime(chosen.seconds).." • Vous pourrez modifier chaque bloc.")
        end
        dialog.Paint=function(_,a,b)
            U.shell(a,b)
            U.header("Modèles lumière","Couleurs, intensité et durée personnalisables",a)
        end
        button(dialog,dw-48,14,32,32,"×",function() dialog:Close() end)
        local controlW=(dw-48)/3
        combo(dialog,16,63,controlW,{"Couleurs du modèle","Ambre","Bleu","Violet","Rose","Vert"},function(i)
            palette=({[2]=42,[3]=210,[4]=270,[5]=335,[6]=135})[i] refresh()
        end):SetValue("Couleurs du modèle")
        combo(dialog,24+controlW,63,controlW,{"Intensité douce","Intensité normale","Intensité forte"},function(i)
            gain=({.65,1,1.25})[i] refresh()
        end):SetValue("Intensité normale")
        combo(dialog,32+controlW*2,63,controlW,{"Durée courte × 0,5","Durée normale","Durée longue × 2"},function(i)
            length=({.5,1,2})[i] refresh()
        end):SetValue("Durée normale")
        local equipment=widget(dialog,"DCheckBoxLabel",16,99,dw-32,22)
        equipment:SetText("Matériel relié seulement") equipment:SetValue(onlyLinked and 1 or 0)
        equipment.OnChange=function(_,value) onlyLinked=value refresh() end
        for i,template in ipairs(S.LightTemplates) do
            local index=i
            local card=widget(dialog,"DButton",16+((i-1)%columns)*(cardsW+8),128+math.floor((i-1)/columns)*cardH,cardsW,cardH-8)
            card:SetText("") card:SetTooltip(template.note)
            card.DoClick=function() selectedTemplate=index refresh() end
            card.Paint=function(self,a,b)
                U.tile(self,a,b,selectedTemplate==index)
                draw.SimpleText(U.fit(template.name,"LP.Button",a-20),"LP.Button",10,7,U.white)
                draw.SimpleText(template.level,"LP.Tag",10,29,U.primary)
                if b>=87 then draw.SimpleText(U.fit(template.note,"LP.Note",a-20),"LP.Note",10,49,U.soft) end
                local info=previews[index]
                if info.seconds>0 then
                    for _,c in ipairs(info.clips) do
                        local scale=(a-20)/(info.seconds*10)
                        local tint=c.hue<360 and HSVToColor(c.hue,.52,1) or colors[c.track]
                        draw.RoundedBox(1,10+c.at*scale,b-24+(c.track-1)*21/(#tracks-1),c.len*scale,2,tint)
                    end
                end
            end
        end
        use=button(dialog,16,dh-39,dw-32,30,"Utiliser ce modèle",function()
            local model=S.LightTemplates[selectedTemplate]
            local info=previews[selectedTemplate]
            if #info.clips==0 then return end
            dialog:Close()
            replaceDraft(info.clips,1,model.name.." prêt. Cliquez sur Lancer ou modifiez les blocs.",function()
                for i,span in ipairs(views) do
                    if info.seconds<=span or i==#views then zoomSelect:ChooseOptionID(i) break end
                end
                showInspector=false
            end)
        end,function() return true end)
        refresh()
    end
    local function projectMenu()
        local projects=util.JSONToTable(file.Read(projectPath,"DATA") or "{}")
        if type(projects)~="table" then projects={} end
        local names={}
        for name,project in pairs(projects) do
            if type(name)=="string" and type(project)=="table" and S.ParseLightPlan(project.plan) then names[#names+1]=name end
        end
        table.sort(names)
        local menu=U.menu()
        menu:AddOption("Nouveau programme",function() replaceDraft({},1,"Chronologie vide.") end)
        menu:AddOption("Parcourir les modèles",templateMenu)
        menu:AddOption("Enregistrer une copie…",function()
            if #draft.clips==0 then status="Ajoutez un bloc avant d’enregistrer une copie." return end
            local raw,transport=S.EncodeLightPlan(draft.clips),draft.mode
            U.prompt("Programme lumière","Nom de la copie","",function(input)
                local name=string.Trim(input)
                if name=="" or #name>48 then status="Choisissez un nom plus court." return end
                local function write()
                    projects[name]={plan=raw,mode=transport}
                    local json=util.TableToJSON(projects,true)
                    if not json then return end
                    file.CreateDir("lp_sonorisation")
                    file.Write(projectPath,json)
                    status=file.Read(projectPath,"DATA")==json and "Copie enregistrée sur cet ordinateur." or "Impossible d’enregistrer la copie."
                end
                if projects[name] then U.confirm("Remplacer la copie « "..name.." » ?","Programme lumière","Remplacer",write,"Annuler")
                else write() end
            end)
        end)
        if #names>0 then menu:AddSpacer() end
        for _,name in ipairs(names) do
            local project=projects[name]
            local caption=name
            menu:AddOption(caption,function()
                local transport=math.Clamp(math.floor(tonumber(project.mode) or 1),1,3)
                replaceDraft(S.ParseLightPlan(project.plan),transport,"Copie chargée • "..caption)
            end)
        end
        menu:Open()
    end
    if w>=570 then
        local programW=w>=680 and 116 or 88
        button(body,401,bottom,programW,28,"Programmes",projectMenu)
        local modelX=math.max(409+programW,w-155)
        button(body,modelX,bottom,w-modelX-17,28,"Modèles lumière",templateMenu,function() return #draft.clips==0 end)
    else button(body,w-133,bottom,116,28,"Programmes",projectMenu) end

    local baseThink=f.Think
    f.Think=function(self)
        if baseThink then baseThink(self) end
        if not near(d) then self:Close() return end
        if draft.pending~=nil and draft.pending==d:GetLightPlan() then
            draft.base,draft.revision,draft.pending=d:GetLightPlan(),d:GetLightRevision(),nil
        end
        local changed=draft.revision~=d:GetLightRevision()
        local running=live()
        local dirty=S.EncodeLightPlan(draft.clips)~=draft.base
        save:SetEnabled(not changed and not running and dirty)
        go:SetEnabled(not changed and not running and #draft.clips>0 and S.On(d) and not d:GetBlackout())
        stop:SetEnabled(running)
        reload:SetEnabled(changed or dirty)
        direct:SetVisible(not showInspector)
        inspector:SetVisible(showInspector)
        blockTitle:SetText(selected and tracks[selected.track].name or "Sélectionnez un bloc sur la chronologie.")
        for _,input in ipairs(inputs) do
            input:SetVisible(selected~=nil)
            inputLabels[input]:SetVisible(selected~=nil)
        end
        motion:SetVisible(selected~=nil and selected.track<5)
        remove:SetVisible(selected~=nil)
        fade:SetVisible(selected~=nil)
        local showColors=selected~=nil and selected.track~=5 and selected.track~=6
            and tracks[selected.track].kind~="flame" and tracks[selected.track].kind~="sparks"
        hue:SetVisible(showColors)
        inputLabels[hue]:SetVisible(showColors)
        for _,b in ipairs(swatches) do b:SetVisible(showColors) end
        if selected then
            syncInputs=true
            if not at:HasFocus() then at:SetValue(selected.at/10) end
            if not length:HasFocus() then length:SetValue(selected.len/10) end
            if not level:HasFocus() then level:SetValue(selected.level) end
            if not hue:HasFocus() then hue:SetValue(selected.hue) end
            motion:SetValue(S.LightMotions[selected.motion])
            syncInputs=false
        end
        liveScene:SetValue(d:GetScene())
        if running then
            local t=visibleTime()*10
            if t<scroll or t>scroll+views[zoom]*10 then scroll=math.Clamp(math.floor(t/10)*10,0,S.LightTimeLimit-views[zoom]*10) end
        end
        if RealTime()<nextLayout then return end
        nextLayout=RealTime()+.4
        layout={}
        local readyFX={}
        local minX,maxX,minY,maxY=math.huge,-math.huge,math.huge,-math.huge
        for _,e in ipairs(S.Devices[d] or {}) do
            local track=IsValid(e) and S.LightTrackByKind[e.LPKind]
            if track and e:GetDesk()==d then
                if liveFX[e.LPKind] and S.StageFXReady(e,d) then readyFX[e.LPKind]=true end
                local p=e:GetPos()
                layout[#layout+1]={entity=e,track=track,x=p.y,y=p.x}
                minX,maxX=math.min(minX,p.y),math.max(maxX,p.y)
                minY,maxY=math.min(minY,p.x),math.max(maxY,p.x)
            end
        end
        for kind,b in pairs(liveFX) do b:SetEnabled(readyFX[kind]==true) end
        for _,node in ipairs(layout) do
            node.x=.5+(node.x-(minX+maxX)/2)/math.max(40,maxX-minX)
            node.y=.5+(node.y-(minY+maxY)/2)/math.max(40,maxY-minY)
        end
        liveInfo:SetText(#layout.." appareil(s) relié(s)  •  "..d:GetPower().." %  •  "..math.Round(d:GetBPM()).." BPM")
    end
end

