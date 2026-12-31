-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/panel.lua
local S = LP_Sono
local U=S.UI
local ink,card,text=U.bg,U.panel,U.white
local mint,purple,red=U.primary,U.action,U.stop
local amber,rail,muted=U.gold,U.rail,U.soft
local cyan=U.blue
local boostRail,overload=Color(106,51,60),Color(255,98,110)
local consoleFace,consoleEdge,consoleInset=Color(21,27,36),Color(49,60,74),Color(9,13,20)
local capFace,capTop=Color(173,187,203),Color(225,234,244)
local platterRim,platterFace,platterGroove=Color(49,58,69),Color(15,21,29),Color(32,41,52)
local function disc(x,y,r)
    local points={}
    for i=0,39 do
        local angle=i*math.pi/20
        points[#points+1]={x=x+math.cos(angle)*r,y=y+math.sin(angle)*r}
    end
    return points
end
local function consolePanel(_,w,h)
    draw.RoundedBox(9,0,0,w,h,consoleEdge)
    draw.RoundedBox(8,1,1,w-2,h-2,consoleFace)
end
local function widget(parent,class,x,y,w,h)
    local p = vgui.Create(class,parent)
    p:SetPos(x,y)
    p:SetSize(w,h)
    if class=="DComboBox" or class=="DTextEntry" then
        U.input(p,class=="DComboBox")
    elseif class=="DListView" then
        p:SetHeaderHeight(26)
        p:SetDataHeight(23)
        p.Paint=function(_,width,height) draw.RoundedBox(4,0,0,width,height,ink) end
        local addColumn,addLine=p.AddColumn,p.AddLine
        p.AddColumn=function(self,...)
            local c=addColumn(self,...)
            if IsValid(c.Header) then
                c.Header:SetFont("LP.Tag")
                c.Header:SetTextColor(text)
                c.Header.Paint=function(_,width,height) draw.RoundedBox(0,0,0,width,height,rail) end
            end
            return c
        end
        p.AddLine=function(self,...)
            local line=addLine(self,...)
            for _,cell in ipairs(line.Columns) do cell:SetFont("LP.Note") cell:SetTextColor(text) end
            line.Paint=function(row,width,height)
                if row:IsLineSelected() or row:IsHovered() then
                    draw.RoundedBox(3,0,0,width,height,row:IsLineSelected() and purple or rail)
                end
            end
            return line
        end
    end
    return p
end
local function label(parent,x,y,str,col)
    local l = widget(parent,"DLabel",x,y,math.max(1,parent:GetWide()-x-16),22)
    l:SetFont(col==mint and "LP.Button" or "LP.Note")
    l:SetTextColor(col or text)
    l:SetText(str)
    return l
end
local function button(parent,x,y,w,title,col,action)
    local b = widget(parent,"DButton",x,y,w,34)
    b:SetText(title)
    b:SetTextColor(col==red and U.danger or text)
    b:SetFont("LP.Tag")
    b.lpCaption=title
    b.Paint = function(self,width,height)
        local active=self.selected
        draw.RoundedBox(5,0,0,width,height,self:IsEnabled() and (active and U.focus or col) or ink)
        if active then draw.RoundedBox(1,6,height-3,width-12,3,mint) end
        if self:IsHovered() and self:IsEnabled() then
            draw.RoundedBox(5,0,0,width,height,self:IsDown() and U.down or U.hover)
        end
    end
    b.Think=function(self)
        local on=self:IsEnabled()
        if self.lpEnabled~=on then
            self.lpEnabled=on
            self:SetTextColor(not on and muted or self.selected and mint or col==red and U.danger or (col==mint or self.lpDarkText) and ink or text)
        end
    end
    b.DoClick = action
    return b
end
local function radioInput(url,live)
    url.OnChange=function(self)
        local value=S.RadioURL(string.Trim(self:GetValue()))
        if S.IsFunRadio(value) then
            if value~=self:GetValue() then self:SetText(value) end
            live:SetValue(1)
        end
    end
end
local function check(p,x,y,str,on)
    local b = widget(p,"DCheckBoxLabel",x,y,300,22)
    b:SetText(str)
    b:SetValue(on and 1 or 0)
    b:SizeToContents()
    return b
end

local musicLink,musicProvider,musicUntil,linkButton
local function requestAudioFolders()
    net.Start("lp_sono_audio_folders")
    net.SendToServer()
end
net.Receive("lp_sono_audio_folders",function()
    local folders={}
    local count=net.ReadUInt(7)
    if count>S.AudioFolderLimit then return end
    for i=1,count do
        local folder=net.ReadString()
        if S.AudioFolder("https://"..folder.."a.mp3")==folder then folders[folder]=true end
    end
    S.ApprovedAudioFolders=folders
end)
hook.Add("InitPostEntity","LPSonoAudioFolders",requestAudioFolders)
hook.Add("OnReloaded","LPSonoAudioFolders",requestAudioFolders)

concommand.Add("lp_sono_audio_manage",function()
    if not S.Staff(LocalPlayer(),"audio") then return end
    local folders={}
    for folder in pairs(S.ApprovedAudioFolders) do folders[#folders+1]=folder end
    if #folders==0 then return notification.AddLegacy("Aucun dossier ajouté depuis les platines.",NOTIFY_HINT,4) end
    table.sort(folders)
    local menu=U.menu()
    for _,folder in ipairs(folders) do
        local entry=folder
        local option=menu:AddOption(U.fit(entry,"LP.Button",380),function()
            U.confirm("Retirer l’autorisation pour https://"..entry.." ?","Dossiers audio","Retirer",function()
                RunConsoleCommand("lp_sono_audio_revoke",entry)
            end,"Annuler")
        end)
        option:SetTooltip("Retirer https://"..entry)
    end
    menu:Open()
end)

local function latestMusicLink()
    if not musicLink or RealTime()>=musicUntil then
        return notification.AddLegacy("Aucun lien musical récent à ouvrir.",NOTIFY_HINT,4)
    end
    gui.OpenURL(musicLink)
end
concommand.Add("lp_sono_lien",latestMusicLink)
net.Receive("lp_sono_music_link",function()
    local provider,page=S.MusicPage(net.ReadString())
    if not provider then return end
    musicLink,musicProvider,musicUntil=page,provider,RealTime()+120
    if IsValid(linkButton) then linkButton:SetText("Ouvrir le lien "..provider) end
    notification.AddLegacy(provider.." partagé à proximité. C pour ouvrir le lien.",NOTIFY_HINT,6)
end)
hook.Add("OnContextMenuOpen","LPSonoMusicLink",function()
    if not musicLink or RealTime()>=musicUntil or not IsValid(g_ContextMenu) then return end
    if IsValid(linkButton) then linkButton:Remove() end
    local caption="Ouvrir le lien "..musicProvider
    linkButton=button(g_ContextMenu,24,math.max(24,ScrH()-108),235,38,caption,purple,latestMusicLink)
    linkButton:MoveToFront()
end)
hook.Add("OnContextMenuClose","LPSonoMusicLink",function()
    if IsValid(linkButton) then linkButton:Remove() end
end)

function S.OpenDeskPanel(d,page)
    if not IsValid(d) or d.LPKind~="desk" then return end
    if IsValid(S.Frame) then S.Frame:Remove() end
    local dmx=d.LPProduct=="dmx"
    local f = vgui.Create("DFrame")
    S.Frame = f
    S.OpenDesk=d
    S.LastDesk=d
    local wide=ScrW()>=972 and ScrH()>=670
    local side=wide and 180 or 0
    f:SetSize(math.min(780+side,ScrW()-12),math.min(wide and 658 or 714,ScrH()-12))
    local current=page or (dmx and 2 or 8)
    local names={"Mix DJ","Lumières","Appareils","Zones audio","Playlists","Spectacle",dmx and "DMX 512" or "Égaliseur et tempo","En direct","Écrans","Micros","Fumée et effets"}
    local hints={"Deux platines · Mixage · Son vidéo","Ambiances et tempo des projecteurs","État et réglages par appareil","Source et volume par espace","Titres à préparer sur A ou B","Séquence d’ambiances en boucle",dmx and "Adresses et canaux des projecteurs" or "Fréquences et synchronisation des platines","Lecture, volume et ambiance","Images, vidéos et annonces","Voix et retours de scène","Fumée, lasers, flashs et effets de scène"}
    f:Center()
    f:SetTitle("")
    f:MakePopup()
    f:ShowCloseButton(false)
    button(f,f:GetWide()-52,13,36,"×",rail,function() f:Close() end)
    f.Paint = function(_,w,h)
        U.shell(w,h)
        if not IsValid(d) then return end
        local clock=S.Clock(d)
        local beat,bpm=S.ShowBeat(d,CurTime())
        local status=not S.On(d) and "Hors tension" or d:GetBlackout() and "Noir total" or d:GetScene()
        local info=status.."  ·  "..math.Round(bpm).." BPM  ·  "..(dmx and (clock==d and "DMX" or "Sync DJ") or d:GetMaster().." %")
        if wide then
            U.logo(16,15)
            draw.SimpleText(dmx and "Lumière" or "Régie DJ","LP.Lead",60,12,text)
            draw.SimpleText(U.fit(S.Product(d).ref,"LP.Tag",112),"LP.Tag",60,34,muted)
            draw.RoundedBox(0,side,15,1,h-30,rail)
            draw.SimpleText(dmx and "SCÈNE" or "SON","LP.Tag",23,80,muted)
            if not dmx then draw.SimpleText("SCÈNE","LP.Tag",23,317,muted) end
        end
        draw.SimpleText(names[current],"LP.Title",side+16,6,text)
        if w>=774 then draw.SimpleText(hints[current],"LP.Note",side+16,36,muted) end
        if w>=774 then draw.SimpleText(info,"LP.Button",w-68,13,d:GetBlackout() and U.danger or mint,TEXT_ALIGN_RIGHT) end
        if w>=774 then for i=0,3 do draw.RoundedBox(2,w-153+i*22,39,19,4,i==math.floor(beat%4) and mint or rail) end end
    end
    local function send(op,write)
        if not IsValid(d) then return end
        net.Start("lp_sono_action")
        net.WriteEntity(d)
        net.WriteString(op)
        if write then write() end
        net.SendToServer()
    end
    local pending = {}
    local function flush()
        for id,fn in pairs(pending) do fn() pending[id]=nil end
    end
    f.OnRemove = function()
        flush()
        if S.Frame==f then
            S.Analysing=nil
            S.CueDesk,S.Cue,S.OpenDesk,S.MixVisible=nil,nil,nil,nil
        end
    end
    local function action(op)
        return function() flush() send(op) end
    end
    local narrow = f:GetWide()<774
    local top=wide and 72 or dmx and 148 or 182
    local black=button(f,14,wide and f:GetTall()-94 or dmx and 106 or 138,wide and 152 or 146,"Noir total",rail,action("black"))
    black:SetTooltip("Éteindre les effets sans couper la musique.")
    local panic=button(f,wide and 14 or 168,wide and f:GetTall()-52 or dmx and 106 or 138,wide and 152 or 146,"Tout arrêter",red,action("panic"))
    panic:SetTooltip("Arrêter les deux platines et le spectacle immédiatement.")
    local scroll=widget(f,"DScrollPanel",side,top,f:GetWide()-side,f:GetTall()-top-4)
    U.scroll(scroll)
    local pages,tabs,updates={},{},{}
    local function watch(fn,page) table.insert(updates,{run=fn,page=page}) end
    local function show(i)
        flush()
        current=i
        S.MixVisible=i==1 or i==7 or i==8
        S.Analysing=i==7
        for j,page in ipairs(pages) do
            page:SetVisible(i==j)
            tabs[j].selected=i==j
            tabs[j]:SetTextColor(i==j and mint or text)
        end
        scroll:GetVBar():SetScroll(0)
    end
    local function section(p,x,y)
        local box = widget(p,"DPanel",x,y,362,552)
        box.Paint = function(_,w,h) draw.RoundedBox(9,0,0,w,h,card) end
        return box
    end
    local sections = {}
    local order=dmx and {0,1,6,0,0,3,5,0,4,0,2} or {2,7,11,5,3,9,6,1,10,4,8}
    local stride=math.floor((f:GetWide()-24)/6)
    for i,name in ipairs(names) do
        local n,column=i,order[i]
        local x=wide and 14 or 14+((column-1)%6)*stride
        local y=wide and 104+(column-1)*35+(not dmx and column>6 and 26 or 0) or 60+math.floor((column-1)/6)*39
        local caption=wide and name or ({[4]="Zones",[7]=dmx and "DMX" or "EQ / BPM",[11]="Effets"})[i] or name
        tabs[i]=button(f,x,y,wide and 152 or stride-5,caption,ink,function() show(n) end)
        tabs[i]:SetFont(wide and "LP.Button" or "LP.Tag")
        tabs[i]:SetTooltip(hints[i])
        if wide then
            local tab=tabs[i]
            tab:SetContentAlignment(4)
            tab:SetTextInset(16,0)
            tab.Paint=function(self,w,h)
                if self.selected or self:IsHovered() then
                    draw.RoundedBox(7,0,0,w,h,self.selected and U.focus or card)
                end
                if self.selected then draw.RoundedBox(2,0,6,3,h-12,mint) end
            end
        end
        if column==0 then tabs[i]:SetVisible(false) end
        local page = vgui.Create("DPanel",scroll)
        page:Dock(TOP)
        page:SetTall(narrow and 1128 or 558)
        page.Paint = nil
        pages[i]=page
        local start=narrow and math.max(4,math.floor((f:GetWide()-378)/2)) or 15
        if i~=1 then sections[i]={section(page,start,0),section(page,narrow and start or 388,narrow and 563 or 0)} end
    end
    show(current)
    local function slider(box,y,key,patch,custom,layout)
        local r = custom or (patch and S.PatchRanges or S.Ranges)[key]
        local isDeck=key=="GainA" or key=="GainB"
        local w=widget(box,"DButton",layout and layout.x or 16,y,layout and layout.w or isDeck and 212 or 330,layout and layout.h or 36)
        w:SetText("")
        local value,hold,drag=isDeck and d["Get"..key](d) or r[3],0,false
        local isEQ=key:sub(1,2)=="EQ"
        local caption=layout and layout.label or isDeck and ("Volume "..key:sub(-1)) or r[4]
        local accent=key=="GainB" and amber or key=="GainA" and cyan or mint
        local vertical=layout and layout.vertical
        local cross=layout and layout.cross
        w.Paint=function(self,width,height)
            local ratio=(value-r[1])/(r[2]-r[1])
            if isDeck then ratio=value<=100 and value/150 or 2/3+(value-100)/600 end
            local pos=6+(width-12)*ratio
            if vertical then
                local middle=math.floor(width*.5)
                local top,bottom=30,height-19
                local grip=bottom-(bottom-top)*ratio
                draw.RoundedBox(5,1,0,width-2,height,consoleInset)
                draw.SimpleText(caption,"LP.Button",middle,5,accent,TEXT_ALIGN_CENTER)
                draw.RoundedBox(2,middle-3,top,6,bottom-top,consoleEdge)
                draw.RoundedBox(2,middle-1,grip,2,bottom-grip,accent)
                for i=0,10 do
                    local tick=bottom-(bottom-top)*i/10
                    local length=i%5==0 and 6 or 3
                    draw.RoundedBox(0,middle+12,tick,length,1,muted)
                end
                if isDeck then draw.RoundedBox(0,middle-19,bottom-(bottom-top)*2/3,7,2,text) end
                draw.RoundedBox(3,middle-12,grip-6,24,12,(drag or self:IsHovered()) and capTop or capFace)
                draw.RoundedBox(1,middle-10,grip-1,20,2,consoleInset)
                draw.SimpleText(value.." %","LP.Tag",middle,height-14,value>100 and amber or text,TEXT_ALIGN_CENTER)
                return
            end
            if cross then
                draw.SimpleText(caption,"LP.Button",width*.5,0,text,TEXT_ALIGN_CENTER)
                draw.SimpleText("A","LP.Tag",1,0,cyan)
                draw.SimpleText("B","LP.Tag",width-1,0,amber,TEXT_ALIGN_RIGHT)
                draw.RoundedBox(4,0,16,width,24,consoleInset)
                draw.RoundedBox(2,5,26,width-10,4,consoleEdge)
                for i=0,8 do draw.RoundedBox(0,6+(width-12)*i/8,21,1,i==4 and 13 or 3,i<4 and cyan or i>4 and amber or muted) end
                draw.RoundedBox(3,pos-6,19,12,18,(drag or self:IsHovered()) and text or capFace)
                draw.RoundedBox(1,pos-1,21,2,14,consoleInset)
                return
            end
            draw.SimpleText(self.lpLabel or caption,"LP.Tag",0,0,text)
            local reading=isDeck and value.." %" or tostring(value)
            if isEQ then reading=self.lpOff and "—" or value==0 and "Coupé" or (value>12 and "+" or "")..(value-12).." dB" end
            draw.SimpleText(reading,"LP.Tag",width,0,isDeck and value>100 and amber or accent,TEXT_ALIGN_RIGHT)
            draw.RoundedBox(2,5,24,width-10,4,ink)
            draw.RoundedBox(2,5,24,pos-5,4,key=="Hue" and HSVToColor(value,0.9,1) or accent)
            for i=0,10 do
                draw.RoundedBox(0,5+i*(width-11)/10,20,1,3,muted)
            end
            if isDeck then
                local unity=6+(width-12)*2/3
                draw.RoundedBox(1,unity,24,width-5-unity,4,boostRail)
                if pos>unity then draw.RoundedBox(1,unity,24,pos-unity,4,amber) end
                draw.RoundedBox(0,unity-1,18,2,16,text)
            end
            draw.RoundedBox(2,pos-5,18,10,16,(drag or self:IsHovered()) and text or accent)
        end
        local function sync(v,force)
            if force or (not drag and RealTime()>=hold) then value=v end
        end
        local function set(v)
            if w.lpOff then return end
            v=math.Clamp(math.Round(v),r[1],r[2])
            if v==value then return end
            value=v
            hold=RealTime()+0.35
            if patch then patch(key,v,true) else
                pending[key]=function()
                    send("fader",function() net.WriteString(key) net.WriteUInt(v,12) end)
                end
            end
        end
        local function move(self)
            local x,y=self:CursorPos()
            local t=vertical and (self:GetTall()-19-y)/(self:GetTall()-49) or (x-6)/(self:GetWide()-12)
            if isDeck then set(t<=2/3 and t*150 or 100+(t-2/3)*600)
            else set(r[1]+t*(r[2]-r[1])) end
        end
        w.OnMousePressed=function(self,code)
            if code==MOUSE_RIGHT then set(r[3]) return end
            if code~=MOUSE_LEFT then return end
            drag=true
            self:MouseCapture(true)
            move(self)
        end
        w.OnCursorMoved=function(self) if drag then move(self) end end
        w.OnMouseReleased=function(self)
            if drag then move(self) drag=false self:MouseCapture(false) flush() end
        end
        w.OnMouseWheeled=function(_,delta) set(value+delta) return true end
        w:SetTooltip("Glisser pour régler • Molette pour affiner • Clic droit pour réinitialiser")
        if not patch then
            local page=box:GetParent()
            local owner
            for i,tab in ipairs(pages) do if tab==page then owner=i end end
            watch(function() sync(d["Get"..key](d)) end,owner)
        end
        if isDeck then
            local letter=key:sub(-1)
            local memory="lpRestore"..key
            local cut=button(box,vertical and layout.x or 238,vertical and y+layout.h+5 or y+1,vertical and layout.w or 108,"Couper",rail,function()
                if value>0 then
                    d[memory]=value
                    set(0)
                else
                    set(d[memory] or r[3])
                end
                flush()
            end)
            if vertical then cut:SetTall(26) end
            cut:SetTooltip("Couper la sortie salle sans arrêter la lecture. Un second clic rétablit le volume indiqué.")
            w:SetTooltip("Volume "..letter.." de 0 à 300 % • Trait blanc à 100 % • Molette pour affiner • Clic droit pour 100 %")
            watch(function()
                if value>0 then d[memory]=value end
                cut:SetText(vertical and (value==0 and "Rétablir" or "Couper") or (value==0 and ("REMETTRE "..(d[memory] or r[3]).." %") or "COUPER "..letter))
                cut.selected=value==0
                cut:SetTextColor(value==0 and mint or text)
            end,1)
        end
        return {sync=sync,widget=w}
    end

    local prepare,launchers={},{}
    local function studio(left,right)
        if dmx then
            label(left,16,12,"Commande DMX • 512 canaux",mint)
            label(left,16,50,"Adresse du projecteur dans l’onglet Appareils.")
            label(left,16,77,"Chaque appareil occupe 8 canaux.")
            local channel=widget(left,"DTextEntry",16,152,152,34)
            local value=widget(left,"DTextEntry",190,152,156,34)
            channel:SetPlaceholderText("Canal 1 à 512")
            value:SetPlaceholderText("Valeur 0 à 255")
            button(left,16,206,330,"Appliquer la valeur",mint,function()
                local c,v=tonumber(channel:GetValue()),tonumber(value:GetValue())
                if not c or not v or c%1~=0 or v%1~=0 or c<1 or c>512 or v<0 or v>255 then
                    return notification.AddLegacy("Canal ou valeur invalide.",NOTIFY_ERROR,3)
                end
                send("dmx",function() net.WriteUInt(c,10) net.WriteUInt(v,8) end)
            end)
            local syncHint=label(left,16,262,"Tempo externe · E sur la régie DJ, puis Alt + E",muted)
            syncHint:SetTooltip("Répétez Alt + E sur la console DMX pour la délier.")
            label(right,16,12,"Fonctions des 8 canaux",mint)
            for i,str in ipairs({"Intensité de 0 à 100 %","Teinte de 0 à 359°","Pan de −180 à +180°","Inclinaison de −90 à +90°","Visée fixe à partir de 128","Coupure à partir de 128","Teinte automatique à partir de 128","Déclenchement d’effet au passage à 128"}) do
                label(right,16,14+50*i,"+"..(i-1).."      "..str)
            end
            return
        end
        label(left,16,12,"Égaliseur de la salle",mint)
        local notice=label(left,16,47,"",amber)
        local controls={}
        for i,k in ipairs({"EQLow","EQMid","EQHigh"}) do
            local w=slider(left,40+i*65,k).widget
            w.lpLabel=({"Graves   •   sous 200 Hz","Médiums   •   200 Hz – 4 kHz","Aigus   •   au-dessus de 4 kHz"})[i]
            controls[i]=w
        end
        local function eqStatus(s)
            if not s then return "Au repos" end
            if not IsValid(s.ch) then return s.status end
            if s.count==3 then return "EQ actif" end
            if not s.live then return "Fichier sans EQ" end
            return s.eqStatus or "Radio • EQ neutre"
        end
        watch(function()
            local bus=S.Audio[d] or {}
            local a,b=eqStatus(bus.A),eqStatus(bus.B)
            local function available(s)
                return s and IsValid(s.ch) and (s.count==3 or s.live)
            end
            local off=not (available(bus.A) or available(bus.B))
            local problem=a=="EQ indisponible" or b=="EQ indisponible"
            notice:SetText(problem and "Radio non filtrée sur ce poste." or off and "Lancez une radio ou un titre Paris 120 / 128."
                or "A   "..a.."     /     B   "..b)
            notice:SetTextColor((off or problem) and amber or mint)
            for _,w in ipairs(controls) do
                if w.lpOff~=off then
                    w.lpOff=off
                    w:SetEnabled(not off)
                    w:SetAlpha(off and 85 or 255)
                end
            end
        end,7)
        label(left,16,310,"Clic droit sur un curseur pour revenir à 0 dB.",muted)
        label(right,16,12,"Caler les deux platines",mint)
        local function sync(key,reset)
            local bus=S.Audio[d] or {}
            local a,b=bus.A,bus.B
            if not reset and ((a and a.live) or (b and b.live)) then
                return notification.AddLegacy("Radio en direct : utilisez le bouton Tempo lumière.",NOTIFY_ERROR,3)
            end
            if not reset and (not a or not b or not a.tempo or not b.tempo) then
                return notification.AddLegacy("Les deux tempos doivent être disponibles.",NOTIFY_ERROR,3)
            end
            send("sync",function()
                net.WriteBool(key=="B") net.WriteBool(reset)
                if reset then return end
                for _,s in ipairs({a,b}) do
                    net.WriteUInt(math.Round(s.tempo),8)
                    net.WriteUInt(math.floor(s.offset*1000),11)
                end
            end)
        end
        for i,k in ipairs({"A","B"}) do
            local key=k
            local y=60+(i-1)*155
            local state=label(right,16,y,"",i==1 and cyan or amber)
            local info=label(right,16,y+29,"")
            button(right,16,y+67,189,"Caler "..key.." sur "..(i==1 and "B" or "A"),purple,function() sync(key,false) end)
            button(right,216,y+67,130,"Vitesse d’origine",rail,function() sync(key,true) end)
            watch(function()
                local s=(S.Audio[d] or {})[key]
                state:SetText("PLATINE "..key.."     •     "..eqStatus(s))
                local rate=S.Rate(d,key)
                info:SetText(not s and "Sans fichier chargé" or s.live and (s.tempo and "Direct   /   ≈ "..s.tempo.." BPM" or "Direct   /   Analyse du rythme…") or
                    s.tempo and string.format("%.1f BPM     /     %.1f %%",s.tempo*rate,rate*100) or "Analyse du rythme en cours…")
            end,7)
        end
        local tempoMargin,tempoGap=16,12
        local tempoWidth=(right:GetWide()-2*tempoMargin-tempoGap)/2
        for i,k in ipairs({"A","B"}) do
            local key=k
            button(right,tempoMargin+(i-1)*(tempoWidth+tempoGap),354,tempoWidth,"Lumières sur "..key,rail,function()
                local s=(S.Audio[d] or {})[key]
                if not s or not s.tempo then return notification.AddLegacy("Tempo encore inconnu.",NOTIFY_ERROR,3) end
                send("lighttempo",function() net.WriteUInt(math.Clamp(math.Round(s.tempo*S.Rate(d,key)),50,200),8) end)
            end)
        end
        label(right,16,409,"Analyse du tempo · Au moins 8 s sans grille",muted)
    end
    studio(unpack(sections[7]))
    local mixPage=pages[1]
    local mixGap,deckHeight=10,462
    local deckWidth=narrow and math.min(362,f:GetWide()-36) or 252
    local mixerWidth=narrow and deckWidth or 222
    local fullWidth=narrow and deckWidth or 2*deckWidth+mixerWidth+2*mixGap
    local mixX=narrow and math.max(4,math.floor((f:GetWide()-16-fullWidth)/2)) or 15
    local mixerY=narrow and 2*(deckHeight+mixGap) or 0
    local videoY=mixerY+deckHeight+mixGap
    local videoHeight=narrow and 144 or 96
    mixPage:SetTall(videoY+videoHeight+4)
    local function mixPanel(x,y,w,h)
        local p=widget(mixPage,"DPanel",mixX+x,y,w,h)
        p.Paint=consolePanel
        return p
    end
    local function deck(box,key)
        local suffix = key=="A" and "" or "B"
        local function source() return d["GetSource"..suffix](d) end
        local accent=key=="A" and cyan or amber
        local width=box:GetWide()-28
        local half=math.floor((width-6)/2)
        local id=label(box,14,9,"Platine "..key,accent)
        id:SetFont("LP.Lead")
        local display=widget(box,"DPanel",14,37,width,60)
        display.Paint=function(_,w,h) draw.RoundedBox(6,0,0,w,h,consoleInset) end
        local heading=label(display,8,2,"Libre")
        heading:SetFont("LP.Button")
        local marks,markedSource={},nil
        local state=label(display,8,22,"",muted)
        local meter=widget(display,"DPanel",8,47,width-16,6)
        meter.Paint=function(_,w,h)
            local s = (S.Audio[d] or {})[key]
            local peak=s and s.roomPeak or 0
            local unit=w/26
            for i=0,25 do
                local c=i>=24 and red or i>=21 and amber or accent
                draw.RoundedBox(1,math.floor(i*unit),0,math.max(1,math.floor(unit-2)),h,i<peak*26 and c or rail)
            end
        end
        local progress=widget(box,"DButton",14,100,width,13)
        progress:SetText("")
        progress:SetTooltip("Cliquer pour se déplacer dans le fichier")
        local function track()
            local s=(S.Audio[d] or {})[key]
            if not s or s.live or not IsValid(s.ch) then return nil,0 end
            return s.ch,s.ch:GetLength()
        end
        local function seek(fraction)
            local _,len=track()
            if len<=0 then return end
            local seconds=math.floor(math.Clamp(fraction,0,.99999)*len)
            send("seek",function() net.WriteBool(key=="B") net.WriteUInt(math.min(seconds,86400),17) end)
        end
        progress.Paint=function(self,w,h)
            local ch,len=track()
            if len<=0 then return end
            draw.RoundedBox(2,0,2,w,h-4,ink)
            draw.RoundedBox(2,0,2,w*math.Clamp(ch:GetTime()/len,0,1),h-4,self:IsHovered() and text or accent)
        end
        progress.DoClick=function(self)
            seek(self:CursorPos()/self:GetWide())
        end
        local platter=widget(box,"DButton",14,115,width,131)
        platter:SetText("")
        platter:SetTooltip("Cliquer sur la couronne pour se déplacer dans un fichier")
        local x,y=width*.5,64
        local rims={disc(x,y,62),disc(x,y,59),disc(x,y,52),disc(x,y,23),disc(x,y,20)}
        local finishes={consoleInset,platterRim,platterFace,consoleEdge,consoleInset}
        platter.Paint=function(self)
            draw.NoTexture()
            for i,points in ipairs(rims) do
                surface.SetDrawColor(finishes[i])
                surface.DrawPoly(points)
            end
            for r=29,49,5 do surface.DrawCircle(x,y,r,platterGroove) end
            local s=(S.Audio[d] or {})[key]
            local active=s and IsValid(s.ch)
            local time=active and s.ch:GetTime() or 0
            local _,len=track()
            local ratio=len>0 and math.Clamp(time/len,0,1) or 0
            for i=0,31 do
                local angle=i*math.pi/16-math.pi*.5
                local dx,dy=math.cos(angle),math.sin(angle)
                surface.SetDrawColor(active and len>0 and self:IsHovered() and text or active and (len<=0 or i<ratio*32) and accent or platterGroove)
                surface.DrawLine(x+55*dx,y+55*dy,x+58*dx,y+58*dy)
            end
            local angle=time*3.49-math.pi*.5
            local dx,dy=math.cos(angle),math.sin(angle)
            surface.SetDrawColor(active and accent or capFace)
            surface.DrawLine(x+38*dx,y+38*dy,x+49*dx,y+49*dy)
            draw.SimpleText(key,"LP.Lead",x,y,active and accent or muted,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        end
        platter.DoClick=function(self)
            local px,py=self:CursorPos()
            local dx,dy=px-x,py-y
            local radius=dx*dx+dy*dy
            if radius<43^2 or radius>63^2 then return end
            seek((math.atan2(dy,dx)/(2*math.pi)+.25)%1)
        end
        local padWidth=math.floor((width-12)/3)
        for i=1,3 do
            local index=i
            local pad=button(box,14+(i-1)*(padWidth+6),321,padWidth,"Repère "..i,rail,function()
                local ch,len=track()
                if not ch or len<=0 or markedSource~=source() then return end
                if marks[index] then
                    send("seek",function() net.WriteBool(key=="B") net.WriteUInt(marks[index],17) end)
                else marks[index]=math.Clamp(math.floor(ch:GetTime()),0,86400) end
            end)
            pad:SetTall(28)
            pad:SetTooltip("Repère "..i.." · Clic pour poser ou revenir · Clic droit pour effacer")
            pad.DoRightClick=function() marks[index]=nil end
            watch(function()
                if source()~=markedSource then markedSource=source() marks={} end
                local _,len=track()
                pad:SetEnabled(len>0)
                pad.selected=marks[index]~=nil
                pad:SetText(marks[index] and string.ToMinutesSeconds(marks[index]) or "Repère "..index)
            end,1)
        end
        local library=widget(box,"DComboBox",14,358,width,28)
        library:SetSortItems(false)
        library:SetValue("Bibliothèque et radios")
        for _,t in ipairs(S.Tracks) do library:AddChoice(t[1],t) end
        local url=widget(box,"DTextEntry",14,392,width,30)
        url:SetPlaceholderText("MP3, radio ou YouTube")
        url:SetText(source())
        local live=check(box,14,432,"Radio en direct",d["GetLive"..suffix](d))
        radioInput(url,live)
        local pause=button(box,20+half,248,width-half-6,"Pause",rail,function()
            send("pause",function() net.WriteBool(key=="B") end)
        end)
        local openPage=button(box,14,426,width,"Ouvrir le lien",rail,function()
            local _,page=S.MusicPage(string.Trim(url:GetValue()))
            if page then gui.OpenURL(page) end
        end)
        openPage:Hide()
        prepare[key]=function(t)
            library:SetValue(t[1])
            url:SetText(t[2])
            live:SetValue(t[3] and 1 or 0)
            show(1)
        end
        library.OnSelect=function(_,_,_,t)
            url:SetText(t[2])
            live:SetValue(t[3] and 1 or 0)
        end
        launchers[key]=button(box,14,248,half,"Lancer",accent,function()
            local value=S.RadioURL(string.Trim(url:GetValue()))
            local _,page=S.MusicPage(value)
            if page then
                send("shareMusic",function() net.WriteString(page) end)
                return
            end
            local message=S.SourceError(value)
            if message then
                local folder=S.AudioFolder(value)
                if S.AllowAudioFolderApproval and folder and S.Staff(LocalPlayer(),"audio") then
                    return U.confirm("Autoriser les fichiers audio du dossier suivant pour les DJ du serveur ?\nhttps://"..folder,
                        "Dossier audio de confiance","Autoriser",function()
                            if IsValid(f) then send("audioFolder",function() net.WriteString(value) end) end
                        end,"Annuler")
                end
                return notification.AddLegacy(message,NOTIFY_ERROR,4)
            end
            local direct={}
            for i,name in ipairs(S.Zones) do
                if d["GetZoneRoute"..i](d)==(key=="A" and 2 or 3)
                    and d["GetZoneMute"..i](d)==0 and d["GetZoneLevel"..i](d)>0 then
                    direct[#direct+1]=name
                end
            end
            if S.IsFunRadio(value) then url:SetText(value) live:SetValue(1) end
            local radio=live:GetChecked()
            local function launch()
                if not IsValid(f) then return end
                send("play"..suffix,function() net.WriteString(value) net.WriteBool(radio) end)
            end
            if #direct>0 then
                S.UI.confirm("La platine "..key.." sera diffusée indépendamment du fondu dans les zones suivantes.\n"
                    ..table.concat(direct,", "),"Sortie directe","Diffuser",launch,"Annuler")
            else launch() end
        end)
        url.OnEnter=function() launchers[key]:DoClick() end
        launchers[key].lpDarkText=true
        launchers[key]:SetTextColor(ink)
        local stop=button(box,14,286,half,"Arrêter",rail,action("stop"..suffix))
        stop:SetTall(29)
        local cue=button(box,20+half,286,width-half-6,"Préécoute",rail,function()
            S.CueDesk=d
            if S.Cue==key then S.Cue=nil else S.Cue=key end
        end)
        cue:SetTall(29)
        watch(function()
            local value=S.RadioURL(string.Trim(url:GetValue()))
            local provider=S.MusicPage(value)
            live:SetVisible(not provider)
            openPage:SetVisible(provider~=nil)
            if provider then openPage:SetText("Ouvrir sur "..provider) end
            local canApprove=S.AllowAudioFolderApproval and not provider and S.Staff(LocalPlayer(),"audio") and not S.ValidSource(value) and S.AudioFolder(value)
            launchers[key]:SetText(provider and "Partager" or canApprove and "Autoriser" or "Lancer")
            local s=(S.Audio[d] or {})[key]
            local status = source()=="" and "À l'arrêt" or s and s.status or "Sans sortie ou flux désactivé"
            local paused=d["GetHold"..key](d)>0
            local _,len=track()
            platter:SetEnabled(len>0)
            progress:SetEnabled(len>0)
            pause:SetEnabled(source()~="" and not d["GetLive"..suffix](d))
            pause:SetText(paused and "Reprendre" or "Pause")
            if s and IsValid(s.ch) then
                if paused then status="En pause" end
                status=status.."   •   "..string.ToMinutesSeconds(s.ch:GetTime())
                if len>0 then status=status.." / "..string.ToMinutesSeconds(len) end
            end
            if s and s.live and (s.trim or 1)>1.01 then
                status=status..string.format("   •   Gain radio ×%.2f",s.trim)
            end
            if s and s.eqStatus then status=status.."   •   "..s.eqStatus end
            state:SetText(U.fit(status,"LP.Note",width-24))
            state:SetTooltip(status)
            local name=source():gsub("%?.*$",""):match("([^/]+)$") or "Libre"
            for _,t in ipairs(S.Tracks) do if t[2]==source() then name=t[1] end end
            heading:SetText(U.fit(name,"LP.Button",width-24))
            heading:SetTooltip(source())
            cue.selected=S.CueDesk==d and S.Cue==key
            cue:SetText(cue.selected and "Retour salle" or "Préécoute")
        end,1)
    end
    deck(mixPanel(0,0,deckWidth,deckHeight),"A")
    deck(mixPanel(narrow and 0 or deckWidth+mixerWidth+2*mixGap,narrow and deckHeight+mixGap or 0,deckWidth,deckHeight),"B")
    local mixer=mixPanel(narrow and 0 or deckWidth+mixGap,mixerY,mixerWidth,deckHeight)
    local mixerInner=mixerWidth-28
    local heading=label(mixer,14,9,"Mixage",mint)
    heading:SetFont("LP.Lead")
    local warning=label(mixer,14,35,"",muted)
    warning:SetTooltip("Crête estimée après égalisation et volume général, avant volume personnel.")
    local channelWidth=math.floor((mixerInner-12)/3)
    for i,channel in ipairs({{"GainA","A"},{"Master","Salle"},{"GainB","B"}}) do
        slider(mixer,65,channel[1],nil,nil,{x=14+(i-1)*(channelWidth+6),w=channelWidth,h=153,vertical=true,label=channel[2]})
    end
    slider(mixer,266,"Cross",nil,nil,{x=14,w=mixerInner,h=42,cross=true,label="Fondu A ↔ B"})
    local fadeWidth=math.floor((mixerInner-64)/2)
    local seconds=widget(mixer,"DComboBox",20+fadeWidth,320,52,34)
    local duration=5
    seconds:SetSortItems(false)
    for _,v in ipairs({1,3,5,10,20,30}) do seconds:AddChoice(v.." s",v) end
    seconds:SetValue("5 s")
    seconds.OnSelect=function(_,_,_,v) duration=v end
    local function fade(toB)
        flush()
        send("fade",function() net.WriteBool(toB) net.WriteUInt(duration,5) end)
    end
    button(mixer,14,320,fadeWidth,"Vers A",rail,function() fade(false) end)
    button(mixer,mixerWidth-14-fadeWidth,320,fadeWidth,"Vers B",rail,function() fade(true) end)
    local video=mixPanel(0,videoY,fullWidth,videoHeight)
    local videoLabel=label(video,14,5,"Son vidéo",mint)
    videoLabel:SetFont("LP.Button")
    local videoVolumeWidth=narrow and fullWidth-28 or 219
    local videoFader=slider(video,49,"VideoGain",nil,nil,{x=14,w=videoVolumeWidth,label="Volume vidéo (%)"}).widget
    local function videoCommand(command,position)
        flush()
        send("videoControl",function()
            net.WriteUInt(command,2)
            if position then net.WriteUInt(position,17) end
        end)
    end
    local videoButtonX=narrow and 14 or 14+videoVolumeWidth+18
    local videoButtonY=narrow and 97 or 49
    local videoButtonW=math.floor((fullWidth-14-videoButtonX-21)/4)
    local videoMute=button(video,videoButtonX,videoButtonY,videoButtonW,"Couper le son",rail,function() videoCommand(0) end)
    local videoPause=button(video,videoButtonX+videoButtonW+7,videoButtonY,videoButtonW,"Pause vidéo",rail,function() videoCommand(1) end)
    local videoReset=button(video,videoButtonX+2*(videoButtonW+7),videoButtonY,videoButtonW,"Au début",rail,function() videoCommand(2) end)
    local videoCue=button(video,videoButtonX+3*(videoButtonW+7),videoButtonY,videoButtonW,"Préécoute",rail,function()
        S.CueDesk=d
        if S.Cue=="V" then S.Cue=nil else S.Cue="V" end
    end)
    videoCue:SetTooltip("Écouter la vidéo en privé, indépendamment du volume de salle.")
    watch(function()
        local bus=S.Audio[d]
        local peak=bus and bus.roomPeak or 0
        local clip=bus and (bus.clipUntil or 0)>RealTime()
        warning:SetTextColor(clip and overload or peak>=.8 and amber or muted)
        local bassHot=clip and d:GetBass()>=85 and (bus.bass or 0)>.65
        local status=bassHot and "Réduisez les graves" or clip and "Réduisez le volume" or peak>=.8 and "Proche de la saturation" or "Crête salle · "..math.floor(peak*100+.5).." %"
        warning:SetText(U.fit(status,"LP.Note",mixerInner))
    end,1)
    local subs=slider(mixer,370,"Bass",nil,nil,{x=14,w=mixerInner,label="Caissons (%)"}).widget
    subs:SetTooltip("Graves des caissons de la même zone. À 0 %, seules les façades restent audibles. Clic droit pour réinitialiser.")
    watch(function()
        local bus=S.Audio[d]
        local filtered,active=false,false
        if bus then
            for _,key in ipairs({"A","B"}) do
                local s=bus[key]
                if s and (s.roomGain or 0)>0 and s.hold==0 and IsValid(s.ch) then
                    active=true
                    if s.count==3 or s.web==s.ch then filtered=true end
                end
            end
        end
        local title=not active and "Caissons (%)"
            or S.CueDesk==d and S.Cue and "Caissons • préécoute indépendante"
            or not filtered and "Caissons • source sans filtre actif"
            or d:GetEQLow()==0 and "Caissons • graves coupés dans l’EQ"
            or d:GetBass()==0 and "Caissons • coupés"
            or not bus.subReach and "Caissons • aucun audible dans la zone"
            or "Caissons (%)"
        subs.lpLabel=U.fit(title,"LP.Tag",mixerInner-34)
    end,1)
    slider(mixer,414,"Radius",nil,nil,{x=14,w=mixerInner,label="Portée (u)"})
    local videoStatus=label(video,106,5,"",muted)
    local videoStatusWidth=fullWidth-120
    videoStatus:SetWide(videoStatusWidth)
    local videoProgress=widget(video,"DButton",14,32,fullWidth-28,11)
    videoProgress:SetText("")
    videoProgress:SetTooltip("Cliquer pour déplacer la vidéo et sa bande-son")
    local videoDuration=0
    videoProgress.Paint=function(_,w,h)
        if videoDuration<=0 then return end
        local pos=S.VideoPosition(d,CurTime())%videoDuration
        draw.RoundedBox(2,0,2,w,h-4,ink)
        draw.RoundedBox(2,0,2,w*pos/videoDuration,h-4,purple)
    end
    videoProgress.DoClick=function(self)
        if videoDuration<=0 then return end
        local fraction=math.Clamp(self:CursorPos()/self:GetWide(),0,.99999)
        videoCommand(3,math.min(86400,math.floor(videoDuration*fraction)))
    end
    watch(function()
        local screen,url=S.VideoSoundSource(d)
        local available=screen~=nil
        local condition,duration=S.VideoSoundStatus(d)
        videoDuration=available and duration or 0
        videoFader.lpOff=not available
        for _,b in ipairs({videoMute,videoPause,videoReset,videoCue}) do b:SetEnabled(available) end
        videoProgress:SetEnabled(videoDuration>0)
        videoMute:SetText(d:GetVideoMuted() and "Activer" or "Couper")
        videoPause:SetText(d:GetVideoHold()>0 and "Reprendre" or "Pause")
        videoCue.selected=S.CueDesk==d and S.Cue=="V"
        videoCue:SetText(videoCue.selected and "Retour salle" or "Préécoute")
        local title=url and (url:match("([^/]+)$") or url):gsub("%%20"," ")
        local pos=videoDuration>0 and " • "..string.ToMinutesSeconds(S.VideoPosition(d,CurTime())%videoDuration) or ""
        videoStatus:SetText(U.fit(title and (condition or "Vidéo").." • "..title..pos or "Activez le son dans Écrans","LP.Note",videoStatusWidth))
    end,1)

    -- Accueil DJ. Les raccourcis réutilisent les validations et les commandes des platines.
    if not dmx then
        local left,right=unpack(sections[8])
        local function title(box,y,t)
            local l=label(box,16,y,t)
            l:SetFont("LP.Lead")
        end
        local function line(box,y,t,c)
            local l=label(box,16,y,t,c or muted)
            l:SetWide(330)
            return l
        end
        local function primary(b)
            b:SetFont("LP.Button")
            b:SetTextColor(ink)
            b.Paint=function(self,w,h)
                draw.RoundedBox(7,0,0,w,h,not self:IsEnabled() and rail or self:IsHovered() and U.blue or mint)
            end
        end
        local function cover(box,art)
            box.Paint=function(_,w,h)
                draw.RoundedBox(9,0,0,w,h,card)
                U.banner(art,w-137,6,131,69)
            end
        end
        cover(left,"mix")
        cover(right,"sound")
        title(left,12,"Musique")
        line(left,43,"Titres et radios disponibles")
        local pick=widget(left,"DComboBox",16,83,330,34)
        pick:SetSortItems(false)
        pick:SetValue("Choisir un titre…")
        local selected
        for _,t in ipairs(S.Tracks) do pick:AddChoice(t[1],t) end
        pick.OnSelect=function(_,_,_,t) selected=t end
        local key=d:GetCross()>50 and "B" or "A"
        local function selectDeck(k) key=k end
        local a=button(left,16,126,160,"Platine A",rail,function() selectDeck("A") end)
        local b=button(left,186,126,160,"Platine B",rail,function() selectDeck("B") end)
        local go=button(left,16,173,330,"Lancer sur A",mint,function()
            if not selected then return notification.AddLegacy("Choisissez une piste dans la liste.",NOTIFY_GENERIC,3) end
            local dest,t=key,selected
            local function run()
                if not IsValid(f) then return end
                prepare[dest](t)
                show(8)
                launchers[dest].DoClick()
            end
            if (dest=="A" and d:GetSource() or d:GetSourceB())~="" then
                S.UI.confirm("Remplacer la piste de la platine "..dest.." ?","Changer de titre","Remplacer",run,"Annuler")
            else run() end
        end)
        primary(go)
        go:SetEnabled(false)
        local note=line(left,212,"")
        button(left,16,246,330,"Utiliser un lien ou ouvrir le mix DJ  ›",rail,function() show(1) end)
        title(left,308,"Lecture en cours")
        local meter=widget(left,"DPanel",218,304,126,30)
        meter.Paint=function(_,w,h)
            local bus=S.Audio[d]
            for i=1,24 do
                local v=bus and bus.signal and bus.bars and bus.bars[i] or ((bus and bus.roomPeak or 0)*24>=i and .65 or 0)
                local height=math.max(3,math.min(1,v)*h)
                draw.RoundedBox(1,5*i,h-height,3,height,height<4 and rail or i>21 and amber or mint)
            end
        end
        local rows={}
        for i,k in ipairs({"A","B"}) do
            local dest=k
            local y=348+(i-1)*96
            local name=line(left,y,"",dest=="A" and cyan or amber)
            local pause=button(left,16,y+29,103,"Pause",rail,function()
                send("pause",function() net.WriteBool(dest=="B") end)
            end)
            local stop=button(left,126,y+29,96,"Arrêter",rail,action(dest=="A" and "stop" or "stopB"))
            local take=button(left,229,y+29,117,"Vers "..dest.." • 5 s",purple,function()
                flush()
                send("fade",function() net.WriteBool(dest=="B") net.WriteUInt(5,5) end)
            end)
            rows[i]=function()
                local suf=dest=="A" and "" or "B"
                local src=d["GetSource"..suf](d)
                local playing=src~=""
                local hold=d["GetHold"..dest](d)>0
                local t=playing and (src:gsub("%?.*$",""):match("([^/]+)$") or "Piste") or "Libre"
                for _,track in ipairs(S.Tracks) do if src==track[2] then t=track[1] break end end
                local channel=(S.Audio[d] or {})[dest]
                local state=hold and "En pause" or channel and channel.status or "Sans sortie"
                if not hold and channel and IsValid(channel.ch) then
                    state=channel.live and "Direct" or string.ToMinutesSeconds(channel.ch:GetTime())
                end
                name:SetText(U.fit(dest.."    /    "..(playing and state.."    •    " or "")..t,"LP.Note",326))
                stop:SetEnabled(playing)
                pause:SetEnabled(playing and not d["GetLive"..suf](d))
                pause:SetText(hold and "Reprendre" or "Pause")
                take:SetEnabled(playing and not hold)
            end
        end
        title(right,12,"Son de la salle")
        local mix=line(right,43,"")
        slider(right,84,"Master")
        slider(right,140,"Cross")
        local warn=line(right,184,"")
        button(right,16,219,330,"Régler les enceintes par zone  ›",rail,function() show(4) end)
        title(right,282,"Ambiance")
        local modes={}
        for i,t in ipairs(S.Scenes) do
            local n=i
            modes[i]=button(right,16+(i-1)*84,317,78,t,rail,function()
                send("scene",function() net.WriteUInt(n,3) end)
            end)
        end
        local sync=button(right,16,360,330,"",purple,action("react"))
        local help=line(right,400,"")
        button(right,16,443,160,"Lumières  ›",rail,function() show(2) end)
        button(right,186,443,160,"Fumée et effets  ›",rail,function() show(11) end)
        button(right,16,485,330,"Diffuser une image ou une vidéo  ›",rail,function() show(9) end)
        watch(function()
            a.selected,b.selected=key=="A",key=="B"
            go:SetText("Lancer sur la platine "..key)
            go:SetEnabled(selected~=nil)
            go:SetTextColor(selected and ink or muted)
            local x=d:GetCross()
            local hidden=key=="B" and x==0 or key=="A" and x==100
            note:SetText(selected and hidden and "Après lecture, cliquez sur « Vers "..key.." »." or "")
            note:SetTextColor(hidden and amber or muted)
            for _,update in ipairs(rows) do update() end
            local bus=S.Audio[d]
            local count=0
            for _,e in ipairs(S.Devices[d] or {}) do
                if IsValid(e) and S.IsAudio(e) and S.On(e) and not e:GetMuted() and e:GetTrim()>0 then count=count+1 end
            end
            mix:SetText((x==0 and "A seule" or x==100 and "B seule" or "A et B").."    /    "..count..(count>1 and " sorties actives" or " sortie active"))
            local clip=bus and (bus.clipUntil or 0)>RealTime()
            local silent=(x==0 and (d:GetSource()=="" or d:GetGainA()==0 or d:GetHoldA()>0)) or (x==100 and (d:GetSourceB()=="" or d:GetGainB()==0 or d:GetHoldB()>0))
            local msg=not S.On(d) and "Vérifiez l’alimentation de la régie." or count==0 and "Reliez une enceinte allumée à la régie." or d:GetMaster()==0 and "Montez le volume général." or
                clip and "Saturation détectée. Baissez le volume." or S.Cue and "Préécoute privée active dans Mix DJ." or
                (d:GetSource()=="" and d:GetSourceB()=="") and "Lancez un titre pour commencer." or silent and "Vérifiez le fondu et le volume des platines." or "Gauche = A     /     Centre = A + B     /     Droite = B"
            warn:SetText(msg)
            warn:SetTextColor(clip and overload or muted)
            for i,t in ipairs(S.Scenes) do modes[i].selected=d:GetScene()==t end
            sync.selected=d:GetReactive()
            sync:SetText(d:GetReactive() and "Synchronisation musicale activée" or "Synchroniser avec la musique")
            help:SetText(d:GetBlackout() and "Noir total actif. Cliquez sur Rallumer." or d:GetScene()=="Fixe" and "Le mode Fixe conserve une lumière stable." or d:GetScene()=="Lounge" and "Ambiance douce, sans laser ni flash." or d:GetReactive() and "Les effets suivent le son de la salle." or "Les effets suivent le tempo de la régie.")
        end,8)
    end
    local function libraryPage(left,right)
        label(left,16,12,"Mes listes de lecture",mint)
        local path="lp_sonorisation/playlists.json"
        local raw=file.Read(path,"DATA")
        local saved=raw and util.JSONToTable(raw)
        local sets,active,pick={},1,nil
        for i=1,4 do
            sets[i]={}
            local src=istable(saved) and saved[i]
            if istable(src) then
                for _,t in ipairs(src) do
                    if istable(t) and type(t[1])=="string" and #t[1]<=160 then
                        local _,page=S.MusicPage(t[2])
                        if page or S.ValidSource(t[2]) or S.AudioFolder(t[2]) then
                            table.insert(sets[i],{t[1],page or t[2],not page and t[3]==true})
                        end
                        if #sets[i]>=100 then break end
                    end
                end
            end
        end
        local search=widget(left,"DTextEntry",16,98,330,30)
        search:SetPlaceholderText("Rechercher par titre")
        local rows=widget(left,"DListView",16,140,330,290)
        rows:SetMultiSelect(false)
        rows:AddColumn("N°"):SetFixedWidth(35)
        rows:AddColumn("Titre")
        rows:AddColumn("Type"):SetFixedWidth(56)
        local empty=label(left,30,253,"",muted)
        empty:SetWide(305)
        local controls={}
        local buttons={}
        local function refresh()
            rows:Clear()
            local q=string.lower(search:GetValue() or "")
            for i,t in ipairs(sets[active]) do
                if string.find(string.lower(t[1]),q,1,true) then
                    local row=rows:AddLine(i,t[1],S.MusicPage(t[2]) and "Lien" or t[3] and "Radio" or "Fichier")
                    row.index=i
                    row:SetTooltip(t[2])
                    if i==pick then rows:SelectItem(row) end
                end
            end
            local none=#rows:GetLines()==0
            empty:SetVisible(none)
            empty:SetText(q~="" and "Aucun titre trouvé. Changez votre recherche." or "Liste vide. Ajoutez un titre depuis le catalogue.")
            for i,b in ipairs(buttons) do b.selected=i==active end
        end
        local function save()
            file.CreateDir("lp_sonorisation")
            local json=util.TableToJSON(sets)
            if json then file.Write(path,json) end
            if not json or file.Read(path,"DATA")~=json then
                notification.AddLegacy("Échec de l’enregistrement local.",NOTIFY_ERROR,4)
            end
            refresh()
        end
        rows.OnRowSelected=function(_,_,line) pick=line.index end
        search.OnChange=function() pick=nil refresh() end
        for i=1,4 do
            local id=i
            buttons[i]=button(left,16+(i-1)*84,47,78,"Liste "..i,rail,function()
                active,pick=id,nil
                search:SetText("")
                refresh()
            end)
        end
        local function move(delta)
            local set=sets[active]
            if not pick or not set[pick+delta] then return end
            set[pick],set[pick+delta]=set[pick+delta],set[pick]
            pick=pick+delta
            save()
        end
        controls.up=button(left,16,444,103,"Monter",rail,function() move(-1) end)
        controls.down=button(left,128,444,103,"Descendre",rail,function() move(1) end)
        controls.remove=button(left,240,444,106,"Retirer",red,function()
            local set,index=sets[active],pick
            if not index then return end
            local item=set[index]
            S.UI.confirm("Retirer "..item[1].." ?","Playlist", "Retirer",function()
                if IsValid(f) and set[index]==item then table.remove(set,index) pick=nil save() end
            end,"Annuler")
        end)
        for i,key in ipairs({"A","B"}) do
            local side=key
            controls[side]=button(left,16+(i-1)*170,493,160,"Préparer "..side,purple,function()
                if pick then prepare[side](sets[active][pick]) end
            end)
        end
        watch(function()
            controls.up:SetEnabled(pick~=nil and pick>1)
            controls.down:SetEnabled(pick~=nil and pick<#sets[active])
            for _,k in ipairs({"remove","A","B"}) do controls[k]:SetEnabled(pick~=nil) end
        end,5)
        label(right,16,12,"Ajouter à la liste sélectionnée",mint)
        local preset=widget(right,"DComboBox",16,47,330,32)
        preset:SetSortItems(false)
        preset:SetValue("Catalogue du serveur")
        for _,t in ipairs(S.Tracks) do preset:AddChoice(t[1],t) end
        local title=widget(right,"DTextEntry",16,96,330,32)
        title:SetPlaceholderText("Titre du morceau")
        local url=widget(right,"DTextEntry",16,142,330,32)
        url:SetPlaceholderText("MP3, radio HTTPS ou page musicale")
        local live=check(right,16,188,"Radio en direct",false)
        radioInput(url,live)
        preset.OnSelect=function(_,_,_,t)
            title:SetText(t[1]) url:SetText(t[2]) live:SetValue(t[3] and 1 or 0)
        end
        button(right,16,230,330,"Ajouter à cette liste",purple,function()
            local name,value=string.Trim(title:GetValue()),S.RadioURL(string.Trim(url:GetValue()))
            if S.IsFunRadio(value) then url:SetText(value) live:SetValue(1) end
            local _,page=S.MusicPage(value)
            local message=not page and not S.AudioFolder(value) and S.SourceError(value)
            if message then return notification.AddLegacy(message,NOTIFY_ERROR,4) end
            if name=="" or #name>160 or #sets[active]>=100 then
                return notification.AddLegacy("Saisissez un titre. Chaque liste contient au plus 100 entrées.",NOTIFY_ERROR,4)
            end
            search:SetText("")
            table.insert(sets[active],{name,page or value,not page and live:GetChecked() and value:sub(1,8)=="https://"})
            pick=#sets[active]
            save()
        end)
        label(right,16,296,"Préparer un titre pour le mix",mint)
        label(right,16,324,"Choisissez un titre, puis « Préparer A » ou « Préparer B ».",muted)
        button(right,16,360,330,"Ouvrir le mix DJ  ›",rail,function() show(1) end)
        refresh()
    end
    libraryPage(unpack(sections[5]))

    local lights,scenes=unpack(sections[2])
    label(lights,16,10,"Ambiance lumineuse",mint)
    local mode=widget(lights,"DComboBox",16,44,330,28)
    mode:SetSortItems(false)
    for _,name in ipairs(S.Scenes) do mode:AddChoice(name) end
    mode.OnSelect=function(_,i) send("scene",function() net.WriteUInt(i,3) end) end
    for i,k in ipairs({"BPM","Hue","Power","Speed","Fog"}) do slider(lights,49+42*i,k) end
    local react=button(lights,16,312,330,"",purple,action("react"))
    button(lights,16,356,160,"Recaler le tempo",purple,action("beat"))
    local burst=button(lights,186,356,160,"Bouffée • 2 s",purple,action("burst"))
    burst:SetTooltip("Déclencher les machines reliées et prêtes à émettre.")
    local taps={}
    button(lights,16,402,160,"Battre le rythme",purple,function()
        local t=RealTime()
        if #taps>0 and t-taps[#taps]>1.5 then taps={} end
        if #taps>0 and t-taps[#taps]<0.24 then return end
        taps[#taps+1]=t
        if #taps>6 then table.remove(taps,1) end
        if #taps>=2 then
            local bpm=math.Clamp(math.Round(60*(#taps-1)/(t-taps[1])),50,200)
            pending.BPM=nil
            send("fader",function() net.WriteString("BPM") net.WriteUInt(bpm,12) end)
            send("beat")
        end
    end)
    label(lights,188,408,"Un clic par temps",muted)
    local syncInfo=label(lights,16,452,"",mint)
    button(lights,16,502,330,"Gérer la fumée et les effets  ›",rail,function() show(11) end)
    local fogInfo=label(lights,16,477,"",muted)
    watch(function()
        mode:SetValue(d:GetScene())
        local active=d:GetReactive() and d:GetScene()~="Fixe"
        local clock=S.Clock(d)
        local bus=S.Audio[clock]
        local _,bpm,key=S.ShowBeat(d,CurTime())
        react.selected=d:GetReactive()
        react:SetText(d:GetReactive() and "Synchronisation musicale activée" or "Synchroniser avec la musique")
        syncInfo:SetText(not active and "Animation manuelle" or clock.LPProduct=="dmx" and "Reliez la DMX à une régie DJ" or
            not (bus and bus.signal) and "En attente de son dans le mix" or
            key and ("Mix • Grille "..key.." • "..math.Round(bpm).." BPM") or "Mix • Spectre et impacts • Tempo manuel")
        local ready,active,total=0,0,0
        local now=CurTime()
        for _,e in ipairs(S.Devices[d] or {}) do
            if IsValid(e) and e.LPKind=="fog" and e:GetDesk()==d then
                total=total+1
                if not S.FogBlock(e,d) then ready=ready+1 end
                if S.FogOutput(e,now)>0 then active=active+1 end
            end
        end
        fogInfo:SetText(total==0 and "Fumée • aucune machine reliée" or
            "Fumée • "..ready.." / "..total.." prêtes, "..active.." en émission")
        burst:SetEnabled(ready>0 and d:GetFogUntil()<=now)
    end,2)
    watch(function() black:SetText(d:GetBlackout() and "Rallumer" or "Noir total") end)
    label(scenes,16,10,"Ambiances enregistrées",mint)
    label(scenes,16,44,"Rappeler ou enregistrer une ambiance",muted)
    for i=1,6 do
        local slot=i
        local function command(op)
            flush()
            send(op,function() net.WriteUInt(slot,3) end)
        end
        local y=111+(slot-1)*54
        local recall=button(scenes,16,y,164,"",purple,function() command("recall") end)
        local function filled() return bit.band(d:GetMemoryMask(),2^(slot-1))~=0 end
        button(scenes,188,y,158,"Enregistrer",purple,function()
            if filled() then
                S.UI.confirm("Remplacer la mémoire "..slot.." ?","Régie LP","Remplacer",function() command("store") end,"Annuler")
            else command("store") end
        end)
        watch(function()
            recall:SetText((filled() and "Charger   " or "Libre   ")..slot)
            recall:SetEnabled(filled())
        end,2)
    end
    button(scenes,16,445,330,"Créer une boucle d’ambiances  ›",rail,function() show(6) end)
    button(scenes,16,485,330,"Ouvrir l’ingénieur lumière  ›",mint,function() flush() S.OpenLightProgram(d) end)
    local function showPage(left,right)
        local order,beats=S.ParseShow(d:GetSequencePlan())
        order,beats=order or "",beats or 8
        label(left,16,12,"Composer une boucle",mint)
        label(left,16,44,"Choisissez jusqu’à 16 ambiances.",muted)
        for i=1,6 do
            local slot=i
            local pad=button(left,16+((i-1)%3)*112,83+math.floor((i-1)/3)*44,106,"+ M"..i,purple,function()
                if #order<16 then order=order..slot end
            end)
            watch(function() pad:SetEnabled(bit.band(d:GetMemoryMask(),2^(slot-1))~=0) end,6)
        end
        label(left,16,188,"Ordre de passage",muted)
        local draft=label(left,16,216,"")
        button(left,16,255,160,"Retirer la dernière étape",rail,function() order=order:sub(1,-2) end)
        button(left,186,255,160,"Vider",rail,function() order="" end)
        label(left,16,315,"Durée de chaque étape")
        local duration=widget(left,"DComboBox",212,310,134,32)
        duration:SetSortItems(false)
        for _,n in ipairs({1,2,4,8,16,32,64}) do duration:AddChoice(n.." temps",n) end
        duration:SetValue(beats.." temps")
        duration.OnSelect=function(_,_,_,n) beats=n end
        local go=button(left,16,372,330,"Lancer en boucle",purple,function()
            flush()
            send("show",function() net.WriteString(order.."@"..beats) end)
        end)
        button(left,16,435,330,"Gérer les ambiances enregistrées  ›",rail,function() show(2) end)
        label(right,16,12,"Déroulé en salle",mint)
        local status=label(right,16,52,"")
        local grid=widget(right,"DPanel",16,98,330,180)
        grid.Paint=function(_,w,h)
            if not IsValid(d) then return end
            local plan=S.ParseShow(d:GetSequencePlan()) or ""
            for i=1,16 do
                local x,y=(i-1)%4*84,math.floor((i-1)/4)*46
                local active=i==d:GetShowStep()
                draw.RoundedBox(4,x,y,78,40,active and mint or ink)
                draw.SimpleText(i<=#plan and "M"..plan:sub(i,i) or "–","LP.Tag",x+39,y+20,active and ink or muted,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            end
        end
        local nextStep=label(right,16,301,"")
        local stop=button(right,16,372,330,"Arrêter et garder cette ambiance",red,action("endshow"))
        label(right,16,425,"La boucle joue même si vous fermez la régie.",muted)
        watch(function()
            draft:SetText(order=="" and "Enregistrez des mémoires dans Lumières." or order:gsub(".","%0  "))
            go:SetEnabled(#order>0)
            local index=d:GetShowStep()
            local plan=S.ParseShow(d:GetSequencePlan()) or ""
            stop:SetEnabled(index>0)
            status:SetText(index>0 and ("ÉTAPE "..index.." / "..#plan.."     •     "..d:GetScene()) or "À L’ARRÊT")
            nextStep:SetText(index>0 and string.format("Étape suivante dans %.1f s",math.max(0,d:GetStepEnd()-CurTime())) or "Prêt pour le lancement")
        end,6)
    end
    showPage(unpack(sections[6]))

    local function effectsPage(left,right)
        local function durations(box,x,y,w,choices,default)
            local menu=widget(box,"DComboBox",x,y,w,34)
            menu:SetSortItems(false)
            for _,seconds in ipairs(choices) do menu:AddChoice(seconds.." s",seconds) end
            menu:SetValue(default.." s")
            menu:SetTooltip("Durée du prochain tir")
            menu.OnSelect=function(_,_,_,seconds) default=seconds end
            return function() return default end
        end
        local function timer(kind,seconds,e)
            flush()
            send("effectTimer",function()
                net.WriteUInt(S.LightTrackByKind[kind],4)
                net.WriteUInt(seconds,6)
                net.WriteBool(e~=nil)
                if e then net.WriteEntity(e) end
            end)
        end
        label(left,16,12,"Fumée",mint)
        local mode=button(left,202,9,144,"",rail,function()
            flush()
            send("fogMode",function() net.WriteBool(not S.FogTimed(d)) end)
        end)
        mode:SetTall(29)
        local continuous=slider(left,46,"Fog",nil,nil,{x=16,w=330,label="Débit continu (%)"}).widget
        local timedNote=label(left,16,51,"Débit réglable par machine.",muted)
        local fogSeconds=durations(left,16,92,73,{2,5,10,15,20,30,45,60},5)
        local allBurst=button(left,96,92,143,"Lancer toutes",purple,function() timer("fog",fogSeconds()) end)
        local allStop=button(left,246,92,100,"Stop tirs",rail,function() timer("fog",0) end)
        local fogSummary=label(left,16,136,"",muted)
        local list=widget(left,"DScrollPanel",16,170,330,321)
        U.scroll(list)
        label(left,16,505,"Pour remplir, coupez la machine et approchez-vous.",muted)
        local function fogTarget(e)
            return IsValid(e) and e.LPKind=="fog" and e:GetDesk()==d
        end
        local function setFog(e,key,value)
            if not fogTarget(e) then return end
            send("patch",function()
                net.WriteEntity(e) net.WriteUInt(0,4)
                net.WriteString(key) net.WriteInt(value,12)
            end)
        end
        local fogRows={}
        local function fogRow(e)
            local row=vgui.Create("DPanel",list:GetCanvas())
            row:Dock(TOP)
            row:DockMargin(0,0,0,8)
            row:SetSize(320,142)
            row.Paint=function(_,w,h) draw.RoundedBox(6,0,0,w,h,ink) end
            local name="#"..e:EntIndex().." · "..S.Product(e).ref
            local heading=label(row,12,4,U.fit(name,"LP.Button",191),mint)
            heading:SetWide(191)
            heading:SetTooltip(name)
            local liquid=label(row,208,4,"",muted)
            liquid:SetWide(99)
            liquid:SetContentAlignment(6)
            local status=label(row,12,27,"",muted)
            local trim=slider(row,53,"Trim",function(_,value)
                pending[e]=function() setFog(e,"Trim",value) end
            end,S.PatchRanges.Trim,{x=12,w=295,label="Débit (%)"})
            trim.sync(e:GetTrim(),true)
            local mute=button(row,12,98,94,"Couper",rail,function()
                flush()
                if fogTarget(e) then setFog(e,"Muted",e:GetMuted() and 0 or 1) end
            end)
            local fire=button(row,113,98,94,"Tirer",purple,function()
                if not fogTarget(e) then return end
                timer("fog",S.EffectTimeLeft(e,d,CurTime())>0 and 0 or fogSeconds(),e)
            end)
            local refill=button(row,214,98,93,"Remplir",rail,function()
                flush()
                if fogTarget(e) then send("fogRefill",function() net.WriteEntity(e) end) end
            end)
            return {device=e,status=status,liquid=liquid,trim=trim,mute=mute,fire=fire,refill=refill}
        end

        label(right,16,12,"Lasers, flashs et effets de scène",mint)
        local families={"laser","strobe","confetti","flame","sparks"}
        local fxList=widget(right,"DListView",16,45,330,147)
        fxList:SetMultiSelect(false)
        fxList:AddColumn("Famille")
        fxList:AddColumn("Reliés"):SetFixedWidth(57)
        fxList:AddColumn("Prêts"):SetFixedWidth(53)
        local fxRows={}
        local family="laser"
        for _,kind in ipairs(families) do
            local track=S.LightTracks[S.LightTrackByKind[kind]]
            local line=fxList:AddLine(track.name,"0","0")
            line.kind=kind
            fxRows[kind]=line
        end
        fxList.OnRowSelected=function(_,_,line) family=line.kind end
        fxList:SelectItem(fxRows[family])
        local familyLabel=label(right,16,203,"",mint)
        local levels={}
        for i,value in ipairs({0,25,50,75,100}) do
            local level=value
            levels[i]=button(right,16+(i-1)*67,232,62,level.." %",rail,function()
                local track=S.LightTrackByKind[family]
                send("lightDirect",function() net.WriteUInt(track,4) net.WriteUInt(level,7) end)
            end)
        end
        label(right,16,292,"Tirs minutés",mint)
        local fxSeconds=durations(right,246,284,100,{1,2,3,5,10,15,20,30},2)
        local triggers={}
        for i,kind in ipairs({"confetti","flame","sparks"}) do
            local y=330+(i-1)*48
            local name=S.LightTracks[S.LightTrackByKind[kind]].name
            label(right,16,y+5,name)
            local start=button(right,126,y,112,"Lancer",purple,function() timer(kind,fxSeconds()) end)
            local stop=button(right,246,y,100,"Stop",rail,function() timer(kind,0) end)
            start:SetTooltip("Lancer · "..name)
            stop:SetTooltip("Arrêter les tirs · "..name)
            triggers[kind]={start=start,stop=stop}
        end
        button(right,16,494,330,"Ingénieur lumière",rail,function() flush() S.OpenLightProgram(d) end)

        local previousMachines={}
        watch(function()
            local machines,counts,ready,running={},{},{},{}
            local now=CurTime()
            for _,e in ipairs(S.Devices[d] or {}) do
                if IsValid(e) and e:GetDesk()==d then
                    local kind=e.LPKind
                    if kind=="fog" then machines[#machines+1]=e
                    elseif fxRows[kind] then
                        counts[kind]=(counts[kind] or 0)+1
                        if S.StageFXReady(e,d) then ready[kind]=(ready[kind] or 0)+1 end
                        if triggers[kind] then running[kind]=math.max(running[kind] or 0,S.EffectTimeLeft(e,d,now)) end
                    end
                end
            end
            table.sort(machines,function(a,b) return a:EntIndex()<b:EntIndex() end)
            local changed=#machines~=#previousMachines
            for i,e in ipairs(machines) do
                if previousMachines[i]~=e then changed=true break end
            end
            if changed then
                previousMachines=machines
                flush()
                list:Clear()
                fogRows={}
                for _,e in ipairs(machines) do fogRows[#fogRows+1]=fogRow(e) end
            end
            local fogReady,fogRunning=0,0
            local eye=EyePos()
            for _,row in ipairs(fogRows) do
                local e=row.device
                local state,blocked=S.FogStatus(e,now)
                local remaining=S.EffectTimeLeft(e,d,now)
                if remaining>0 then fogRunning=fogRunning+1 state="Tir · "..math.ceil(remaining).." s"
                elseif not blocked then fogReady=fogReady+1 end
                local reserve=e:GetReserve()
                local close=eye:DistToSqr(e:WorldSpaceCenter())<=S.RefillRange^2
                row.status:SetText(state)
                row.liquid:SetText("Liquide "..reserve.." %")
                row.liquid:SetTextColor(reserve==0 and overload or reserve<=25 and amber or muted)
                row.trim.sync(e:GetTrim())
                row.mute:SetText(e:GetMuted() and "Réactiver" or "Couper")
                row.fire:SetEnabled(remaining>0 or not blocked)
                row.fire:SetText(remaining>0 and ("Stop · "..math.ceil(remaining).." s") or "Tirer")
                row.refill:SetEnabled(close and reserve<100)
                row.refill:SetText(reserve==100 and "Plein" or "Remplir")
                row.refill:SetTooltip(close and "Coupez la machine avant le plein." or "Approchez-vous de cette machine pour la remplir.")
            end
            local _,programmed=S.LightCue(d,"fog",now)
            local timed=S.FogTimed(d)
            mode:SetText(timed and "Passer en continu" or "Passer en minuté")
            continuous:SetVisible(not timed)
            timedNote:SetVisible(timed)
            fogSummary:SetText(#machines==0 and "Relie une machine à cette régie avec E." or programmed and
                "La chronologie pilote aussi la fumée." or fogReady.." prêtes · "..fogRunning.." en tir")
            allBurst:SetEnabled(fogReady>0)
            allStop:SetEnabled(fogRunning>0)

            for kind,line in pairs(fxRows) do
                line:SetColumnText(2,tostring(counts[kind] or 0))
                line:SetColumnText(3,tostring(ready[kind] or 0))
            end
            for kind,buttons in pairs(triggers) do
                local remaining=running[kind] or 0
                buttons.start:SetEnabled(remaining==0 and (ready[kind] or 0)>0)
                buttons.start:SetText(remaining>0 and ("En tir · "..math.ceil(remaining).." s") or "Lancer")
                buttons.stop:SetEnabled(remaining>0)
            end
            for _,b in ipairs(levels) do b:SetEnabled((counts[family] or 0)>0) end
            familyLabel:SetText("Niveau de la famille • "..S.LightTracks[S.LightTrackByKind[family]].name)
        end,11)
    end
    effectsPage(unpack(sections[11]))

    local function zone(box,y,i)
        label(box,16,y,S.Zones[i],mint)
        local state=label(box,16,y+27,"")
        local route=widget(box,"DComboBox",16,y+61,180,32)
        route:SetSortItems(false)
        for _,name in ipairs(S.Routes) do route:AddChoice(name) end
        local function setting(k,v)
            send("fader",function() net.WriteString(k..i) net.WriteUInt(v,12) end)
        end
        route.OnSelect=function(_,choice) setting("ZoneRoute",choice) end
        local mute=button(box,205,y+60,141,"COUPER",red,function()
            setting("ZoneMute",1-d["GetZoneMute"..i](d))
        end)
        slider(box,y+105,"ZoneLevel"..i)
        local hint=label(box,16,y+151,"")
        watch(function()
            local speakers,subs=0,0
            for _,e in ipairs(S.Devices[d] or {}) do
                if IsValid(e) and e:GetDesk()==d and e:GetSoundZone()==i and not e:GetMuted() and e:GetTrim()>0 then
                    if e.LPKind=="speaker" then speakers=speakers+1 end
                    if e.LPKind=="sub" then subs=subs+1 end
                end
            end
            local off=d["GetZoneMute"..i](d)==1
            local mode=d["GetZoneRoute"..i](d)
            state:SetText(speakers..(speakers>1 and " enceintes" or " enceinte").."  /  "..subs..(subs>1 and " caissons" or " caisson")..(off and "   •   COUPÉ" or ""))
            route:SetValue(S.Routes[mode] or "")
            mute:SetText(off and "RÉACTIVER" or "COUPER")
            hint:SetText(speakers+subs==0 and "Aucun appareil dans cette zone" or
                mode==1 and "Suit le fondu A / B et reçoit la vidéo." or "Sortie directe, indépendante du fondu.")
        end,4)
    end
    for i=1,4 do zone(sections[4][i%2==1 and 1 or 2],16+(i>2 and 206 or 0),i) end
    button(sections[4][1],16,429,330,"Affecter des enceintes aux zones  ›",rail,function() show(3) end)
    local routeHint=label(sections[4][2],16,435,"Les sorties directes contournent le fondu.",muted)
    routeHint:SetTooltip("Coupez la zone avant de préparer une nouvelle piste sur sa platine.")

    local rack,edit=unpack(sections[3])
    label(rack,16,10,"Appareils reliés",mint)
    local list=widget(rack,"DListView",16,42,330,294)
    list:SetMultiSelect(false)
    list:AddColumn("N°"):SetFixedWidth(40)
    list:AddColumn("Appareil")
    list:AddColumn("Groupe"):SetFixedWidth(53)
    list:AddColumn("État"):SetFixedWidth(49)
    label(rack,16,345,"Régler tout un groupe",mint)
    local target,bank = nil,1
    local controls={}
    local title=label(edit,16,10,"",mint)
    local info=label(edit,16,36,"")
    local function patch(k,v,queued)
        local e,g=target,bank
        local function dispatch()
            if g==0 and not IsValid(e) then return end
            send("patch",function()
                net.WriteEntity(e or NULL)
                net.WriteUInt(g,4)
                net.WriteString(k)
                net.WriteInt(v,12)
            end)
        end
        if queued then pending["patch"..k]=dispatch else dispatch() end
    end
    for i,k in ipairs(S.PatchKeys) do controls[k]=slider(edit,27+i*44,k,patch) end
    controls.Address=slider(edit,483,"Address",patch)
    local assignment=widget(edit,"DComboBox",16,174,330,32)
    assignment:SetSortItems(false)
    for i,name in ipairs(S.Zones) do assignment:AddChoice("Zone "..i.."  •  "..name) end
    assignment.OnSelect=function(_,n) patch("SoundZone",n) end
    local function toggle(x,y,w,name,k,v)
        return button(edit,x,y,w,name,purple,function() patch(k,v) end)
    end
    local enable=toggle(16,299,160,"ACTIVER","Muted",0)
    local disable=toggle(186,299,160,"COUPER","Muted",1)
    local fixed=toggle(16,346,160,"VISÉE FIXE","LockedAim",1)
    local auto=toggle(186,346,160,"BALAYAGE","LockedAim",0)
    local note=label(edit,16,402,"",muted)
    local hint=label(edit,16,485,"",muted)
    local buttons={}
    local members=widget(edit,"DListView",16,42,330,145)
    members:SetMultiSelect(false)
    members:AddColumn("N°"):SetFixedWidth(44)
    members:AddColumn("Appareil du groupe")
    members:AddColumn("État"):SetFixedWidth(58)
    local highlight=Color(30,65,68)
    local function deviceState(e)
        return not S.On(e) and "0 W" or e:GetMuted() and "OFF" or e:GetTrim().."%"
    end
    -- Conserver le tri et le défilement tant que les mêmes entités sont présentes.
    local function updateRows(view,items,all)
        local old=view.lpDevices or {}
        local changed=#old~=#items
        if not changed then
            for i,e in ipairs(items) do
                if old[i]~=e or not IsValid(old[i]) then changed=true break end
            end
        end
        if changed then
            view:Clear()
            view.lpDevices=items
            for _,e in ipairs(items) do
                local row
                if all then
                    row=view:AddLine(e:EntIndex(),S.Product(e).ref,"","")
                    local original=row.Paint
                    row.Paint=function(self,w,h)
                        if bank>0 and IsValid(e) and e:GetBank()==bank then
                            draw.RoundedBox(2,0,0,w,h,self:IsHovered() and rail or highlight)
                            draw.RoundedBox(0,0,0,3,h,mint)
                        else original(self,w,h) end
                    end
                else
                    row=view:AddLine(e:EntIndex(),S.Product(e).ref,"")
                end
                row.device=e
                row:SetTooltip(S.Description(S.Product(e)))
            end
        end
        for _,line in ipairs(view:GetLines()) do
            local e=line.device
            if IsValid(e) then
                if all then line:SetColumnText(3,"G"..e:GetBank()) end
                line:SetColumnText(all and 4 or 3,deviceState(e))
                if all and changed and bank==0 and e==target then line:SetSelected(true) end
            end
        end
    end
    local function byNumber(a,b) return a:EntIndex()<b:EntIndex() end
    local function refresh(force)
        local items,counts,selected={},{},{}
        local light,aim,audio
        for _,e in ipairs(S.Devices[d] or {}) do
            if IsValid(e) and e:GetDesk()==d then items[#items+1]=e end
        end
        table.sort(items,byNumber)
        for _,e in ipairs(items) do
            local g=e:GetBank()
            counts[g]=(counts[g] or 0)+1
            if (bank==0 and e==target) or (bank>0 and g==bank) then
                selected[#selected+1]=e
                if S.IsLight(e) then light=light or e elseif S.IsAudio(e) then audio=audio or e end
                if e.LPKind=="head" or e.LPKind=="laser" then aim=aim or e end
            end
        end
        local first,n,group=selected[1],#selected,bank>0
        updateRows(list,items,true)
        for g,b in ipairs(buttons) do
            local count=counts[g] or 0
            if b.lpCount~=count then
                b:SetText("G"..g.."   ·   "..count)
                b.lpCount=count
            end
            b.selected=g==bank
            b:SetTextColor(b.selected and mint or count==0 and muted or text)
        end
        info:SetVisible(not group or n==0)
        members:SetVisible(group and n>0)
        if group then
            title:SetText("GROUPE  G"..bank.."     /     "..n..(n==1 and " APPAREIL" or " APPAREILS"))
            info:SetText(n==0 and "Aucun appareil dans ce groupe." or "")
            members:SetTall(aim and 143 or light and 189 or 235)
            updateRows(members,selected,false)
        else
            title:SetText(first and S.Product(first).ref.."  •  #"..first:EntIndex() or "Appareil retiré")
            info:SetText(first and "Groupe G"..first:GetBank().."    /    "..deviceState(first) or "")
        end
        controls.Trim.widget.lpLabel=not group and first and first.LPKind=="mic" and "Portée du micro (%)" or nil
        local y=aim and 195 or light and 241 or 287
        for i,k in ipairs(S.PatchKeys) do
            local c=controls[k]
            local ref=first
            if k=="Bank" and group then ref=nil end
            if k=="AimPan" or k=="AimTilt" then ref=aim end
            if k=="Tint" then ref=light end
            c.widget:SetVisible(ref~=nil)
            if ref then
                c.widget:SetPos(16,group and y or 27+i*44)
                y=y+42
                c.sync(ref["Get"..k](ref),force)
            end
        end
        controls.Address.widget:SetVisible(not group and light~=nil)
        if not group and light then controls.Address.sync(light:GetAddress(),force) end
        assignment:SetVisible(audio~=nil and not group)
        if audio and not group then
            local z=audio:GetSoundZone()
            assignment:SetValue("Zone "..z.."  •  "..(S.Zones[z] or ""))
        end
        enable:SetVisible(n>0)
        disable:SetVisible(n>0)
        enable:SetPos(16,group and 370 or 299)
        disable:SetPos(186,group and 370 or 299)
        fixed:SetPos(16,group and 413 or 346)
        auto:SetPos(186,group and 413 or 346)
        fixed:SetVisible(aim~=nil)
        auto:SetVisible(aim~=nil)
        fixed.selected=aim and aim:GetLockedAim()
        auto.selected=aim and not aim:GetLockedAim()
        note:SetPos(16,group and 462 or 402)
        hint:SetVisible(group)
        if group then
            note:SetText(first and "Niveau affiché selon l’appareil #"..first:EntIndex().."." or "Sélectionnez un appareil dans la liste de gauche,")
            hint:SetText(first and "Cliquez sur une ligne pour régler un seul appareil." or "puis réglez son groupe sur G"..bank..".")
        else
            note:SetText(aim and "Pan et inclinaison pilotent lyres et lasers." or "")
        end
    end
    local function selectDevice(view,id,line)
        flush()
        target,bank=line.device,0
        refresh(true)
    end
    list.OnRowSelected=selectDevice
    members.OnRowSelected=function(view,id,line)
        list:ClearSelection()
        for _,row in ipairs(list:GetLines()) do
            if row.device==line.device then row:SetSelected(true) break end
        end
        selectDevice(view,id,line)
        view:ClearSelection()
    end
    for i=1,8 do
        local g=i
        buttons[g]=button(rack,16+((g-1)%4)*84,373+math.floor((g-1)/4)*43,77,"G"..g,purple,function()
            flush()
            list:ClearSelection()
            target,bank=nil,g
            refresh(true)
        end)
    end
    label(rack,16,464,"Groupe  ·  Nombre d’appareils reliés",muted)
    watch(function() refresh(false) end,3)
    if not dmx then
        local left,right=unpack(sections[10])
        local mic,prior,signature,wedge,lastWedge
        label(left,16,12,"Entrées micro",mint)
        local hint=label(left,16,36,"Reliez un micro à cette régie avec E.",muted)
        local rows=widget(left,"DListView",16,63,330,116)
        rows:SetMultiSelect(false)
        rows:AddColumn("Micro")
        rows:AddColumn("État"):SetFixedWidth(87)
        rows:AddColumn("Volume"):SetFixedWidth(62)
        local who=label(left,16,186,"Aucun micro relié",mint)
        local user=label(left,16,209,"",muted)
        local function patch(target,k,v,queued,src)
            if not IsValid(target) then return end
            local function apply()
                if not IsValid(target) or target:GetDesk()~=d then return end
                send("patch",function()
                    net.WriteEntity(target) net.WriteUInt(0,4)
                    net.WriteString(k) net.WriteInt(v,12)
                    if src then net.WriteEntity(src) end
                end)
            end
            if queued then pending["voice"..k]=apply else flush() apply() end
        end
        local function change(k,v,q) patch(mic,k,v,q) end
        local function fold(k,v,q) patch(wedge,k,v,q) end
        local presets=widget(left,"DComboBox",16,238,330,30)
        presets:SetValue("Choisir un préréglage…")
        for i,preset in ipairs(S.VoicePresets) do presets:AddChoice(preset[1],i) end
        presets.OnSelect=function(_,_,_,i) change("PresetVoice",i) end
        local volume=slider(left,278,"MicLevel",change,{0,100,100,"Volume de cette voix (%)"})
        local db=slider(left,321,"VoiceDB",change,S.VoiceControls.VoiceDB)
        local reach=slider(left,364,"Trim",change,{0,100,100,"Portée du micro (%)"})
        local cut=slider(left,407,"VoiceCut",change,{0,100,0,"Baisse musicale pour ce micro (%)"})
        local mute=button(left,16,454,103,"Couper",red,function()
            if IsValid(mic) then change("Muted",mic:GetMuted() and 0 or 1) end
        end)
        local priority=button(left,125,454,108,"Prioritaire",rail,function()
            if IsValid(mic) then change("VoicePriority",1-mic:GetVoicePriority()) end
        end)
        priority:SetTooltip("Quand ce micro parle, les voix secondaires passent à 32 %.")
        local safe=button(left,239,454,107,"Assistance",rail,function()
            if IsValid(mic) then change("VoiceSafe",1-mic:GetVoiceSafe()) end
        end)
        safe:SetTooltip("Atténue les pics et les micros trop proches d’une enceinte.")
        local inherit=button(left,16,496,161,"Suivre la régie",rail,function() change("VoiceCut",101) end)
        inherit:SetTooltip("Appliquer la baisse musicale générale à cette entrée.")
        local battery=button(left,185,496,161,"Changer les piles",rail,function() change("Battery",1) end)
        battery:SetTooltip("Fermez le micro HF avant le remplacement.")
        rows.OnRowSelected=function(_,_,line)
            flush()
            mic=line.device
        end
        label(right,16,12,"Sortie des micros",mint)
        slider(right,42,"MicMaster")
        slider(right,86,"MicDuck")
        local activity=label(right,16,128,"",muted)
        local meter=widget(right,"DPanel",16,155,330,18)
        meter.Paint=function(_,w,h)
            local p=IsValid(mic) and mic:GetAnnouncer()
            local amount=IsValid(p) and p:IsSpeaking() and math.Clamp(p:VoiceVolume()*S.InputGain(mic),0,1) or 0
            for i=1,30 do
                draw.RoundedBox(2,(i-1)*11,0,9,h,amount*30>=i and (i>26 and overload or mint) or rail)
            end
        end
        local level=label(right,16,178,"",muted)
        local advice=label(right,16,201,"",amber)
        label(right,16,242,"Retours de scène  /  Wedge 12",mint)
        local outputs=widget(right,"DComboBox",16,271,330,30)
        outputs.OnSelect=function(_,_,_,e) flush() wedge=e end
        local focus=button(right,16,312,218,"Affecter le micro choisi",purple,function()
            if IsValid(mic) then patch(wedge,"FoldSource",1,false,mic) end
        end)
        local all=button(right,242,312,104,"Tous",rail,function() fold("FoldSource",0) end)
        all:SetTooltip("Traiter toutes les voix avec le curseur Autres micros.")
        local music=slider(right,356,"FoldMusic",fold,S.FoldControls.FoldMusic)
        local voice=slider(right,400,"FoldVoice",fold,S.FoldControls.FoldVoice)
        local others=slider(right,444,"FoldOther",fold,S.FoldControls.FoldOther)
        local routing=label(right,16,490,"",muted)
        local routeHint=label(right,16,512,"",muted)
        local function state(m)
            if not S.On(m) or not S.On(d) then return "Sans courant" end
            if m.LPProduct=="voxhf" and m:GetReserve()==0 then return "Pile vide" end
            if m:GetMuted() or m:GetTrim()==0 or d:GetMaster()==0 or S.MicGain(d,m)==0 then return "Coupé" end
            if not IsValid(m:GetAnnouncer()) then return "Fermé" end
            return m:GetVoiceLive() and "LIVE" or "Ouvert"
        end
        local lastList
        watch(function()
            local inputs,wedges={},{}
            local speakers=0
            for _,e in ipairs(S.Devices[d] or {}) do
                if IsValid(e) and e:GetDesk()==d then
                    if e.LPKind=="mic" then inputs[#inputs+1]=e end
                    if e.LPProduct=="retour" then wedges[#wedges+1]=e end
                    if e.LPKind=="speaker" and S.On(e) and not e:GetMuted() and e:GetTrim()>0 then speakers=speakers+1 end
                end
            end
            local function changed(old,list)
                if not old or #old~=#list then return true end
                for i,e in ipairs(list) do if old[i]~=e then return true end end
            end
            table.sort(inputs,byNumber)
            table.sort(wedges,byNumber)
            if changed(lastList,wedges) then
                lastList=wedges
                outputs:Clear()
                if not IsValid(wedge) or wedge:GetDesk()~=d then wedge=wedges[1] end
                for _,e in ipairs(wedges) do outputs:AddChoice("#"..e:EntIndex().."  "..S.Product(e).ref,e,e==wedge) end
                if not wedge then outputs:SetValue("Aucun retour relié") end
            end
            if changed(signature,inputs) then
                signature=inputs
                rows:Clear()
                if not IsValid(mic) or mic:GetDesk()~=d then mic=inputs[1] end
                for _,e in ipairs(inputs) do
                    local line=rows:AddLine("#"..e:EntIndex().."  "..S.Product(e).ref,"","")
                    line.device=e
                    line:SetSelected(e==mic)
                end
            end
            for _,line in ipairs(rows:GetLines()) do
                local e=line.device
                if IsValid(e) then
                    line:SetColumnText(2,state(e))
                    line:SetColumnText(3,e:GetMicLevel().." %")
                end
            end
            local ok=IsValid(mic) and mic:GetDesk()==d
            local has=IsValid(wedge) and wedge:GetDesk()==d
            for _,b in ipairs({volume.widget,db.widget,reach.widget,cut.widget,mute,priority,safe,inherit,presets}) do b:SetVisible(ok) end
            for _,b in ipairs({music.widget,voice.widget,others.widget,focus,all}) do b:SetVisible(has) end
            focus:SetEnabled(ok)
            battery:SetVisible(ok and mic.LPProduct=="voxhf")
            activity:SetText("Musique réduite de "..math.Round((d.lpDucking or 0)*100).." %   •   "..speakers.." enceinte(s) active(s)")
            hint:SetText(ok and "Sélectionnez une voix pour régler son mix." or "Reliez un micro à cette régie avec E.")
            if ok then
                if prior~=mic then presets:SetValue("Choisir un préréglage…") end
                volume.sync(mic:GetMicLevel(),prior~=mic)
                db.sync(mic:GetVoiceDB(),prior~=mic)
                reach.sync(mic:GetTrim(),prior~=mic)
                local follows=mic:GetVoiceCut()==101
                cut.sync(follows and d:GetMicDuck() or mic:GetVoiceCut(),prior~=mic)
                inherit.selected=follows
                priority.selected=mic:GetVoicePriority()==1
                safe.selected=mic:GetVoiceSafe()==1
                local p=mic:GetAnnouncer()
                local hf=mic.LPProduct=="voxhf"
                local holder=hf and mic:GetHolder() or p
                local signal=hf and IsValid(holder) and S.HFSignal(mic,holder)
                who:SetText("#"..mic:EntIndex().."  "..state(mic).."  •  "..U.fit(IsValid(holder) and holder:Nick() or S.Product(mic).ref,"LP.Button",192))
                user:SetText(hf and ("Pile "..mic:GetReserve().." %   •   "..(signal and "Signal HF "..math.Round(signal*100).." %" or "Micro au récepteur")) or "Micro sur pied  •  E pour ouvrir ou fermer")
                battery:SetEnabled(not IsValid(p))
                mute:SetText(mic:GetMuted() and "Réactiver" or "Couper")
                local peak=IsValid(p) and p:IsSpeaking() and p:VoiceVolume()*S.InputGain(mic) or 0
                level:SetText("Entrée "..math.Round(peak*100).." %   •   Gain demandé "..math.Round(S.MicGain(d,mic)*100).." %")
                if mic:GetVoiceLive() then
                    hint:SetText(mic:GetVoiceReceived() and "Voix reçue par au moins un autre joueur." or mic:GetVoiceRouted() and "Relais autorisé • réception non confirmée." or "Aucun relais • vérifiez la portée et les zones.")
                end
                advice:SetText(speakers==0 and "Reliez ou rallumez une enceinte." or hf and mic:GetReserve()<10 and "Piles faibles • fermez le micro pour les changer." or signal and signal<.5 and "Rapprochez le micro du récepteur." or IsValid(p) and p:IsSpeaking() and mic.lpRisk and "Risque de larsen • éloignez le micro." or peak>.92 and "Niveau élevé • réduisez le gain." or "La voix reste limitée au volume du joueur.")
            else
                who:SetText("Aucun micro relié")
                user:SetText("Porte-bloc → Ajouter du matériel → Micros")
                level:SetText("") advice:SetText("")
            end
            if has then
                local src=wedge:GetFoldSource()
                local assigned=IsValid(src) and src:GetDesk()==d
                music.sync(wedge:GetFoldMusic(),lastWedge~=wedge)
                voice.sync(wedge:GetFoldVoice(),lastWedge~=wedge)
                voice.widget:SetVisible(assigned)
                others.sync(wedge:GetFoldOther(),lastWedge~=wedge)
                others.widget.lpLabel=assigned and "Autres micros (%)" or "Toutes les voix (%)"
                routing:SetText(assigned and "Micro affecté au retour  •  #"..src:EntIndex() or "Toutes les voix ont le même niveau.")
                routeHint:SetText("Le vocal natif ne renvoie pas votre propre voix.")
            else
                routing:SetText("Ajoutez un Wedge 12 dans Son puis reliez-le.")
                routeHint:SetText("Réglez sa musique et ses voix séparément.")
            end
            prior,lastWedge=mic,wedge
        end,10)
    end
    if S.PaintVisual then
        local left,right=unpack(sections[9])
        local mode,target,signature="auto",nil,nil
        local preview,started=false,0
        local choices={}
        label(left,16,14,"Écrans à utiliser",mint)
        local dest=widget(left,"DComboBox",16,45,330,34)
        dest:SetSortItems(false)
        dest.OnSelect=function(_,_,_,e) target=e or nil end
        local status=label(left,16,86,"",muted)
        label(left,16,128,"Contenu à diffuser",mint)
        local input=widget(left,"DTextEntry",16,338,330,36)
        local help=label(left,16,382,"",muted)
        local hint=label(left,16,409,"",muted)
        local videoSound=check(left,16,407,"Envoyer le son au mixeur",false)
        videoSound:SetTooltip("Utilisez un MP4 ou WebM de la médiathèque publique autorisée.")
        local feedback=label(left,16,447,"",amber)
        local hosts={}
        for host,allowed in pairs(S.MediaHosts) do if allowed then hosts[#hosts+1]=host end end
        table.sort(hosts)
        local hostTip="Hébergeurs autorisés • "..table.concat(hosts,", ")
        local entries={}
        local function selectMode(m)
            if preview then S.ReleaseVisualPreview(mode,preview,started) end
            entries[mode]=input:GetValue()
            mode=m
            preview=false
            local file=m=="image" or m=="video"
            input:SetVisible(file or m=="title")
            input:SetTooltip(m=="video" and "YouTube et Twitch • "..hostTip or file and hostTip or "Texte court • 96 octets maximum")
            input:SetText(entries[m] or "")
            input:SetPlaceholderText(m=="video" and "YouTube, Twitch ou vidéo HTTPS directe" or file and "https://…  •  lien direct vers le fichier" or "Nom de la soirée, annonce…")
            for key,b in pairs(choices) do b.selected=key==m b:SetTextColor(b.selected and mint or text) end
            help:SetText(({auto="Réagit à la musique si la synchro est active.",wave="Une vague animée au tempo de la régie.",rainbow="Un dégradé qui évolue au fil des temps.",solid="Réglez la teinte dans Lumières ou Appareils.",black="Masque uniquement les écrans choisis.",title="Votre texte sur un fond coloré animé.",image="Image directe • PNG, JPG ou WebP.",video="WebM, MP4 ou lecteur en ligne."})[m])
            hint:SetVisible(m~="video")
            videoSound:SetVisible(m=="video")
            hint:SetText(file and "Survolez le champ pour voir les domaines admis." or "Les lumières et la musique restent actives.")
        end
        for i,k in ipairs({"auto","wave","rainbow","solid","title","black","image","video"}) do
            local key=k
            choices[k]=button(left,16+(i-1)%2*169,163+math.floor((i-1)/2)*41,161,S.VisualNames[k],rail,function() selectMode(key) end)
        end
        selectMode("auto")
        local function value() return string.Trim(input:GetValue()) end
        local apply=button(left,16,493,330,"Diffuser sur les écrans",mint,function()
            local v=value()
            if S.VisualError(mode,v) or (target and (not IsValid(target) or target:GetDesk()~=d)) then return end
            local withSound=mode=="video" and S.VideoAudioAllowed(v) and videoSound:GetChecked()
            send(withSound and "visualSound" or "visual",function()
                net.WriteUInt(target and target:EntIndex() or 0,16)
                net.WriteString(mode) net.WriteString(v)
            end)
        end)
        label(right,16,14,"Aperçu privé",mint)
        local monitor=widget(right,"DPanel",16,47,330,186)
        local checkMedia=button(right,16,245,174,"Tester en privé",rail,function()
            if preview then S.ReleaseVisualPreview(mode,preview,started) end
            preview=value() started=CurTime()
        end)
        local openProvider=button(right,198,245,148,"Ouvrir sur YouTube",rail,function()
            local _,page=S.MusicPage(value())
            if page then gui.OpenURL(page) end
        end)
        openProvider:SetVisible(false)
        local info=label(right,16,287,"",muted)
        monitor.Paint=function(_,w,h)
            if not IsValid(d) then return end
            local v=value()
            local file=mode=="image" or mode=="video"
            if S.VisualError(mode,v) or (file and preview~=v) then
                draw.RoundedBox(6,0,0,w,h,ink)
                draw.SimpleText(file and "Testez le lien avant de diffuser" or "Saisissez votre texte","LP.Body",w/2,h/2,muted,1,1)
            elseif mode=="auto" then
                draw.RoundedBox(6,0,0,w,h,ink)
                local audio=S.Audio[S.Clock(d)]
                for i=0,23 do
                    local height=math.max(4,h*S.WallBand(audio,i,24))
                    surface.SetDrawColor(HSVToColor((d:GetHue()+i*9)%360,.8,1))
                    surface.DrawRect(i*w/24,h-height,12,height)
                end
            else
                S.PaintVisual(mode,v,started,d,0,0,w,h,1,d:GetHue(),true)
            end
        end
        label(right,16,328,"À l’affiche",mint)
        local rows=widget(right,"DListView",16,360,330,165)
        rows:AddColumn("Écran")
        rows:AddColumn("Contenu")
        watch(function()
            local screens,keys={},{}
            for _,e in ipairs(S.Devices[d] or {}) do
                if IsValid(e) and e.LPKind=="ledwall" and e:GetDesk()==d then
                    screens[#screens+1]=e
                    keys[#keys+1]=e:EntIndex()..":"..S.VisualState(e)
                end
            end
            local sig=table.concat(keys,",")
            if sig~=signature then
                signature=sig
                if target and (not IsValid(target) or target:GetDesk()~=d) then target=nil end
                dest:Clear() rows:Clear()
                dest:AddChoice("Tous les écrans ("..#screens..")",false,not target)
                for _,e in ipairs(screens) do
                    local name="#"..e:EntIndex().."  "..S.Product(e).ref
                    dest:AddChoice(name,e,target==e)
                    rows:AddLine(name,S.VisualNames[S.VisualState(e)] or "—")
                end
            end
            local err=S.VisualError(mode,value())
            local withSound=mode=="video" and S.VideoAudioAllowed(value())
            local soundDesk=S.VideoDesk(d)
            local canSendSound=withSound and IsValid(soundDesk) and soundDesk.LPProduct~="dmx"
            videoSound:SetEnabled(canSendSound==true)
            if not canSendSound and videoSound:GetChecked() then videoSound:SetValue(0) end
            local media=mode=="image" or mode=="video"
            status:SetText(IsValid(target) and target.LPProduct=="projector" and (target.lpSurface and "Surface de projection détectée." or "Orientez le projecteur vers un mur plat.") or #screens==0 and "Reliez un écran à cette régie avec E." or target and "Seul cet écran sera modifié." or "Le même visuel sur chaque écran relié.")
            feedback:SetText(err or (d:GetBlackout() and "Noir total actif sur la régie." or ""))
            apply:SetEnabled(#screens>0 and not err)
            apply:SetText(target and "Diffuser sur cet écran" or "Diffuser sur les écrans")
            checkMedia:SetVisible(media)
            checkMedia:SetEnabled(not err)
            local provider=mode=="video" and S.VisualProvider(value())
            openProvider:SetVisible(provider and not err or false)
            if provider then openProvider:SetText(provider=="youtube" and "Ouvrir sur YouTube" or "Ouvrir sur Twitch") end
            checkMedia:SetWide(provider and not err and 174 or 330)
            info:SetText(withSound and (canSendSound and "Piste Son vidéo disponible dans Mix DJ." or "Reliez la DMX à une régie DJ pour le son.")
                or provider and "Lecteur officiel muet. Certaines vidéos refusent l’intégration."
                or mode=="video" and "Aperçu muet • Son disponible avec la médiathèque."
                or media and "Le lecteur et les codecs dépendent du client." or "Le rendu suit le format de chaque écran.")
        end,9)
    end
    local frameThink,nextSend,nextUpdate=f.Think,0,0
    f.Think=function(self)
        frameThink(self)
        if not IsValid(d) or EyePos():Distance(d:NearestPoint(EyePos()))>175 then self:Close() return end
        local now=RealTime()
        if (S.Cue=="A" and d:GetSource()=="") or (S.Cue=="B" and d:GetSourceB()=="") then S.Cue=nil end
        if S.Cue=="V" and not S.VideoSoundSource(d) then S.Cue=nil end
        if now>=nextSend then flush() nextSend=now+0.07 end
        if now>=nextUpdate then
            for _,u in ipairs(updates) do if not u.page or u.page==current then u.run() end end
            nextUpdate=now+0.12
        end
    end
end

net.Receive("lp_sono_open",function()
    local d=net.ReadEntity()
    if not IsValid(d) then return end
    if d.LPProduct=="dmx" then S.OpenLightProgram(d)
    else S.OpenDeskPanel(d) end
end)

hook.Add("PopulateToolMenu","LP_SonoOptions",function()
    spawnmenu.AddToolMenuOption("Options","Liberty Paris","LPSonoCatalog","Catalogue sono","","",function(p)
        p:Help("Comparez les trois gammes. Visez le sol avant de placer le matériel. Les portées sont en unités Source.")
        p:Help("Régie sur support dans les scènes. Pour une régie isolée avec support, maintenir Alt en la plaçant.")
        local admin=S.Staff(LocalPlayer(),"spawn")
        if admin then
            for _,line in ipairs(S.Lines) do
                local b=S.Brands[line]
                p:Button("Scène "..b.style.." • "..b.name,"lp_sono_scene",line)
            end
        end
        for _,k in ipairs({"desk","speaker","sub","head","wash","laser","strobe","fog","bar"}) do
            p:Help("────  "..S.Gear[k].name.."  ────")
            for _,line in ipairs(S.Lines) do
                local model=S.Brands[line][k]
                p:Help(S.Description(model))
                if admin then p:Button("Placer "..model.ref,"gm_spawnsent","lp_sono_"..model.id) end
            end
        end
    end)
    spawnmenu.AddToolMenuOption("Options","Liberty Paris","LPSonoOptions","Sonorisation","","",function(p)
        p:Help("Test micro au casque • dans la console du jeu, voice_loopback 1 active le retour vocal global et voice_loopback 0 le coupe.")
        p:NumSlider("Volume personnel","lp_sono_volume",0,1,2)
        p:CheckBox("Autoriser les flux Internet","lp_sono_online")
        if S.Staff(LocalPlayer(),"audio") then p:Button("Gérer les dossiers audio ajoutés","lp_sono_audio_manage") end
        p:Button("Ouvrir le dernier lien musical reçu","lp_sono_lien")
        p:Help("Les hébergeurs audio reçoivent votre adresse IP lors de la lecture.")
        p:CheckBox("Images et vidéos Internet sur les écrans","lp_sono_media")
        p:Help("Les hébergeurs de médias voient votre adresse IP lors du chargement.")
        p:CheckBox("Lumières, écrans LED et fumée","lp_sono_fx")
        p:NumSlider("Détail des effets","lp_sono_quality",1,3,0)
        p:Help("1 économique  •  2 équilibré  •  3 détaillé")
        p:CheckBox("Lyres motorisées et optiques allumées","lp_sono_anim")
        p:CheckBox("Stroboscopes (flashs lumineux)","lp_sono_flash")
    end)
end)

