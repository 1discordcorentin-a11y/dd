-- oink.industries
-- lua source: addons/floridarp_uber/lua/floridarp_uber/cl_uber.lua
-- Interface originale Florida RP : pas de logo ou interface d'application externe.
local U, C, A=FloridaRP_Uber,FloridaRP_Uber.Config,FloridaRP_Uber.Actions
local state={requests={},available=0}
local frame,body,liveStatus
local lastSignature,nextPoll,lastToggle
local draftPickup,draftDestination="",""
local palette={
    bg=Color(15,22,32), panel=Color(24,34,46), panel2=Color(31,43,57),
    accent=Color(66,204,182), accentHover=Color(104,228,205),
    white=Color(245,248,250), muted=Color(161,176,191),
    ink=Color(13,28,30), danger=Color(217,107,110)
}
local function font(name,size,weight)
    surface.CreateFont("FloridaRP.Uber."..name,{font="Roboto",size=size,weight=weight,antialias=true})
end
font("Title",26,850) font("Heading",19,750) font("Body",15,500)
font("Small",13,500) font("Button",16,750) font("Marker",19,800)
local function send(action,id,arg1,arg2)
    net.Start(U.NetAction)
    net.WriteUInt(action,4)
    if action==A.request then
        net.WriteString(arg1 or "") net.WriteString(arg2 or "")
    elseif action==A.offer then
        net.WriteUInt(id,32) net.WriteUInt(arg1,32)
    elseif action~=A.state then net.WriteUInt(id,32) end
    net.SendToServer()
end
local function message(text)
    chat.AddText(palette.accent,"[Florida RP - Uber] ",palette.white,text)
end
local function price(n)
    local s=tostring(math.floor(tonumber(n) or 0))
    local result=s:reverse():gsub("(%d%d%d)","%1 "):reverse():gsub("^ ","")
    return result.." €"
end
local function label(parent,text,size,color,height)
    local l=vgui.Create("DLabel",parent)
    l:Dock(TOP)
    l:DockMargin(0,0,0,7)
    l:SetFont("FloridaRP.Uber."..(size or "Body"))
    l:SetTextColor(color or palette.white)
    l:SetText(text)
    l:SetWrap(true)
    l:SetAutoStretchVertical(true)
    l:SetTall(height or 23)
    return l
end
local function button(parent,text,callback,kind)
    local b=vgui.Create("DButton",parent)
    b:Dock(TOP) b:DockMargin(0,5,0,3) b:SetTall(42)
    b:SetText("")
    b.Paint=function(self,w,h)
        local secondary=kind=="secondary" or kind=="danger"
        local col=secondary and palette.panel2 or (self:IsHovered() and palette.accentHover or palette.accent)
        if not self:IsEnabled() then col=palette.panel2 end
        draw.RoundedBox(7,0,0,w,h,col)
        local textColor=secondary and (kind=="danger" and palette.danger or palette.white) or palette.ink
        if not self:IsEnabled() then textColor=palette.muted end
        draw.SimpleText(text,"FloridaRP.Uber.Button",w/2,h/2,textColor,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    b.DoClick=callback
    return b
end
local function section(parent)
    local p=vgui.Create("DPanel",parent)
    p:Dock(TOP) p:DockMargin(0,0,0,12) p:DockPadding(16,14,16,14)
    p.Paint=function(_,w,h) draw.RoundedBox(10,0,0,w,h,palette.panel) end
    p.Think=function(self)
        if RealTime()<(self.nextMeasure or 0) then return end
        self.nextMeasure=RealTime()+0.12
        local desired=28
        for _,child in ipairs(self:GetChildren()) do
            local _,top,_,bottom=child:GetDockMargin()
            desired=desired+child:GetTall()+(top or 0)+(bottom or 0)
        end
        if self:GetTall()~=desired then self:SetTall(desired) end
    end
    p:SetTall(160)
    return p
end
local function inputBox(parent,placeholder,initial,update)
    local e=vgui.Create("DTextEntry",parent)
    e:Dock(TOP) e:DockMargin(0,0,0,10) e:SetTall(39)
    e:SetFont("FloridaRP.Uber.Body")
    e:SetText(initial or "")
    e:SetTextColor(palette.white)
    e:SetCursorColor(palette.accent)
    e:SetHighlightColor(palette.accent)
    e:SetUpdateOnType(true)
    e.OnValueChange=function(self,value) update(value) end
    e.Paint=function(self,w,h)
        draw.RoundedBox(7,0,0,w,h,palette.panel2)
        self:DrawTextEntryText(palette.white,palette.accent,palette.accent)
        if self:GetText()=="" and not self:HasFocus() then
            draw.SimpleText(placeholder,"FloridaRP.Uber.Small",7,h/2,palette.muted,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        end
    end
    return e
end
local function confirmDialog(question,callback)
    Derma_Query(question,"Florida RP — Course","Confirmer",callback,"Retour",function() end)
end
local function askFare(r)
    Derma_StringRequest("Proposer un tarif",
        "Course vers "..r.destination.."\nIndique le prix total ("..state.min.." à "..state.max.." €).","500",
        function(value)
            local n=tonumber(value)
            if not n or n%1~=0 or n<state.min or n>state.max then return message("Saisis un montant entier autorisé.") end
            send(A.offer,r.id,n)
        end)
end
local stageNames={waiting="Recherche de chauffeur",quote="Proposition de tarif",pickup="Rendez-vous avec le chauffeur",
    trip="Course en cours",arrived="Confirmation de l'arrivée"}

local function signature(s)
    local own=s.own
    local out={tostring(s.driver),tostring(s.available),tostring(s.payOnAbandon)}
    if own then
        out[#out+1]=tostring(own.id)
        out[#out+1]=own.stage
        out[#out+1]=tostring(own.customer)
        out[#out+1]=own.pickup or ""
        out[#out+1]=own.destination or ""
        out[#out+1]=tostring(own.fare)
        out[#out+1]=own.driverName or ""
    else
        for _,r in ipairs(s.requests or {}) do
            out[#out+1]=tostring(r.id)..":"..r.customer..":"..r.pickup..":"..r.destination
        end
    end
    return table.concat(out,"|")
end
local function ownPanel(canvas,r)
    local p=section(canvas)
    label(p,stageNames[r.stage] or "Course", "Heading", palette.accent)
    label(p,"Destination : "..r.destination,"Title")
    label(p,"Départ : "..r.pickup,"Body",palette.muted)
    if r.customer then
        if r.driverName~="" then label(p,"Chauffeur : "..r.driverName) end
    else label(p,"Client : "..r.customerName) end
    if r.fare>0 then label(p,"Tarif : "..price(r.fare),"Heading") end
    liveStatus=label(p,"","Small",palette.muted,20)
    if r.held>0 then label(p,price(r.held).." réservés pour cette course.","Small",palette.muted) end
    if r.stage=="waiting" then
        label(p,"Les chauffeurs disponibles ont reçu ta demande. Attends leur tarif.")
    elseif r.stage=="quote" then
        if r.customer then
            label(p,"Accepte le prix pour réserver l'argent. Le chauffeur sera payé à la fin de la course.")
            button(p,"Accepter — "..price(r.fare),function() send(A.accept,r.id) end)
            button(p,"Refuser le tarif",function() send(A.refuse,r.id) end,"secondary")
        else label(p,"Attends que le client accepte ton tarif.") end
    elseif r.stage=="pickup" then
        if r.customer then
            label(p,"Rejoins le chauffeur indiqué sur ton écran et monte dans son véhicule. Confirme seulement quand tu es prêt à partir.")
            if state.payOnAbandon then label(p,"Après le départ, une annulation de ta part paie le chauffeur.","Small",palette.muted) end
            button(p,"Je suis monté — démarrer",function() send(A.board,r.id) end)
        else
            label(p,"Suis le repère du client. C'est lui qui confirmera son embarquement.")
        end
    elseif r.stage=="trip" then
        if r.customer then label(p,"Ton chauffeur signalera son arrivée. Tu confirmeras la fin de la course.")
        else
            label(p,"Conduis le client à sa destination avant de signaler l'arrivée.")
            button(p,"Arrivé à destination",function() send(A.arrived,r.id) end)
        end
    elseif r.stage=="arrived" then
        if r.customer then
            label(p,"Confirme si le chauffeur t'a bien amené à destination.")
            button(p,"Confirmer l'arrivée et payer",function() send(A.confirm,r.id) end)
            button(p,"Pas encore arrivé",function() send(A.resumeTrip,r.id) end,"secondary")
        else label(p,"Le client doit confirmer son arrivée pour libérer le paiement.") end
    end
    local cancelText=r.started and r.customer and state.payOnAbandon and
        "Annuler après départ — le chauffeur sera payé." or "Annuler cette course ?"
    button(p,"Annuler",function()
        confirmDialog(cancelText,function() send(A.cancel,r.id) end)
    end,"danger")
end
local function rebuild(force)
    if not IsValid(frame) or not IsValid(body) then return end
    local sig=signature(state)
    if not force and sig==lastSignature then return end
    lastSignature=sig
    liveStatus=nil
    body:Clear()
    local canvas=body:GetCanvas()
    if state.own then ownPanel(canvas,state.own) return end
    if state.driver then
        local top=section(canvas)
        label(top,"Courses disponibles","Heading",palette.accent)
        label(top,"Propose un prix selon le trajet. Le client devra l'accepter.")
        label(top,"Une seule course à la fois.","Small",palette.muted)
        if #(state.requests or {})==0 then
            local empty=section(canvas)
            label(empty,"Aucune demande actuellement","Heading")
            label(empty,"Laisse ce menu ouvert ou attends une notification de nouvelle course.","Body",palette.muted)
        end
        for _,r in ipairs(state.requests or {}) do
            local p=section(canvas)
            label(p,r.customer,"Heading",palette.accent)
            label(p,"Destination : "..r.destination,"Heading")
            label(p,"Départ : "..r.pickup)
            label(p,"Distance du client : environ "..r.distance.." m","Small",palette.muted)
            button(p,"Proposer un tarif",function() askFare(r) end)
        end
    else
        local p=section(canvas)
        label(p,"Commander une course","Heading",palette.accent)
        label(p,state.available==0 and "Aucun chauffeur disponible maintenant. Tu peux laisser une demande."
            or tostring(state.available).." chauffeur(s) disponible(s).","Body",palette.muted)
        label(p,"Point de rendez-vous","Small")
        local from=inputBox(p,"Ex. devant le commissariat",draftPickup,function(v) draftPickup=v end)
        label(p,"Destination","Small")
        local to=inputBox(p,"Ex. prison, McDonald's, concession…",draftDestination,function(v) draftDestination=v end)
        label(p,"Le prix sera proposé par le chauffeur. Aucun débit avant ton acceptation.","Small",palette.muted)
        button(p,"Demander une course",function()
            local dst=string.Trim(to:GetValue())
            if dst=="" then return message("Renseigne ta destination.") end
            if #from:GetValue()>C.MaxText or #dst>C.MaxText then return message("100 caractères courts maximum par champ.") end
            send(A.request,0,from:GetValue(),dst)
        end)
    end
end
local function refreshStatus()
    if not IsValid(liveStatus) or not state.own then return end
    local r=state.own
    local remaining=math.max(0,tonumber(r.remaining) or 0)
    local s=string.format("Temps restant : %02d:%02d",math.floor(remaining/60),remaining%60)
    if r.stage=="pickup" then s=s.."  ·  Distance : "..r.distance.." m" end
    liveStatus:SetText(s)
end
local function openMenu()
    if IsValid(frame) then frame:MakePopup() send(A.state) return end
    frame=vgui.Create("DFrame")
    frame:SetSize(math.min(620,ScrW()-30),math.min(660,ScrH()-35))
    frame:Center() frame:SetTitle("") frame:ShowCloseButton(false)
    frame:SetDraggable(true) frame:SetSizable(false)
    frame:DockPadding(14,79,14,14)
    frame.Paint=function(_,w,h)
        draw.RoundedBox(12,0,0,w,h,palette.bg)
        draw.RoundedBox(10,0,0,w,64,palette.panel)
        draw.SimpleText("FLORIDA RP","FloridaRP.Uber.Small",20,16,palette.accent,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        draw.SimpleText("Uber · Courses","FloridaRP.Uber.Title",20,40,palette.white,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    end
    local close=vgui.Create("DButton",frame)
    close:SetSize(38,38) close:SetPos(frame:GetWide()-50,13) close:SetText("")
    close.Paint=function(self,w,h)
        draw.RoundedBox(7,0,0,w,h,self:IsHovered() and palette.panel2 or palette.bg)
        draw.SimpleText("×","FloridaRP.Uber.Title",w/2,h/2,palette.white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    close.DoClick=function() frame:Close() end
    body=vgui.Create("DScrollPanel",frame)
    body:Dock(FILL)
    local bar=body:GetVBar()
    bar:SetWide(5)
    bar.Paint=function() end
    bar.btnGrip.Paint=function(_,w,h) draw.RoundedBox(4,0,0,w,h,palette.panel2) end
    bar.btnUp.Paint=function() end bar.btnDown.Paint=function() end
    frame:MakePopup()
    lastSignature=nil
    rebuild(true)
    send(A.state)
    nextPoll=RealTime()+2
end
net.Receive(U.NetOpen,function() openMenu() end)
net.Receive(U.NetState,function()
    local data=util.JSONToTable(net.ReadString())
    if not istable(data) then return end
    state=data
    rebuild(false)
    refreshStatus()
end)
hook.Add("Think","FloridaRP Uber Client Poll",function()
    if not IsValid(frame) or RealTime()<(nextPoll or 0) then return end
    nextPoll=RealTime()+2
    send(A.state)
end)
concommand.Add("floridarp_uber_menu",function() openMenu() end)
hook.Add("PlayerButtonDown","FloridaRP Uber Key",function(p,key)
    if p~=LocalPlayer() or key~=C.MenuKey or not IsFirstTimePredicted() then return end
    if gui.IsGameUIVisible() or chat.IsChatOpen and chat.IsChatOpen() then return end
    if RealTime()<(lastToggle or 0)+0.25 then return end
    lastToggle=RealTime()
    if IsValid(frame) then frame:Close() else openMenu() end
end)

-- Repere de rendez-vous seulement entre le chauffeur attribue et son client.
hook.Add("HUDPaint","FloridaRP Uber Marker",function()
    local r=state.own
    if not r or r.stage~="pickup" or not r.marker or not IsValid(LocalPlayer()) then return end
    local m=r.marker
    local pos=Vector(m.x,m.y,m.z)
    local screen=pos:ToScreen()
    local distance=math.floor(LocalPlayer():GetPos():Distance(pos)*0.0254+0.5)
    local target=pos-EyePos()
    local forward=EyeAngles():Forward()
    local right=EyeAngles():Right()
    local visible=screen.visible and target:Dot(forward)>0
    local heading=visible and "DEVANT" or (target:Dot(right)>0 and "DROITE" or "GAUCHE")
    if target:Dot(forward)<-math.abs(target:Dot(right)) then heading="DERRIÈRE" end
    local text=m.label.." · "..distance.." m"
    if visible and screen.x>=90 and screen.x<=ScrW()-90 and screen.y>=70 and screen.y<=ScrH()-80 then
        draw.RoundedBox(7,screen.x-90,screen.y-30,180,31,palette.bg)
        draw.SimpleText(text,"FloridaRP.Uber.Button",screen.x,screen.y-14,palette.accent,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        draw.SimpleText("▼","FloridaRP.Uber.Marker",screen.x,screen.y+10,palette.accent,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    else
        local x,y=ScrW()/2,ScrH()*0.79
        draw.RoundedBox(8,x-133,y,266,45,palette.bg)
        draw.SimpleText(text,"FloridaRP.Uber.Marker",x,y+14,palette.accent,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        draw.SimpleText(heading,"FloridaRP.Uber.Small",x,y+33,palette.muted,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
end)

