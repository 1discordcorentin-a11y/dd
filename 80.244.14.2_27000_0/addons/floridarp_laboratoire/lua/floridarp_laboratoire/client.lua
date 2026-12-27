-- oink.industries
-- lua source: addons/floridarp_laboratoire/lua/floridarp_laboratoire/client.lua
local A,C=FloridaRPLabo,FloridaRPLabo.Config
local frame,data
local bg=Color(18,26,30)
local panel=Color(30,43,46)
local border=Color(50,67,69)
local green=Color(79,204,154)
local gold=Color(231,180,79)
local red=Color(236,114,92)
local muted=Color(171,188,186)
local white=Color(239,245,243)
surface.CreateFont("FRL_Title",{font="Roboto",size=25,weight=800})
surface.CreateFont("FRL_Text",{font="Roboto",size=17,weight=500})
surface.CreateFont("FRL_Small",{font="Roboto",size=14,weight=500})
surface.CreateFont("FRL_Number",{font="Roboto",size=29,weight=800})

local function read()
    local d={}
    d.e=net.ReadEntity()
    d.role=net.ReadUInt(2);d.police=net.ReadBool();d.policeOnline=net.ReadUInt(8)
    d.locked=net.ReadBool();d.open=net.ReadBool()
    d.supplies=net.ReadUInt(32);d.cannabis=net.ReadUInt(32);d.meth=net.ReadUInt(32);d.treasury=net.ReadUInt(32)
    d.cargoC=net.ReadUInt(16);d.cargoM=net.ReadUInt(16);d.cargoValue=net.ReadUInt(32)
    d.raidCooldown=net.ReadUInt(16)
    return d
end

local function action(id)
    if not data or not IsValid(data.e) then return end
    net.Start("frl_action");net.WriteEntity(data.e);net.WriteUInt(id,4);net.SendToServer()
end

local function button(parent,title,id,primary,allowed)
    local b=vgui.Create("DButton",parent)
    b:Dock(TOP);b:DockMargin(0,0,0,8);b:SetTall(42);b:SetText("")
    b.Paint=function(self,w,h)
        local on=self:IsEnabled()
        local fill=not on and Color(39,49,51) or (primary and green or border)
        if on and self:IsHovered() then fill=primary and Color(115,226,181) or Color(65,84,85) end
        draw.RoundedBox(6,0,0,w,h,fill)
        local text=isfunction(title) and title() or title
        draw.SimpleText(text,"FRL_Text",w/2,h/2,on and (primary and bg or white) or muted,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    b.Think=function(self)
        self:SetEnabled(data~=nil and not data.locked and (not allowed or allowed()))
    end
    b.DoClick=function()action(id)end
    return b
end
local function cargoCount()return data.cargoC+data.cargoM end
local function field(x,y,label,value,color)
    draw.SimpleText(label,"FRL_Small",x,y,muted)
    draw.SimpleText(value,"FRL_Number",x,y+17,color or white)
end

local function show(d)
    if not IsValid(d.e) then return end
    data=d
    if IsValid(frame) then frame:Remove() end
    local kind=d.e:GetKind()
    frame=vgui.Create("DFrame")
    frame:SetSize(math.min(600,ScrW()-30),math.min(470,ScrH()-30))
    frame:Center();frame:SetTitle("");frame:ShowCloseButton(true);frame:SetDraggable(false);frame:MakePopup()
    frame:DockPadding(18,50,18,12)
    frame.Paint=function(_,w,h)
        draw.RoundedBox(9,0,0,w,h,bg)
        draw.SimpleText("FLORIDA RP  •  LABORATOIRE","FRL_Small",18,11,green)
        draw.SimpleText(A.Kinds[kind].name,"FRL_Title",18,26,white)
    end

    local scroll=vgui.Create("DScrollPanel",frame)
    scroll:Dock(FILL)
    local metrics=vgui.Create("DPanel",scroll)
    metrics:Dock(TOP);metrics:DockMargin(0,8,0,12)
    metrics:SetTall(150)
    metrics.Paint=function(_,w,h)
        if not data or not IsValid(data.e) then return end
        draw.RoundedBox(6,0,0,w,h,panel)
        local right=math.floor(w/2)+8
        if kind==1 then
            field(14,12,"Fournitures RP",data.supplies.." / "..C.SupplyCapacity)
            field(right,12,"Caisse de l'organisation",A.Money(data.treasury),green)
            draw.SimpleText("Stock cannabis : "..data.cannabis.."  |  Stock méthamphétamine : "..data.meth,"FRL_Text",14,88,white)
            draw.SimpleText(data.open and "Production ouverte" or "Production suspendue","FRL_Small",14,119,data.open and green or red)
        elseif kind==2 or kind==3 then
            local prod=C.Products[kind]
            field(14,12,"Kits RP disponibles",tostring(data.supplies))
            field(right,12,"Prime par lot",A.Money(prod.producerPay),green)
            local busy=data.e:GetBusy()
            local percent=busy and math.Clamp((CurTime()-data.e:GetStartedAt())/math.max(1,data.e:GetEndsAt()-data.e:GetStartedAt()),0,1) or 0
            draw.SimpleText(busy and ("Cycle RP • "..math.ceil(math.max(0,data.e:GetEndsAt()-CurTime())).." s") or ("Cycle : "..prod.cycle.." secondes"),"FRL_Text",14,83,busy and gold or white)
            draw.RoundedBox(4,14,116,w-28,9,border)
            if percent>0 then draw.RoundedBox(4,14,116,(w-28)*percent,9,green) end
        elseif kind==4 then
            field(14,12,"Lots cannabis",tostring(data.cannabis))
            field(right,12,"Lots méthamphétamine",tostring(data.meth))
            draw.SimpleText("Cargaison : "..cargoCount().." / "..C.CargoCapacity.." lots","FRL_Text",14,88,white)
            draw.SimpleText("Valeur de livraison : "..A.Money(data.cargoValue),"FRL_Text",14,118,green)
        elseif kind==5 then
            field(14,12,"Valeur de la cargaison",A.Money(data.cargoValue),green)
            field(right,12,"Commission",A.Money(math.floor(data.cargoValue*C.ResellerCommissionPercent/100)),gold)
            draw.SimpleText(data.cargoC.." cannabis RP  •  "..data.cargoM.." méthamphétamine RP","FRL_Text",14,87,white)
            draw.SimpleText("Minimum par livraison : "..A.Money(C.MinShipmentValue),"FRL_Small",14,119,muted)
        elseif kind==6 then
            field(14,12,"Contenu du coffre",A.Money(data.treasury),green)
            local busy=data.e:GetBusy()
            local percent=busy and math.Clamp((CurTime()-data.e:GetStartedAt())/math.max(1,data.e:GetEndsAt()-data.e:GetStartedAt()),0,1) or 0
            local label=busy and ("Opération en cours — "..math.ceil(math.max(0,data.e:GetEndsAt()-CurTime())).." s")
                or (data.raidCooldown>0 and ("Protection : "..data.raidCooldown.." s") or "Coffre disponible")
            draw.SimpleText(label,"FRL_Text",14,75,busy and gold or muted)
            draw.RoundedBox(4,14,102,w-28,9,border)
            if percent>0 then draw.RoundedBox(4,14,102,(w-28)*percent,9,red) end
            if data.role~=1 and not data.police then
                draw.SimpleText("Policiers en service : "..data.policeOnline.." / "..C.MinimumPoliceForRobbery,"FRL_Small",14,123,muted)
            end
        end
    end

    if kind==1 and d.role==1 then
        button(scroll,"Acheter "..C.SupplyPack.." kits RP • "..A.Money(C.SupplyPackPrice),1,true,
            function()return data.supplies+C.SupplyPack<=C.SupplyCapacity end)
        button(scroll,function()return data.open and "Suspendre les nouveaux cycles" or "Autoriser la production" end,2,false)
    elseif (kind==2 or kind==3) and d.role==2 then
        button(scroll,"Commencer un lot RP",4,true,function()
            return data.open and data.supplies>0 and not data.e:GetBusy()
        end)
    elseif kind==4 and d.role==3 then
        button(scroll,"Charger 1 lot cannabis RP",5,true,function()return cargoCount()<C.CargoCapacity and data.cannabis>0 end)
        button(scroll,"Charger 1 lot méthamphétamine RP",6,false,function()return cargoCount()<C.CargoCapacity and data.meth>0 end)
    elseif kind==5 and d.role==3 then
        button(scroll,"Livrer et vendre la cargaison",7,true,function()return data.cargoValue>=C.MinShipmentValue end)
    elseif kind==6 and d.role==1 then
        button(scroll,"Retirer la caisse",3,true,function()return data.treasury>0 and not data.e:GetBusy() end)
    elseif kind==6 then
        button(scroll,d.police and "Effectuer une saisie RP" or "Braquer le coffre",8,true,function()
            return data.treasury>0 and not data.e:GetBusy() and data.raidCooldown==0
                and (data.police or data.policeOnline>=C.MinimumPoliceForRobbery)
        end)
    end

    local hint=vgui.Create("DLabel",scroll)
    hint:Dock(TOP);hint:DockMargin(4,3,4,0);hint:SetFont("FRL_Small");hint:SetTextColor(muted);hint:SetWrap(true)
    hint:SetTall(45)
    if kind==6 and d.role~=1 then
        hint:SetText("Reste devant le coffre pendant toute l'opération. Quitter la zone interrompt la saisie ou le braquage.")
    elseif kind==5 then hint:SetText("Le montant de la vente alimente le coffre. La commission est versée au revendeur séparément.")
    elseif kind==2 or kind==3 then hint:SetText("Action fictive en un clic. Reste dans le laboratoire jusqu'à la fin du cycle.")
    elseif kind==4 then hint:SetText("Les lots transportés sont perdus en cas de mort, de déconnexion ou de changement de métier.")
    else hint:SetText("Stocks et caisse communs sauvegardés automatiquement.") end

    local nextRefresh=0
    frame.Think=function(s)
        local p=LocalPlayer()
        if not data or not IsValid(data.e) or not IsValid(p) or not p:Alive()
            or A.Role(p)~=data.role or p:EyePos():DistToSqr(data.e:GetPos())>(C.UseDistance+45)^2 then
            s:Remove() return
        end
        if CurTime()>=nextRefresh then nextRefresh=CurTime()+2;action(0) end
    end
end
net.Receive("frl_open",function()show(read())end)
net.Receive("frl_update",function()
    local d=read()
    if IsValid(frame) and data and IsValid(d.e) and d.e==data.e then data=d end
end)

