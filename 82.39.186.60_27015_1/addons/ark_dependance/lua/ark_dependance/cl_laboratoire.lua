-- oink.industries
-- lua source: addons/ark_dependance/lua/ark_dependance/cl_laboratoire.lua
local L,C=ARK_LAB,ARK_LAB.Config
local gold=Color(255,204,24)
local ink=Color(14,14,18)
local muted=Color(178,175,164)
local icon=Material("ark_items/medical/medicament_medical.png","noclamp")
local fallback=Material("icon16/pill.png")
surface.CreateFont("ArkLab_World",{font="JANSINA",size=25,weight=400})
surface.CreateFont("ArkLab_WorldSmall",{font="Roboto",size=18,weight=500})
function L.DrawHint(e)
    local p=LocalPlayer()
    if not IsValid(p) or p:GetPos():DistToSqr(e:GetPos())>350*350 then return end
    local a=Angle(0,EyeAngles().y-90,90)
    local stage=e:GetNWInt("ArkLab_Stage",0)
    local label=e:GetClass()=="ark_pharmacien" and "Pharmacien" or C.Stages[L.Classes[e:GetClass()]].name
    cam.Start3D2D(e:GetPos()+Vector(0,0,e:OBBMaxs().z+12),a,0.15)
    draw.SimpleTextOutlined(label,"ArkLab_World",0,-23,color_white,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP,1,ink)
    draw.SimpleTextOutlined(stage>0 and "E · Voir le lot" or "E · Interagir","ArkLab_WorldSmall",0,5,gold,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP,1,ink)
    cam.End3D2D()
end
local current
local function state(f)
    local e=f.Entity
    local stage=e:GetNWInt("ArkLab_Stage",0)
    local elapsed=f.ServerTime+RealTime()-f.Opened-e:GetNWInt("ArkLab_Finish",0)
    local remain=math.max(0,math.ceil(-elapsed))
    local mine=stage==0 or e:GetNWInt("ArkLab_Owner",0)==LocalPlayer():GetNWInt("CharacterId",0)
    if not mine and elapsed>=C.AbandonDelay then mine,stage=true,0 end -- lot abandonne : machine libre
    if e:GetClass()=="ark_pharmacien" then
        local reason=f.Reserve>=30 and "Disponible lorsque votre réserve passe sous 30 %."
            or C.SingleDoseInBag and f.Count>0 and "Vous possédez déjà une dose dans votre sac."
            or f.Money<C.DosePrice and "Vous n'avez pas assez de ryōs." or "Une dose sera ajoutée à votre inventaire."
        return "Acheter une dose",reason,0
    end
    if not mine then return "Vérifier la disponibilité","Cette machine est occupée par un autre personnage.",0 end
    if stage==0 then
        if L.Classes[e:GetClass()]==1 then return "Démarrer la préparation","Fournitures : "..C.BatchPrice.." ryōs · "..C.BatchYield.." doses par lot",0 end
        return "Charger le plateau","Apportez le plateau sorti de la machine précédente.",0
    end
    if remain>0 then return "Vérifier la préparation","Préparation en cours · "..remain.." s restantes",1-remain/C.Stages[stage].duration end
    if stage<#C.Stages then return "Sortir le plateau","Étape terminée. Transportez le plateau avec E.",1 end
    return "Récupérer les doses","Conditionnement terminé. Votre lot est prêt.",1
end
net.Receive("ArkLab_Open",function()
    local e=net.ReadEntity()
    local epoch=net.ReadUInt(32)
    local reserve,count,money=net.ReadUInt(8),net.ReadUInt(16),net.ReadUInt(32)
    if not IsValid(e) or not L.Classes[e:GetClass()] then return end
    if ARK_MENU and ARK_MENU.Locked and ARK_MENU:IsAnyOpen() then return end
    if IsValid(current) then current:Close() end
    local f=vgui.Create("DFrame");current=f
    f.Entity=e;f.Reserve=reserve;f.Count=count;f.Money=money;f.ServerTime=epoch;f.Opened=RealTime()
    L.ServerOffset=epoch-os.time()
    local k=math.min(ScrW()/1000,ScrH()/650,1)
    local function S(n) return math.floor(n*k) end
    for key,v in pairs({Title={"JANSINA",36},Text={"Roboto",20},Small={"Roboto",16},Button={"JANSINA",24}}) do
        surface.CreateFont("ArkLab_"..key,{font=v[1],size=S(v[2]),weight=500,extended=true})
    end
    f:SetSize(S(740),S(470));f:Center();f:SetTitle("");f:ShowCloseButton(false);f:SetDraggable(false)
    f.NoOpenFade=true
    if ARK_MENU and not ARK_MENU:Set(f) then f:Remove();return end
    -- Apres fermeture de l'ancien menu : celle-ci peut rendre la souris au jeu.
    f:MakePopup();f:SetMouseInputEnabled(true);f:SetKeyboardInputEnabled(true)
    local button=vgui.Create("DButton",f)
    button:SetPos(S(28),S(391));button:SetSize(S(684),S(52));button:SetText("");button:SetCursor("hand")
    button.Paint=function(self,w,h)
        self.Hover=Lerp(math.min(1,FrameTime()*12),self.Hover or 0,self:IsHovered() and 1 or 0)
        surface.SetDrawColor(f.Pending and Color(90,86,65) or Color(255,204+self.Hover*25,24+self.Hover*45))
        surface.DrawRect(0,S(2)*(1-self.Hover),w,h-S(2))
        local label=state(f)
        draw.SimpleText(f.Pending and "Traitement…" or label,"ArkLab_Button",w/2,h/2,ink,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    button.DoClick=function()
        if f.Pending then return end
        if RealTime()<(f.NextAction or 0) then f.Feedback="Patientez un instant avant de réessayer.";return end
        f.NextAction=RealTime()+1.1
        f.Pending=RealTime();f.Feedback=nil
        surface.PlaySound("UI/buttonclick.wav")
        net.Start("ArkLab_Action");net.WriteEntity(e);net.SendToServer()
    end
    local close=vgui.Create("DButton",f);close:SetPos(S(676),S(16));close:SetSize(S(46),S(46));close:SetText("")
    close.Paint=function(self,w,h) draw.SimpleText("×","ArkLab_Title",w/2,h/2,self:IsHovered() and gold or color_white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER) end
    close.DoClick=function() f:Close() end
    f.Paint=function(_,w,h)
        surface.SetDrawColor(ink);surface.DrawRect(0,0,w,h)
        surface.SetDrawColor(gold);surface.DrawRect(0,0,S(5),h)
        local npc=e:GetClass()=="ark_pharmacien"
        draw.SimpleText(npc and "Pharmacien" or C.Stages[L.Classes[e:GetClass()]].name,"ArkLab_Title",S(28),S(23),color_white)
        draw.SimpleText(npc and "DISPENSAIRE · ARKAÏA" or "LABORATOIRE · SUIVI DU LOT","ArkLab_Small",S(30),S(69),gold)
        surface.SetDrawColor(30,30,35);surface.DrawRect(S(28),S(110),S(160),S(164))
        surface.SetMaterial(icon:IsError() and fallback or icon);surface.SetDrawColor(255,255,255)
        surface.DrawTexturedRect(S(40),S(122),S(136),S(136))
        draw.SimpleText("Meth Labo 99%","ArkLab_Title",S(212),S(124),color_white)
        draw.SimpleText(npc and (string.Comma(C.DosePrice).." ryōs · une dose") or (C.BatchYield.." doses · lot personnel"),"ArkLab_Text",S(212),S(174),gold)
        draw.SimpleText(npc and ("Votre réserve : "..f.Reserve.." %") or "Préparation → Stabilisation → Conditionnement","ArkLab_Small",S(212),S(214),muted)
        local _,reason,progress=state(f)
        if not npc then
            surface.SetDrawColor(44,44,49);surface.DrawRect(S(28),S(287),S(684),S(6))
            surface.SetDrawColor(gold);surface.DrawRect(S(28),S(287),S(684)*math.Clamp(progress,0,1),S(6))
        end
        draw.SimpleText(reason,"ArkLab_Small",S(28),S(309),muted)
        draw.SimpleText(f.Feedback or "","ArkLab_Small",S(28),S(345),f.Success and Color(135,215,165) or Color(255,151,128))
    end
    f.Think=function(self)
        if not IsValid(e) or not IsValid(LocalPlayer()) or LocalPlayer():GetPos():DistToSqr(e:GetPos())>C.Range*C.Range then self:Close();return end
        if self.Pending and RealTime()-self.Pending>4 then self.Pending=nil;self.Feedback="Aucune réponse. Fermez puis rouvrez le menu avec E." end
        if RealTime()-self.Opened>58 then self:Close() end
    end
    f.OnKeyCodePressed=function(_,key) if key==KEY_ESCAPE then f:Close() end end
    surface.PlaySound("buttons/button9.wav")
end)
net.Receive("ArkLab_Result",function()
    local e=net.ReadEntity();local ok=net.ReadBool();local message=net.ReadString()
    local reserve,count,money=net.ReadUInt(8),net.ReadUInt(16),net.ReadUInt(32)
    if not IsValid(current) or current.Entity~=e then return end
    current.Pending=nil;current.Feedback=message;current.Success=ok
    current.Reserve=reserve;current.Count=count;current.Money=money
    surface.PlaySound(ok and "buttons/button14.wav" or "buttons/button10.wav")
end)

