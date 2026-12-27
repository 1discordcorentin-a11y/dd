-- oink.industries
-- lua source: addons/floridarp_logs/lua/floridarp_logs/cl_logs.lua
-- FloridaRP Logs : affichage prive, donnees obtenues uniquement apres validation serveur.
local REQUEST="FloridaRP_Logs_Request1"
local RESULT="FloridaRP_Logs_Result1"
local OPEN="FloridaRP_Logs_Open1"
local frame,list,detail,search,combo,status,previous,nextButton,copyActor,copyTarget
local selected,category,term,page,more,waiting=nil,"","",1,false,false
local lastQuery=0
local dark=Color(17,25,37)
local panelColor=Color(29,40,52)
local white=Color(237,242,248)
local muted=Color(159,178,192)
local accent=Color(74,211,183)
local categoryLabels={"Toutes","Connexion","Combat","Metier","Economie","Police","Objets","Vehicules","Staff","Chat"}
surface.CreateFont("FloridaRP.Logs.Title",{font="Roboto",size=26,weight=800})
surface.CreateFont("FloridaRP.Logs.Body",{font="Roboto",size=15,weight=500})
local function allowedLocal()
    -- Le serveur est la seule autorite. Pas de cache d'un grade cote client.
    return IsValid(LocalPlayer())
end
local function value(v) return tostring(v or "") end
local function request(p)
    if not IsValid(frame) or not allowedLocal() or RealTime()<lastQuery+0.8 then return end
    lastQuery=RealTime()
    waiting=true
    status:SetText("Chargement...")
    net.Start(REQUEST)
    net.WriteString(category)
    net.WriteString(term)
    net.WriteUInt(math.max(1,p),16)
    net.SendToServer()
    timer.Create("FloridaRP.Logs.Timeout",5,1,function()
        if IsValid(frame) and waiting then waiting=false status:SetText("Aucune reponse. Actualise ou verifie ton grade.") end
    end)
end
local function button(parent,text,width,fn)
    local b=vgui.Create("DButton",parent)
    b:Dock(LEFT) b:SetWide(width) b:DockMargin(0,0,7,0)
    b:SetText(text) b:SetFont("FloridaRP.Logs.Body")
    b.DoClick=fn
    return b
end
local function rowDetail(r)
    selected=r
    if not r then detail:SetText("Selectionne une ligne pour voir les SteamID et le detail.") return end
    detail:SetText(
        os.date("!%d/%m/%Y %H:%M:%S",tonumber(r.ts) or 0).." UTC  |  "..value(r.category).."  |  "..value(r.map).."  |  #"..value(r.id)..
        "\nActeur : "..value(r.actor).."  |  "..value(r.rank).."  |  "..value(r.steam).."  |  "..value(r.steam64)..
        "\nCible : "..value(r.target).."  |  "..value(r.targetsteam).."  |  "..value(r.target64)..
        "\nAction : "..value(r.detail))
end
local function open()
    if IsValid(frame) then frame:Remove() end
    selected=nil category="" term="" page=1 more=false waiting=false lastQuery=-10
    frame=vgui.Create("DFrame")
    frame:SetSize(math.min(1170,ScrW()-30),math.min(720,ScrH()-30))
    frame:Center() frame:SetTitle("") frame:DockPadding(14,62,14,14)
    frame.Paint=function(_,w,h)
        draw.RoundedBox(10,0,0,w,h,dark)
        draw.SimpleText("FLORIDA RP  /  JOURNAL SERVEUR","FloridaRP.Logs.Title",15,30,white,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    end
    local filters=vgui.Create("DPanel",frame)
    filters:Dock(TOP) filters:SetTall(35) filters:DockMargin(0,0,0,9) filters.Paint=function() end
    combo=vgui.Create("DComboBox",filters)
    combo:Dock(LEFT) combo:SetWide(126) combo:DockMargin(0,0,8,0)
    combo:SetValue("Toutes")
    for _,c in ipairs(categoryLabels) do combo:AddChoice(c) end
    combo.OnSelect=function(_,_,choice)
        category=choice=="Toutes" and "" or choice
        term=string.Trim(search:GetValue() or ""):sub(1,100)
        request(1)
    end
    local find=button(filters,"Rechercher",103,function()
        term=string.Trim(search:GetValue() or ""):sub(1,100)
        request(1)
    end)
    local refresh=button(filters,"Actualiser",93,function() request(1) end)
    search=vgui.Create("DTextEntry",filters)
    search:Dock(FILL) search:SetPlaceholderText("Pseudo, SteamID, SteamID64 ou action")
    search.OnEnter=function() term=string.Trim(search:GetValue() or ""):sub(1,100) request(1) end

    local footer=vgui.Create("DPanel",frame)
    footer:Dock(BOTTOM) footer:SetTall(35) footer:DockMargin(0,9,0,0) footer.Paint=function() end
    previous=button(footer,"Precedent",100,function() if page>1 then request(page-1) end end)
    nextButton=button(footer,"Suivant",90,function() if more then request(page+1) end end)
    copyActor=button(footer,"Copier SteamID acteur",160,function()
        if selected and value(selected.steam)~="" then SetClipboardText(value(selected.steam)) end
    end)
    copyTarget=button(footer,"Copier SteamID cible",155,function()
        if selected and value(selected.targetsteam)~="" then SetClipboardText(value(selected.targetsteam)) end
    end)
    status=vgui.Create("DLabel",footer)
    status:Dock(FILL) status:SetTextColor(muted) status:SetFont("FloridaRP.Logs.Body") status:SetText("Chargement...")

    detail=vgui.Create("DTextEntry",frame)
    detail:Dock(BOTTOM) detail:SetTall(104) detail:DockMargin(0,9,0,0)
    detail:SetMultiline(true) detail:SetEditable(false) detail:SetFont("FloridaRP.Logs.Body")
    rowDetail(nil)
    list=vgui.Create("DListView",frame)
    list:Dock(FILL) list:SetMultiSelect(false)
    list:AddColumn("Date (UTC)"):SetFixedWidth(115)
    list:AddColumn("Categorie"):SetFixedWidth(94)
    list:AddColumn("Acteur")
    list:AddColumn("SteamID acteur"):SetFixedWidth(144)
    list:AddColumn("Cible")
    list:AddColumn("Action")
    list.OnRowSelected=function(_,_,line) rowDetail(line.FloridaLog) end
    previous:SetEnabled(false) nextButton:SetEnabled(false)
    frame:MakePopup()
    request(1)
end
net.Receive(OPEN,open)
net.Receive(RESULT,function()
    local n=net.ReadUInt(16)
    if n==0 or n>60000 then return end
    local raw=util.Decompress(net.ReadData(n))
    if not raw then return end
    local data=util.JSONToTable(raw)
    if not IsValid(frame) or type(data)~="table" or type(data.rows)~="table" then return end
    waiting=false
    page=tonumber(data.page) or 1 more=data.more==true
    list:Clear() rowDetail(nil)
    for _,r in ipairs(data.rows) do
        local line=list:AddLine(os.date("!%d/%m %H:%M:%S",tonumber(r.ts) or 0),value(r.category),value(r.actor),value(r.steam),value(r.target),value(r.detail))
        line.FloridaLog=r
    end
    previous:SetEnabled(page>1) nextButton:SetEnabled(more)
    status:SetText("Page "..page.."  |  "..#data.rows.." ligne(s)")
end)

