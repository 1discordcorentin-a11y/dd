-- oink.industries
-- lua source: addons/floridarp_mandats/lua/floridarp_mandats/cl_mandats.lua
if not CLIENT then return end
local ID = "FloridaRPMandats"
local frame
local palette = {
    bg=Color(17,26,38), panel=Color(29,42,58), header=Color(22,35,51),
    white=Color(241,246,251), sub=Color(177,194,214),
    blue=Color(37,100,168), green=Color(31,130,94), red=Color(163,52,68),
}
surface.CreateFont("FRPMandatsTitle", {font="Roboto", size=24, weight=700, antialias=true})
surface.CreateFont("FRPMandatsText", {font="Roboto", size=17, weight=500, antialias=true})
surface.CreateFont("FRPMandatsSmall", {font="Roboto", size=15, weight=500, antialias=true})

local function open()
    net.Start(ID .. "Open")
    net.SendToServer()
end

local function button(parent, text, col, click)
    local b = vgui.Create("DButton",parent)
    b:SetText(text)
    b:SetFont("FRPMandatsText")
    b:SetTextColor(palette.white)
    b:SetTall(35)
    b.Paint = function(self,w,h)
        local c = col
        if not self:IsEnabled() then c=Color(63,73,83)
        elseif self:IsHovered() then c=Color(math.min(c.r+22,255),math.min(c.g+22,255),math.min(c.b+22,255)) end
        draw.RoundedBox(6,0,0,w,h,c)
    end
    b.DoClick = click
    return b
end
local function label(parent,text,font)
    local l=vgui.Create("DLabel",parent)
    l:SetFont(font or "FRPMandatsText")
    l:SetTextColor(palette.white)
    l:SetText(text)
    l:Dock(TOP)
    l:SetTall(26)
    return l
end

local function drawMenu(data)
    local draft, chosenUID, selectedID = "", nil, nil
    if IsValid(frame) then
        if IsValid(frame.Reason) then draft=frame.Reason:GetValue() end
        chosenUID=frame.ChosenUID
        selectedID=frame.SelectedID
        frame:Remove()
    end
    frame=vgui.Create("DFrame")
    local win=frame
    win:SetSize(math.min(780,ScrW()-30),math.min(data.request and 650 or 535,ScrH()-40))
    win:Center()
    win:SetTitle("")
    win:ShowCloseButton(false)
    win:SetSizable(false)
    win:MakePopup()
    win.Paint=function(_,w,h)
        draw.RoundedBox(10,0,0,w,h,palette.bg)
        draw.RoundedBoxEx(10,0,0,w,66,palette.header,true,true,false,false)
        draw.SimpleText("FLORIDA RP  •  JUSTICE","FRPMandatsSmall",17,10,palette.sub)
        draw.SimpleText("Mandats de perquisition","FRPMandatsTitle",17,30,palette.white)
    end
    win:DockPadding(16,76,16,14)
    local close=button(win,"Fermer",palette.red,function() win:Close() end)
    close:SetSize(85,33)
    close:SetPos(win:GetWide()-100,16)

    local body=vgui.Create("DScrollPanel",win)
    body:Dock(FILL)
    local access=label(body,data.approve and "Validation des demandes" or "Service de demande de mandat")
    access:SetTextColor(palette.sub)
    if not data.ready then
        label(body,"Intégration DarkRP indisponible.", "FRPMandatsText")
    end

    if data.request then
        label(body,"Nouvelle demande")
        local combo=vgui.Create("DComboBox",body)
        combo:Dock(TOP)
        combo:DockMargin(0,0,0,7)
        combo:SetTall(33)
        combo:SetFont("FRPMandatsText")
        combo:SetValue("Sélectionnez le suspect")
        combo.OnSelect=function(_,_,_,uid) win.ChosenUID=uid end
        for _,t in ipairs(data.targets or {}) do
            local choice = combo:AddChoice(t.name,t.uid)
            if chosenUID==t.uid then combo:ChooseOptionID(choice) end
        end
        local reason=vgui.Create("DTextEntry",body)
        win.Reason=reason
        reason:Dock(TOP)
        reason:DockMargin(0,0,0,7)
        reason:SetTall(36)
        reason:SetFont("FRPMandatsText")
        reason:SetPlaceholderText("Motif RP précis de la demande")
        reason:SetText(draft)
        local send
        send=button(body,"Envoyer la demande",palette.blue,function()
            if not win.ChosenUID then
                notification.AddLegacy("Sélectionnez un suspect.",NOTIFY_ERROR,4) return
            end
            local why=string.Trim(reason:GetValue() or "")
            if #why<5 or #why>200 then
                notification.AddLegacy("Le motif doit contenir entre 5 et 200 octets.",NOTIFY_ERROR,4) return
            end
            net.Start(ID .. "Request")
            net.WriteUInt(win.ChosenUID,32)
            net.WriteString(why)
            net.SendToServer()
            -- Le serveur notifie du résultat. Le motif reste en place pour correction éventuelle.
            send:SetEnabled(false)
            timer.Simple(1,function() if IsValid(send) then send:SetEnabled(true) end end)
        end)
        send:Dock(TOP)
        send:DockMargin(0,0,0,10)
        send:SetEnabled(data.ready)
    end

    local heading=label(body, data.approve and "Demandes en attente" or "Mes demandes en attente")
    heading:DockMargin(0,2,0,0)
    local list=vgui.Create("DListView",body)
    list:Dock(TOP)
    list:DockMargin(0,0,0,7)
    list:SetTall(125)
    list:SetMultiSelect(false)
    list:AddColumn("N°"):SetFixedWidth(44)
    list:AddColumn("Suspect")
    list:AddColumn("Demandeur")
    list:AddColumn("Temps restant"):SetFixedWidth(100)
    for _,d in ipairs(data.requests or {}) do
        local line=list:AddLine(d.id,d.target,d.actor,d.seconds.." s")
        line.Request=d
    end

    local detail=vgui.Create("DTextEntry",body)
    detail:Dock(TOP)
    detail:DockMargin(0,0,0,7)
    detail:SetTall(75)
    detail:SetMultiline(true)
    detail:SetEditable(false)
    detail:SetFont("FRPMandatsText")
    detail:SetText(#(data.requests or {})==0 and "Aucune demande en attente." or "Sélectionnez une demande pour lire son motif.")

    local actions=vgui.Create("DPanel",body)
    actions:Dock(TOP)
    actions:SetTall(35)
    actions.Paint=function() end
    local refresh=button(actions,"Actualiser",palette.blue,open)
    refresh:Dock(RIGHT)
    refresh:SetWide(112)
    local chosen
    local yes,no
    local function perform(accept)
        if not chosen or not chosen.actionable then return end
        net.Start(ID .. "Decision")
        net.WriteUInt(chosen.id,32)
        net.WriteBool(accept)
        net.SendToServer()
        if IsValid(yes) then yes:SetEnabled(false) end
        if IsValid(no) then no:SetEnabled(false) end
    end
    if data.approve then
        yes=button(actions,"Accepter",palette.green,function() perform(true) end)
        yes:Dock(LEFT)
        yes:SetWide(110)
        yes:DockMargin(0,0,8,0)
        no=button(actions,"Refuser",palette.red,function() perform(false) end)
        no:Dock(LEFT)
        no:SetWide(110)
        yes:SetEnabled(false)
        no:SetEnabled(false)
    end
    function list:OnRowSelected(_,line)
        chosen=line.Request
        win.SelectedID=chosen.id
        detail:SetText("Suspect : "..chosen.target.."\nDemandeur : "..chosen.actor.."\nMotif : "..chosen.reason)
        if IsValid(yes) then yes:SetEnabled(data.ready and chosen.actionable) end
        if IsValid(no) then no:SetEnabled(chosen.actionable) end
    end
    for _,line in ipairs(list:GetLines()) do
        if line.Request.id==selectedID then list:SelectItem(line) break end
    end
    local mode = "Validation manuelle obligatoire."
    if data.autoAccept then
        mode = data.approverPresent and "Validateur connecté : décision manuelle obligatoire."
            or "Aucun validateur connecté : acceptation automatique."
    end
    local footer=label(body,mode, "FRPMandatsSmall")
    footer:SetTextColor(palette.sub)
end

net.Receive(ID .. "Snapshot",function()
    local show=net.ReadBool()
    local data=net.ReadTable()
    if not data or (not data.request and not data.approve) then return end
    if show or IsValid(frame) then drawMenu(data) end
end)
concommand.Add("floridarp_mandats",open)

