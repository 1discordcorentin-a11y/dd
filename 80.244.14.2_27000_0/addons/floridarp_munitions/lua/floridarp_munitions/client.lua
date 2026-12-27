-- oink.industries
-- lua source: addons/floridarp_munitions/lua/floridarp_munitions/client.lua
local A=FloridaRPMunitions
local frame
local bg=Color(13,23,34)
local panel=Color(25,42,55)
local line=Color(57,78,95)
local white=Color(234,242,248)
local muted=Color(163,186,202)
local accent=Color(72,152,211)
local danger=Color(169,65,57)
surface.CreateFont("FRM2_Heading",{font="Roboto",size=27,weight=900})
surface.CreateFont("FRM2_Normal",{font="Roboto",size=19,weight=600})
surface.CreateFont("FRM2_Small",{font="Roboto",size=16,weight=500})

local function button(parent,text,color,height,fn)
    local b=vgui.Create("DButton",parent)
    b:Dock(TOP);b:DockMargin(0,0,0,8);b:SetTall(height)
    b:SetText("")
    b.Paint=function(self,w,h)
        local c=self:IsHovered() and Color(math.min(color.r+20,255),math.min(color.g+20,255),math.min(color.b+20,255)) or color
        draw.RoundedBox(5,0,0,w,h,c)
        draw.SimpleText(text,"FRM2_Normal",w/2,h/2,white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    b.DoClick=fn
    return b
end
local function label(parent,text,font,height)
    local l=vgui.Create("DLabel",parent)
    l:Dock(TOP);l:DockMargin(0,0,0,5);l:SetTall(height)
    l:SetFont(font);l:SetTextColor(muted);l:SetText(text);l:SetWrap(true)
    return l
end
local function send(ent,action,class)
    if not IsValid(ent) then return end
    net.Start("FRM_ActionV2");net.WriteEntity(ent);net.WriteUInt(action,2)
    if action==1 then net.WriteString(class) end
    net.SendToServer()
end

net.Receive("FRM_MenuV2",function()
    local ent=net.ReadEntity()
    local allowed,raid=net.ReadBool(),net.ReadBool()
    local minPolice,seconds=net.ReadUInt(16),net.ReadUInt(16)
    local items={}
    local count=net.ReadUInt(8)
    for i=1,count do
        items[i]={class=net.ReadString(),name=net.ReadString(),group=net.ReadString()}
    end
    if not IsValid(ent) then return end
    if IsValid(frame) then frame:Close() end
    frame=vgui.Create("DFrame")
    frame:SetSize(math.min(680,ScrW()-30),math.min(590,ScrH()-36))
    frame:Center();frame:SetTitle("");frame:ShowCloseButton(true);frame:MakePopup()
    frame.Paint=function(self,w,h)
        draw.RoundedBox(8,0,0,w,h,bg)
        draw.RoundedBox(0,0,0,w,5,accent)
        draw.SimpleText("ARMURERIE DE POLICE","FRM2_Heading",19,12,white)
    end
    frame:DockPadding(18,55,18,12)
    frame.Think=function(self)
        if not IsValid(ent) or LocalPlayer():GetPos():DistToSqr(ent:GetPos())>180^2 then self:Close() end
    end
    if allowed then
        label(frame,"Ravitaillement gratuit • toutes les munitions M9K","FRM2_Normal",27)
        button(frame,"RÉAPPROVISIONNER MES ARMES",accent,44,function()send(ent,0)end)
        label(frame,"Choisis un pistolet ou une arme automatique légère. Le choix remplace une arme déjà détenue de la même famille.","FRM2_Small",44)
        local selected
        local footer=vgui.Create("DPanel",frame)
        footer:Dock(BOTTOM);footer:SetTall(53);footer:DockMargin(0,8,0,0);footer.Paint=function()end
        button(footer,"ÉQUIPER / REMPLACER L'ARME",accent,47,function()
            if selected then send(ent,1,selected.class) end
        end)
        local list=vgui.Create("DListView",frame)
        list:Dock(FILL);list:SetMultiSelect(false)
        list:AddColumn("Catégorie"):SetFixedWidth(math.min(190,math.floor(frame:GetWide()*0.32)))
        list:AddColumn("Arme installée")
        for _,item in ipairs(items) do
            local row=list:AddLine(A.GroupLabels[item.group] or item.group,item.name)
            row.FRMItem=item
        end
        list.OnRowSelected=function(_,_,row) selected=row.FRMItem end
        list.DoDoubleClick=function(_,_,row) if row.FRMItem then send(ent,1,row.FRMItem.class) end end
        if #items==0 then
            label(frame,"Aucune arme compatible trouvée. Vérifie les packs M9K installés.","FRM2_Small",40)
        end
    else
        label(frame,"Accès de service interdit.","FRM2_Normal",36)
        if raid then
            label(frame,"Braquage RP de l'armurerie : "..minPolice.." policiers en ville minimum, "..seconds.." secondes d'interaction.","FRM2_Normal",60)
            label(frame,"Butin possible : une arme de poing et une automatique légère si tes emplacements sont libres. Munitions limitées.","FRM2_Small",66)
            button(frame,"LANCER LE BRAQUAGE",danger,50,function()
                send(ent,2)
                if IsValid(frame) then frame:Close() end
            end)
        else
            label(frame,"Cette armurerie est exclusivement réservée aux unités autorisées.","FRM2_Small",50)
        end
    end
end)

