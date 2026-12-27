-- oink.industries
-- lua source: addons/floridarp_tickets/lua/floridarp_tickets/cl_tickets.lua
-- Interface originale Florida RP : formulaire joueur et file staff.
local U,C,A=FloridaRP_Tickets,FloridaRP_Tickets.Config,FloridaRP_Tickets.Action
local frame,body,data,lastSignature
local nextPoll=0
local archive,page,selection=false,1,0
local draftSubject,draftBody,draftReply="","",""
local newForm=false
local colorBG=Color(16,23,34)
local colorPanel=Color(27,38,51)
local colorMuted=Color(159,178,192)
local colorWhite=Color(242,246,250)
local colorAccent=Color(82,211,183)
local colorDanger=Color(239,126,130)
local colors={player=Color(176,207,250),staff=colorAccent,system=colorMuted}
surface.CreateFont("FloridaRP.TicketTitle",{font="Roboto",size=25,weight=800})
surface.CreateFont("FloridaRP.TicketHeading",{font="Roboto",size=18,weight=700})
surface.CreateFont("FloridaRP.TicketBody",{font="Roboto",size=15,weight=500})
surface.CreateFont("FloridaRP.TicketButton",{font="Roboto",size=15,weight=700})
surface.CreateFont("FloridaRP.TicketSmall",{font="Roboto",size=13,weight=500})

local function send(action,parameters)
    parameters=parameters or {}
    net.Start(U.NetAction)
    net.WriteUInt(action,4)
    if action==A.staffView then
        net.WriteBool(parameters.archive==true)
        net.WriteUInt(parameters.page or 1,16)
        net.WriteUInt(parameters.id or 0,32)
    elseif action==A.create then
        net.WriteString(parameters.subject or "")
        net.WriteString(parameters.body or "")
    elseif action==A.claim or action==A.release then net.WriteUInt(parameters.id,32)
    elseif action==A.reply or action==A.close then
        net.WriteUInt(parameters.id,32)
        net.WriteBool(parameters.staff==true)
        net.WriteString(parameters.text or "")
    end
    net.SendToServer()
end
local function requestView()
    if not data then return end
    if data.mode=="staff" then
        send(A.staffView,{archive=archive,page=page,id=selection})
    else send(A.playerView) end
end
local function localNotice(text)
    notification.AddLegacy(text,NOTIFY_ERROR,5)
end
local function validateText(s,max)
    s=string.Trim(s or "")
    if s=="" then localNotice("Le champ ne peut pas être vide.") return nil end
    if #s>max then localNotice("Le texte est trop long. Maximum : "..max.." caractères simples.") return nil end
    return s
end
local function panel(parent)
    local p=vgui.Create("DPanel",parent)
    p.Paint=function(_,w,h) draw.RoundedBox(8,0,0,w,h,colorPanel) end
    return p
end
local function label(parent,text,font,color,height)
    local l=vgui.Create("DLabel",parent)
    l:Dock(TOP) l:DockMargin(0,0,0,7) l:SetTall(height or 23)
    l:SetFont(font or "FloridaRP.TicketBody") l:SetTextColor(color or colorWhite)
    l:SetText(text) l:SetWrap(true) l:SetAutoStretchVertical(true)
    return l
end
local function button(parent,text,callback,dock,width,secondary,danger)
    local b=vgui.Create("DButton",parent)
    b:Dock(dock or TOP)
    b:DockMargin(0,3,5,3)
    b:SetTall(37)
    if width then b:SetWide(width) end
    b:SetText("")
    b.Paint=function(self,w,h)
        local bg=secondary and colorBG or colorAccent
        if not self:IsEnabled() then bg=colorBG end
        if self:IsHovered() and self:IsEnabled() and not secondary then bg=Color(110,231,207) end
        draw.RoundedBox(6,0,0,w,h,bg)
        local c=secondary and (danger and colorDanger or colorWhite) or colorBG
        if not self:IsEnabled() then c=colorMuted end
        draw.SimpleText(text,"FloridaRP.TicketButton",w/2,h/2,c,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    b.DoClick=callback
    return b
end
local function entry(parent,value,height,multi,onChange)
    local e=vgui.Create("DTextEntry",parent)
    e:Dock(TOP) e:DockMargin(0,0,0,9) e:SetTall(height or 35)
    e:SetFont("FloridaRP.TicketBody") e:SetText(value or "")
    e:SetMultiline(multi==true) e:SetUpdateOnType(true)
    e.OnValueChange=function(_,v) onChange(v) end
    return e
end
local function formatDate(ts)
    return os.date("!%d/%m %H:%M",tonumber(ts) or 0).." UTC"
end
local function status(t)
    if t.status=="closed" then return "Fermé" end
    if t.assigned~="" then return "Pris en charge" end
    return "En attente"
end

local function signature(d)
    if not d then return "" end
    local out={d.mode,tostring(d.archive),tostring(d.page),tostring(d.total),tostring(newForm),tostring(d.canManage)}
    for _,r in ipairs(d.items or {}) do
        out[#out+1]=r.id..":"..r.status..":"..r.assigned..":"..r.updated..":"..r.ownerName..":"..tostring(r.online)
    end
    if d.ticket then
        local t=d.ticket
        out[#out+1]=t.id..":"..t.status..":"..t.assigned..":"..t.updated..":"..tostring(t.online)..":"..t.ownerName
        for _,m in ipairs(t.messages or {}) do out[#out+1]=tostring(m.id) end
    end
    return table.concat(out,"|")
end
local rebuild
local function createForm(parent)
    local f=panel(parent)
    f:Dock(FILL) f:DockPadding(16,15,16,15)
    label(f,"Créer un ticket","FloridaRP.TicketHeading",colorAccent)
    label(f,"Explique ton problème au staff. Ton ticket reste privé.")
    label(f,"Motif","FloridaRP.TicketSmall",colorMuted)
    local subject=entry(f,draftSubject,36,false,function(v) draftSubject=v end)
    label(f,"Description","FloridaRP.TicketSmall",colorMuted)
    local description=entry(f,draftBody,110,true,function(v) draftBody=v end)
    button(f,"Envoyer au staff",function()
        local s=validateText(subject:GetValue(),C.MaxSubject)
        if not s then return end
        local b=validateText(description:GetValue(),C.MaxMessage)
        if not b then return end
        send(A.create,{subject=s,body=b})
    end)
    if data.ticket and data.ticket.status=="closed" then
        button(f,"Revoir le dernier ticket",function() newForm=false rebuild(true) end,TOP,nil,true)
    end
end
local function detail(parent,t,isStaff)
    local p=panel(parent)
    p:Dock(FILL) p:DockPadding(12,10,12,10)
    if not t then
        label(p,"Aucun ticket dans cette liste.","FloridaRP.TicketHeading",colorMuted)
        return
    end
    label(p,"#"..t.id.." · "..t.subject,"FloridaRP.TicketHeading")
    label(p,status(t)..(t.assignedName~="" and " — "..t.assignedName or ""),"FloridaRP.TicketSmall",colorAccent)
    if isStaff then
        label(p,t.ownerName.." · "..(t.online and "En ligne" or "Hors ligne")..
            (t.originalName~=t.ownerName and " (ancien nom : "..t.originalName..")" or ""),
            "FloridaRP.TicketSmall",colorMuted)
    end
    if t.status=="closed" and not isStaff then
        button(p,"Nouveau ticket",function() newForm=true rebuild(true) end,TOP,nil,false)
    end

    local actions=vgui.Create("DPanel",p)
    actions:Dock(BOTTOM) actions:SetTall(43) actions.Paint=function() end
    local canReply=t.status=="open" and (not isStaff or data.canManage)
    if t.status=="open" then
        if isStaff and data.canClaim then
            button(actions,"Prendre en charge",function() send(A.claim,{id=t.id}) end,LEFT,150)
        elseif isStaff and data.canManage and t.assigned~="" then
            button(actions,"Remettre en attente",function() send(A.release,{id=t.id}) end,LEFT,160,true)
        end
        if not isStaff or data.canManage then
            button(actions,"Fermer",function()
                if isStaff then
                    Derma_StringRequest("Fermer ticket #"..t.id,"Motif de la fermeture :","Demande traitée",
                        function(reason) send(A.close,{id=t.id,staff=true,text=reason}) end)
                else
                    Derma_Query("Fermer ton ticket ? Il restera dans l'historique.","Florida RP",
                        "Fermer",function() send(A.close,{id=t.id,staff=false,text="Fermé par le joueur"}) end,
                        "Retour",function() end)
                end
            end,RIGHT,100,true,true)
        end
    end

    if canReply then
        local replyPanel=vgui.Create("DPanel",p)
        replyPanel:Dock(BOTTOM) replyPanel:SetTall(73) replyPanel:DockMargin(0,7,0,0) replyPanel.Paint=function() end
        local field=vgui.Create("DTextEntry",replyPanel)
        field:Dock(FILL) field:DockMargin(0,0,6,0)
        field:SetFont("FloridaRP.TicketBody")
        field:SetMultiline(true) field:SetText(draftReply)
        field:SetUpdateOnType(true)
        field.OnValueChange=function(_,v) draftReply=v end
        local sendButton=button(replyPanel,"Répondre",function()
            local text=validateText(field:GetValue(),C.MaxMessage)
            if not text then return end
            send(A.reply,{id=t.id,staff=isStaff,text=text})
            field:SetText("") draftReply=""
        end,RIGHT,95)
        sendButton:SetZPos(0) field:SetZPos(1)
    end
    local transcript=vgui.Create("RichText",p)
    transcript:Dock(FILL)
    transcript.PerformLayout=function(self)
        self:SetFontInternal("FloridaRP.TicketBody")
        self:SetBGColor(colorBG)
    end
    if t.truncated then
        transcript:InsertColorChange(colorMuted.r,colorMuted.g,colorMuted.b,255)
        transcript:AppendText("Affichage des derniers messages (historique conservé).\n\n")
    end
    for _,m in ipairs(t.messages or {}) do
        local c=colors[m.kind] or colorWhite
        transcript:InsertColorChange(c.r,c.g,c.b,255)
        local role=m.kind=="staff" and "Staff" or (m.kind=="system" and "Système" or "Joueur")
        transcript:AppendText(role.." · "..m.name.." · "..formatDate(m.date).."\n")
        transcript:InsertColorChange(colorWhite.r,colorWhite.g,colorWhite.b,255)
        transcript:AppendText(m.body.."\n\n")
    end
    transcript:GotoTextEnd()
end
local function staffLayout(parent)
    local side=panel(parent)
    side:Dock(LEFT) side:SetWide(math.min(305,math.floor(frame:GetWide()*0.39)))
    side:DockMargin(0,0,10,0) side:DockPadding(9,8,9,8)
    local tabs=vgui.Create("DPanel",side)
    tabs:Dock(TOP) tabs:SetTall(42) tabs.Paint=function() end
    button(tabs,"Ouverts",function() archive=false page=1 selection=0 requestView() end,LEFT,94,data.archive)
    button(tabs,"Archives",function() archive=true page=1 selection=0 requestView() end,LEFT,94,not data.archive)
    label(side,(data.total or 0).." ticket(s) · Page "..(data.page or 1).."/"..(data.pages or 1),
        "FloridaRP.TicketSmall",colorMuted)
    local navigation=vgui.Create("DPanel",side)
    navigation:Dock(BOTTOM) navigation:SetTall(38) navigation.Paint=function() end
    local prev=button(navigation,"Précédent",function() page=math.max(1,page-1) selection=0 requestView() end,LEFT,94,true)
    prev:SetEnabled((data.page or 1)>1)
    local nextPage=button(navigation,"Suivant",function() page=page+1 selection=0 requestView() end,RIGHT,85,true)
    nextPage:SetEnabled((data.page or 1)<(data.pages or 1))
    local list=vgui.Create("DListView",side)
    list:Dock(FILL) list:SetMultiSelect(false)
    list:AddColumn("N°"):SetFixedWidth(37)
    list:AddColumn("Joueur")
    list:AddColumn("État"):SetFixedWidth(70)
    local selectedLine
    for _,r in ipairs(data.items or {}) do
        local labelStatus=r.status=="closed" and "Fermé" or (r.assigned=="" and "Attente" or "Pris")
        local line=list:AddLine(r.id,r.ownerName,labelStatus)
        line.FloridaID=r.id
        if data.ticket and data.ticket.id==r.id then selectedLine=line end
    end
    if IsValid(selectedLine) then list:SelectItem(selectedLine) end
    list.OnRowSelected=function(_,_,line)
        selection=line.FloridaID or 0
        draftReply=""
        requestView()
    end
    detail(parent,data.ticket,true)
end
rebuild=function(force)
    if not IsValid(frame) or not IsValid(body) or not data then return end
    local sig=signature(data)
    if not force and sig==lastSignature then return end
    lastSignature=sig
    body:Clear()
    if data.mode=="staff" then staffLayout(body)
    elseif not data.ticket or (data.ticket.status=="closed" and newForm) then createForm(body)
    else detail(body,data.ticket,false) end
end
local function openWindow(mode)
    if IsValid(frame) then frame:Remove() end
    frame=vgui.Create("DFrame")
    local w=mode=="staff" and 920 or 610
    frame:SetSize(math.min(w,ScrW()-30),math.min(620,ScrH()-30))
    frame:Center() frame:SetTitle("") frame:DockPadding(12,65,12,12)
    frame.Paint=function(_,w,h)
        draw.RoundedBox(10,0,0,w,h,colorBG)
        draw.SimpleText("FLORIDA RP","FloridaRP.TicketSmall",16,16,colorAccent,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        draw.SimpleText(mode=="staff" and "Tickets du staff" or "Assistance / Mon ticket",
            "FloridaRP.TicketTitle",16,41,colorWhite,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    end
    body=vgui.Create("DPanel",frame)
    body:Dock(FILL) body.Paint=function() end
    frame:MakePopup()
    lastSignature=nil
    nextPoll=RealTime()+2
end

net.Receive(U.NetState,function()
    local n=net.ReadUInt(16)
    if n<=0 or n>60000 then return end
    local decoded=util.Decompress(net.ReadData(n))
    if not decoded then return end
    local incoming=util.JSONToTable(decoded)
    if type(incoming)~="table" or (incoming.mode~="staff" and incoming.mode~="player") then return end
    if incoming.open then
        newForm=false draftReply=""
        openWindow(incoming.mode)
    elseif not IsValid(frame) or (data and incoming.mode~=data.mode) then return end
    local old=data and data.ticket
    data=incoming
    if data.mode=="staff" then
        archive=data.archive==true page=data.page or 1 selection=data.ticket and data.ticket.id or 0
        if old and data.ticket and old.id~=data.ticket.id then draftReply="" end
    elseif data.ticket and data.ticket.status=="open" then
        newForm=false draftSubject="" draftBody=""
    end
    rebuild(incoming.open==true)
end)
-- Petites notifications HUD sans curseur ni interruption de jeu.
-- Ce canal de creation est envoye uniquement aux grades staff par le serveur.
local popupQueue,popupVisible={},{}
local popupDuration=math.max(3,tonumber(C.PopupDuration) or 12)
local popupMaxVisible=math.Clamp(math.floor(tonumber(C.PopupMaxVisible) or 3),1,5)
local popupFont="FloridaRP.TicketBody"
local popupSmall="FloridaRP.TicketSmall"
local popupTitle="FloridaRP.TicketHeading"
local function shortened(text,font,maxWidth)
    surface.SetFont(font)
    if surface.GetTextSize(text)<=maxWidth then return text end
    local suffix="…"
    -- Ne pas couper un caractère UTF-8 en deux.
    while #text>0 do
        local trimmed,n=text:gsub("[%z\1-\127\194-\244][\128-\191]*$","")
        if n==0 then return suffix end
        text=trimmed
        if surface.GetTextSize(text..suffix)<=maxWidth then return text..suffix end
    end
    return suffix
end

net.Receive(U.NetNewTicket,function()
    local ticket={
        id=net.ReadUInt(32),
        owner=net.ReadString(),
        subject=net.ReadString(),
        description=net.ReadString()
    }
    -- Aucun remplacement d'une alerte par une autre lors de créations rapprochées.
    popupQueue[#popupQueue+1]=ticket
    surface.PlaySound("buttons/button15.wav")
end)

hook.Add("HUDPaint","FloridaRP.Tickets.NewTicketPopups",function()
    local now=RealTime()
    local width=math.min(400,ScrW()-32)
    local height,gap=142,10
    local x=ScrW()-width-16
    local top=math.min(84,math.floor(ScrH()*0.13))
    local slots=math.min(popupMaxVisible,math.max(1,math.floor((ScrH()-top-26)/(height+gap))))
    -- Les alertes qui ne tiennent pas encore a l'ecran attendent leur tour.
    for i=#popupVisible,1,-1 do
        if now>=popupVisible[i].expires then table.remove(popupVisible,i) end
    end
    while #popupVisible>slots do
        local item=table.remove(popupVisible)
        table.insert(popupQueue,1,item)
    end
    while #popupVisible<slots and #popupQueue>0 do
        local item=table.remove(popupQueue,1)
        item.expires=now+popupDuration
        popupVisible[#popupVisible+1]=item
    end

    for i,item in ipairs(popupVisible) do
        local y=top+(i-1)*(height+gap)
        local textX=x+15
        local textWidth=width-29
        draw.RoundedBox(9,x+2,y+3,width,height,Color(0,0,0,90))
        draw.RoundedBox(9,x,y,width,height,colorBG)
        draw.RoundedBox(2,x+4,y+12,3,height-24,colorAccent)
        if item.cachedWidth~=textWidth then
            item.cachedWidth=textWidth
            item.titleText=shortened("Nouveau ticket #"..item.id,popupTitle,textWidth)
            item.ownerText=shortened("Joueur : "..item.owner,popupFont,textWidth)
            item.subjectText=shortened("Motif : "..item.subject,popupFont,textWidth)
            item.descriptionText=shortened(item.description,popupSmall,textWidth)
        end
        draw.SimpleText(item.titleText,
            popupTitle,textX,y+12,colorAccent,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
        draw.SimpleText(item.ownerText,
            popupFont,textX,y+39,colorWhite,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
        draw.SimpleText(item.subjectText,
            popupFont,textX,y+60,colorWhite,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
        draw.SimpleText(item.descriptionText,
            popupSmall,textX,y+82,colorMuted,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
        draw.SimpleText("!tickets  •  Ouvrir le menu staff",popupSmall,textX,y+108,colorAccent,
            TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
        local remaining=math.Clamp((item.expires-now)/popupDuration,0,1)
        draw.RoundedBox(2,textX,y+130,textWidth,3,colorPanel)
        if remaining>0 then
            draw.RoundedBox(2,textX,y+130,textWidth*remaining,3,colorAccent)
        end
    end
    if #popupQueue>0 and #popupVisible>0 then
        draw.SimpleText("+"..#popupQueue.." notification(s) en attente",popupSmall,
            x+width,top+#popupVisible*(height+gap),colorWhite,TEXT_ALIGN_RIGHT,TEXT_ALIGN_TOP)
    end
end)

net.Receive(U.NetNotice,function()
    notification.AddLegacy(net.ReadString(),NOTIFY_GENERIC,6)
    surface.PlaySound("buttons/button15.wav")
end)
hook.Add("Think","FloridaRP.Tickets.ClientPoll",function()
    if not IsValid(frame) or RealTime()<nextPoll then return end
    nextPoll=RealTime()+3
    requestView()
end)
concommand.Add("floridarp_ticket_menu",function() RunConsoleCommand("ulx","ticket") end)
concommand.Add("floridarp_tickets_menu",function() RunConsoleCommand("floridarp_tickets_staff") end)

