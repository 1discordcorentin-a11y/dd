-- oink.industries
-- lua source: addons/floridarp_imprimante/lua/floridarp_imprimante/client.lua
local addon = FloridaRPBankPrinter
local cfg = addon.Config
local frame
local bg = Color(19, 27, 31)
local panel = Color(29, 40, 45)
local line = Color(52, 69, 74)
local main = Color(80, 204, 154)
local scarlet = Color(235, 119, 89)
local muted = Color(165, 181, 185)
local white = Color(242, 245, 245)

surface.CreateFont("FRPPrinter_Title", {font="Roboto", size=25, weight=700})
surface.CreateFont("FRPPrinter_Funds", {font="Roboto", size=38, weight=800})
surface.CreateFont("FRPPrinter_Normal", {font="Roboto", size=17, weight=500})
surface.CreateFont("FRPPrinter_Small", {font="Roboto", size=14, weight=500})

local function ask(e, id)
    if not IsValid(e) then return end
    net.Start("frp_bankprinter_action")
    net.WriteEntity(e)
    net.WriteUInt(id,4)
    net.SendToServer()
end

local function makeButton(parent, title, action, primary)
    local b = vgui.Create("DButton",parent)
    b:SetText("")
    b:SetCursor("hand")
    b.Label = title
    b.Paint = function(s,w,h)
        local enabled = s:IsEnabled()
        local fill = primary and main or Color(45,59,64)
        if not enabled then fill = Color(39,48,53) elseif s:IsHovered() then fill = primary and Color(113,225,182) or Color(59,77,82) end
        draw.RoundedBox(5,0,0,w,h,fill)
        local ink = enabled and (primary and Color(12,40,28) or white) or muted
        draw.SimpleText(s.Label,"FRPPrinter_Normal",w/2,h/2,ink,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    b.DoClick = action
    return b
end

local function meter(w,h,title,value,max,unit,warning)
    local fraction = math.Clamp(value/math.max(1,max),0,1)
    draw.SimpleText(title,"FRPPrinter_Small",0,0,muted)
    draw.SimpleText(tostring(value)..unit,"FRPPrinter_Small",w,0,white,TEXT_ALIGN_RIGHT)
    draw.RoundedBox(3,0,23,w,7,line)
    if fraction>0 then draw.RoundedBox(3,0,23,w*fraction,7,warning and scarlet or main) end
end

-- Les policiers, voleurs et autres métiers voient seulement le contenu
-- du bac et le bouton de récupération. Aucun réglage propriétaire.
local function openCollection(e)
    frame = vgui.Create("DFrame")
    frame:SetSize(370,230)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(false)
    frame:MakePopup()
    frame.Paint = function(_,w,h)
        draw.RoundedBox(8,0,0,w,h,bg)
        if not IsValid(e) then return end
        draw.SimpleText("FLORIDA RP  /  BANC-01","FRPPrinter_Small",18,16,main)
        draw.SimpleText("Bac de billets","FRPPrinter_Title",18,35,white)
        draw.RoundedBox(6,18,77,w-36,68,panel)
        draw.SimpleText("ARGENT DISPONIBLE","FRPPrinter_Small",28,84,muted)
        draw.SimpleText(addon.Money(e:GetStoredCash()),"FRPPrinter_Funds",28,101,white)
    end
    local close=makeButton(frame,"Fermer",function() if IsValid(frame) then frame:Close() end end,false)
    close:SetPos(250,28); close:SetSize(100,33)
    local collect=makeButton(frame,"Récupérer l'argent",function() ask(e,2) end,true)
    collect:SetPos(18,158); collect:SetSize(334,52)
    frame.Think=function(self)
        local ply=LocalPlayer()
        if not IsValid(e) or not IsValid(ply) or not ply:Alive()
            or ply:EyePos():DistToSqr(e:GetPos()) > (cfg.UseDistance+30)^2 then
            self:Remove()
            return
        end
        collect:SetEnabled(e:GetStoredCash()>0)
    end
end

local function open(e)
    if not IsValid(e) then return end
    if IsValid(frame) then frame:Remove() end
    if e:Getowning_ent() ~= LocalPlayer() or not addon.IsResident(LocalPlayer()) then
        openCollection(e)
        return
    end

    local scale = math.min(1,(ScrW()-30)/620,(ScrH()-30)/540)
    scale = math.max(0.55,scale)
    frame = vgui.Create("DFrame")
    frame:SetSize(620*scale,540*scale)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(false)
    frame:MakePopup()

    local canvas = vgui.Create("DPanel",frame)
    canvas:Dock(FILL)
    frame:DockPadding(0,0,0,0)
    frame.Paint = function(_,w,h) draw.RoundedBox(8,0,0,w,h,bg) end
    canvas.Paint = function(_,w,h)
        if not IsValid(e) then return end
        local sx, sy = w/620,h/540
        draw.SimpleText("FLORIDA RP  /  BANC-01","FRPPrinter_Small",22*sx,15*sy,main)
        draw.SimpleText("Imprimante bancaire","FRPPrinter_Title",22*sx,35*sy,white)
        draw.RoundedBox(6,20*sx,78*sy,580*sx,125*sy,panel)
        draw.SimpleText("CONTENU DU BAC","FRPPrinter_Small",36*sx,92*sy,muted)
        draw.SimpleText(addon.Money(e:GetStoredCash()),"FRPPrinter_Funds",35*sx,109*sy,white)
        local state = e:GetStateCode()
        local stateColor = state==1 and main or (state==0 and muted or scarlet)
        draw.SimpleText(addon.Status[state] or "Indisponible","FRPPrinter_Normal",584*sx,95*sy,stateColor,TEXT_ALIGN_RIGHT)
        draw.SimpleText(addon.Money(cfg.CashPerCycle).." / "..cfg.CycleSeconds.." s","FRPPrinter_Small",584*sx,125*sy,muted,TEXT_ALIGN_RIGHT)
        local amount = math.Clamp(e:GetProgress()/math.max(1,cfg.CycleSeconds),0,1)
        draw.RoundedBox(3,36*sx,164*sy,548*sx,8*sy,line)
        if amount>0 then draw.RoundedBox(3,36*sx,164*sy,548*sx*amount,8*sy,main) end
        draw.SimpleText("Cycle suivant : "..math.max(0,cfg.CycleSeconds-e:GetProgress()).." s","FRPPrinter_Small",36*sx,177*sy,muted)
        draw.SimpleText("Capacité : "..addon.Money(cfg.StorageCapacity),"FRPPrinter_Small",584*sx,177*sy,muted,TEXT_ALIGN_RIGHT)
    end

    local close = makeButton(canvas,"Fermer",function() if IsValid(frame) then frame:Close() end end,false)
    local power = makeButton(canvas,"Marche",function() ask(e,1) end,false)
    local cash = makeButton(canvas,"Récupérer l'argent",function() ask(e,2) end,true)
    local paper = makeButton(canvas,"Papier  •  "..addon.Money(cfg.PaperCost),function() ask(e,3) end,false)
    local ink = makeButton(canvas,"Encre  •  "..addon.Money(cfg.InkCost),function() ask(e,4) end,false)
    local battery = makeButton(canvas,"Batterie  •  "..addon.Money(cfg.BatteryCost),function() ask(e,5) end,false)
    local jam = makeButton(canvas,"Débloquer",function() ask(e,6) end,false)
    local repair = makeButton(canvas,"Entretien  •  "..addon.Money(cfg.MaintenanceCost),function() ask(e,7) end,false)

    local rows = {}
    for i = 1,6 do rows[i] = vgui.Create("DPanel",canvas) end
    local function paintMeter(p,label,get,max,unit,isWarning)
        p.Paint=function(_,w,h)
            if not IsValid(e) then return end
            local value=e[get](e)
            meter(w,h,label,value,max,unit,isWarning(value))
        end
    end
    paintMeter(rows[1],"Papier","GetPaper",cfg.PaperCapacity,"",function(v)return v<=3 end)
    paintMeter(rows[2],"Encre","GetInk",cfg.InkCapacity,"",function(v)return v<=3 end)
    paintMeter(rows[3],"Batterie","GetBattery",cfg.BatteryCapacity,"",function(v)return v<=3 end)
    paintMeter(rows[4],"État des rouleaux","GetCondition",100,"%",function(v)return v<20 end)
    paintMeter(rows[5],"Température","GetTemperature",cfg.OverheatLimit," °C",function(v)return v>=cfg.OverheatLimit-10 end)
    paintMeter(rows[6],"Intégrité","GetDurability",cfg.MaxHealth," PV",function(v)return v<cfg.MaxHealth/4 end)

    canvas.PerformLayout = function(_,w,h)
        local sx,sy=w/620,h/540
        local function rect(obj,x,y,ww,hh)
            obj:SetPos(x*sx,y*sy);obj:SetSize(ww*sx,hh*sy)
        end
        rect(close,500,24,100,34)
        rect(cash,20,216,360,38)
        rect(power,392,216,208,38)
        rect(rows[1],20,275,181,35)
        rect(rows[2],219,275,181,35)
        rect(rows[3],419,275,181,35)
        rect(paper,20,322,181,36)
        rect(ink,219,322,181,36)
        rect(battery,419,322,181,36)
        rect(rows[4],20,381,181,35)
        rect(rows[5],219,381,181,35)
        rect(rows[6],419,381,181,35)
        rect(jam,20,439,280,42)
        rect(repair,320,439,280,42)
    end

    local hint=vgui.Create("DLabel",canvas)
    hint:SetFont("FRPPrinter_Small")
    hint:SetTextColor(muted)
    hint:SetText("Les impressions reprennent automatiquement après refroidissement.")
    hint:Dock(BOTTOM)
    hint:DockMargin(20*scale,0,20*scale,12*scale)
    hint:SetTall(28*scale)
    hint:SetWrap(true)

    frame.Think = function(self)
        if not IsValid(e) or not IsValid(LocalPlayer()) or not addon.IsResident(LocalPlayer())
            or e:Getowning_ent()~=LocalPlayer()
            or LocalPlayer():EyePos():DistToSqr(e:GetPos()) > (cfg.UseDistance+30)^2 then
            self:Remove()
            return
        end
        power.Label=e:GetPowerOn() and "Arrêter" or "Démarrer"
        cash:SetEnabled(e:GetStoredCash()>0)
        paper:SetEnabled(e:GetPaper()<cfg.PaperCapacity)
        ink:SetEnabled(e:GetInk()<cfg.InkCapacity)
        battery:SetEnabled(e:GetBattery()<cfg.BatteryCapacity)
        local busy=e:GetServiceUntil()>0
        jam:SetEnabled(e:GetJammed() and not busy)
        repair:SetEnabled(not busy and (e:GetCondition()<100 or e:GetDurability()<cfg.MaxHealth or e:GetJammed()))
    end
end

net.Receive("frp_bankprinter_open",function()
    open(net.ReadEntity())
end)

