-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_bf9d0470b89e.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_police/lua/","realistic_police/client/cl_rpt_notify.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

Realistic_Police.Notify = Realistic_Police.Notify or {}

function RealisticPoliceNotify(msg, time)
    if not isnumber(time) then time = 5 end
    
    if not Realistic_Police.UseDarkRPNotify then
        Realistic_Police.Notify[#Realistic_Police.Notify + 1] = {
            ["msg"] = msg,
            ["time"] = CurTime() + (time or 5),
            ["mat"] = Material("jail.png"), 
        }
    else
        notification.AddLegacy(msg, NOTIFY_GENERIC, time)
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 824e54f557a929d58164cd0e8660903c2add566e6db5c7cee888a78be008582c

function Realistic_Police.DrawNotification()
    if Realistic_Police.Notify and #Realistic_Police.Notify > 0 then 
        for k,v in ipairs(Realistic_Police.Notify) do 
            surface.SetFont("rpt_font_20")

            local sizeText = surface.GetTextSize(v.msg)

            local RPS, RPTScrH = ScrW(), ScrH()

            if not isnumber(v.RLerp) then v.RLerp = -sizeText end 
            if not isnumber(v.RLerpY) then v.RLerpY = (RPTScrH*0.055*k)-RPTScrH*0.038 end

            if v.time > CurTime() then
                v.RLerp = Lerp(FrameTime()*3, v.RLerp, RPS*0.02)
            else
                v.RLerp = Lerp(FrameTime()*3, v.RLerp, (-RPS*0.25 - sizeText))
                if v.RLerp < (-RPS*0.15 - sizeText) then 
                    Realistic_Police.Notify[k] = nil 
                    Realistic_Police.Notify = table.ClearKeys(Realistic_Police.Notify) 
                end
            end 
            
            v.RLerpY = Lerp(FrameTime()*8, v.RLerpY, (RPTScrH*0.055*k)-RPTScrH*0.038)
 
            local posy = v.RLerpY
            local incline = RPTScrH*0.055

            local leftPart = {
                {x = v.RLerp, y = posy},
                {x = v.RLerp + incline + sizeText + RPTScrH*0.043, y = posy},
                {x = v.RLerp + RPTScrH*0.043 + sizeText + RPTScrH*0.043, y = posy + RPTScrH*0.043},
                {x = v.RLerp, y = posy + RPTScrH*0.043},
            }
            
            surface.SetDrawColor(Realistic_Police.Colors["darkblue"])
            draw.NoTexture()
            surface.DrawPoly(leftPart)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c

            local rightPart = {
                {x = v.RLerp, y = posy},
                {x = v.RLerp + incline, y = posy},
                {x = v.RLerp + RPTScrH*0.043, y = posy + RPTScrH*0.043},
                {x = v.RLerp, y = posy + RPTScrH*0.043},
            }
            
            surface.SetDrawColor(Realistic_Police.Colors["lightblue"])
            draw.NoTexture()
            surface.DrawPoly(rightPart)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

            surface.SetDrawColor(Realistic_Police.Colors["white"])
            surface.SetMaterial(v.mat)
            surface.DrawTexturedRect(v.RLerp + RPS*0.006, v.RLerpY + RPTScrH*0.007, RPTScrH*0.027, RPTScrH*0.027)

            draw.SimpleText(v.msg, "rpt_font_20", v.RLerp + RPS*0.037, v.RLerpY + RPTScrH*0.041/2, Realistic_Police.Colors["white"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end 
    end
end

hook.Add("DrawOverlay", "Realistic_Police:DrawNotification", function()
    Realistic_Police.DrawNotification()
end)
]=])
A("addons/gms_police/lua/","realistic_police/client/cl_rpt_report.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

function Realistic_Police.ReportMenu(RPTFrame, RPTable, RPTSendEntity, RPTIndex)
    local RpRespX, RpRespY = ScrW(), ScrH()
    local TimesDay = os.date("%d/%m/%Y", os.time())
    local RPTActivate = false 
    local RPTEntity = nil 

    local RPTValue = 150
    local RPTTarget = 300
    local speed = 5

    local RPTMenu = vgui.Create("DFrame", RPTFrame)
	RPTMenu:SetSize(RpRespX*0.794, RpRespY*0.8)
    RPTMenu:SetPos(0, 0)
	RPTMenu:ShowCloseButton(false)
	RPTMenu:SetDraggable(false)
	RPTMenu:SetTitle("")
    RPTMenu.Paint = function(self,w,h)
        RPTValue = Lerp( speed * FrameTime(), RPTValue, RPTTarget )
        surface.SetDrawColor( Color(Realistic_Police.Colors["black25"].r, Realistic_Police.Colors["black25"].g, Realistic_Police.Colors["black25"].b, RPTValue) )
		surface.DrawRect( 0, 0, w, h )	

        surface.SetDrawColor( Color(Realistic_Police.Colors["black15"].r, Realistic_Police.Colors["black15"].g, Realistic_Police.Colors["black15"].b, RPTValue) )
        surface.DrawRect( 0, 0, w + 10, h*0.045 )	
    end 

    local RPTScroll = vgui.Create("DScrollPanel", RPTMenu)
	RPTScroll:SetSize(RpRespX*0.794, RpRespY*0.7)
    RPTScroll:SetPos(0,  RpRespY*0.1)
    RPTScroll.Paint = function() end 
    local sbar = RPTScroll:GetVBar()
    sbar:SetSize(10,0)
    function sbar.btnUp:Paint() end
    function sbar.btnDown:Paint() end
    function sbar:Paint(w, h)
        surface.SetDrawColor( Realistic_Police.Colors["black100"] )
        surface.DrawRect( 0, 0, w, h )
    end
    function sbar.btnGrip:Paint(w, h)
        surface.SetDrawColor( Realistic_Police.Colors["gray50"] )
        surface.DrawRect( 0, 0, w, h )
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0acbb6034e73a2f7a833ee48b0655d24e68be71bd64f4812d572b231c0b27a30

    local RPTDPanel = vgui.Create("DFrame", RPTScroll)
	RPTDPanel:SetSize(RpRespX*0.4, RpRespY*0.85)
    RPTDPanel:SetPos(RpRespX*0.2, 0)
    RPTDPanel:SetDraggable(false)
    RPTDPanel:ShowCloseButton(false)
    RPTDPanel.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["gray240"] )
        surface.DrawRect( 0, 0, w, h )
    end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c5e47e8f75f54f1cc35fd469434d3489225605175a9e7d51e68c6440bc0e4e7c

    local DLabel = vgui.Create("DLabel", RPTDPanel)
    DLabel:SetSize(RpRespX*0.1,RpRespY*0.1)
    DLabel:SetPos(RpRespX*0.03, 0)
    DLabel:SetText(LocalPlayer():Name())
    DLabel:SetTextColor(Realistic_Police.Colors["black"])
    DLabel:SetFont("rpt_font_21")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

    local DLabel2 = vgui.Create("DLabel", RPTDPanel)
    DLabel2:SetSize(RpRespX*0.1,RpRespY*0.1)
    DLabel2:SetPos(RpRespX*0.29, 0)
    DLabel2:SetText(Realistic_Police.GetSentence("at").." "..TimesDay)
    DLabel2:SetTextColor(Realistic_Police.Colors["black"])
    DLabel2:SetFont("rpt_font_21")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 824e54f557a929d58164cd0e8660903c2add566e6db5c7cee888a78be008582c

    local RPTText = vgui.Create("DTextEntry", RPTDPanel)
    RPTText:SetSize(RpRespX*0.3, RpRespY*0.72)
    RPTText:SetPos(RpRespX*0.05, RpRespY*0.1)
    RPTText:SetMultiline(true) 
    RPTText:SetFont("rpt_font_20")
    if not istable(RPTable) then 
        RPTText:SetValue(Realistic_Police.GetSentence("reportText"))
    else 
        RPTText:SetValue(RPTable["RPTText"]) 
    end
    RPTText:SetDrawLanguageID(false)
    RPTText.Paint = function(self,w,h) 
        self:DrawTextEntryText(Realistic_Police.Colors["black"], Realistic_Police.Colors["black"], Realistic_Police.Colors["black"])
    end 
    RPTText.AllowInput = function( self, stringValue )
        if string.len(RPTText:GetValue()) > 1183 then 
            return true 
        end 
    end
    RPTText.OnChange = function()
        Realistic_Police.HackKey()
    end 
    
    local RPTSteamId = nil 
    local RPTIndexSave = 1
    local RPTDCombobox = vgui.Create("DComboBox", RPTMenu)
    RPTDCombobox:SetSize(RpRespX*0.08, RpRespY*0.03)
    RPTDCombobox:SetPos(RPTMenu:GetWide()*0.9, RpRespY*0.04)
    RPTDCombobox:SetText(Realistic_Police.GetSentence("accusedName"))
    RPTDCombobox:SetTextColor(Realistic_Police.Colors["black"])
    RPTDCombobox:SetFont("rpt_font_8")
    RPTDCombobox.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["gray240"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    RPTDCombobox:AddChoice( Realistic_Police.GetSentence("unknown") )
    for k,v in pairs(player.GetAll()) do 
        if v != LocalPlayer() then 
            RPTDCombobox:AddChoice( v:Name(), v )
        end 
    end 
    function RPTDCombobox:OnSelect( index, text, data )
        RPTActivate = true 
        RPTIndexSave = index 
        Realistic_Police.Clic()
        if text == Realistic_Police.GetSentence("unknown") then 
            RPTEntity = nil
        else 
            RPTEntity = data
        end 
    end
    if istable(RPTable) then 
        RPTDCombobox:Clear()
        RPTActivate = true
        if IsValid(RPTSendEntity) then 
            RPTDCombobox:SetValue(RPTSendEntity:GetName())
        else 
            RPTDCombobox:SetValue(Realistic_Police.GetSentence("unknown")) 
        end 
        RPTSteamId = RPTable["RPTSteamID64"]
        RPTIndexSave = RPTIndex 
        if text == Realistic_Police.GetSentence("unknown") then 
            RPTSteamId = "unknown"
        end 
    end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0acbb6034e73a2f7a833ee48b0655d24e68be71bd64f4812d572b231c0b27a30

    local RPTButtonSave = vgui.Create("DButton", RPTMenu)
    RPTButtonSave:SetSize(RpRespX*0.04, RpRespY*0.03)
    RPTButtonSave:SetPos(RpRespX*0.004,RpRespY*0.04)
    RPTButtonSave:SetText(Realistic_Police.GetSentence("save"))
    RPTButtonSave:SetTextColor(Realistic_Police.Colors["gray200"])
    RPTButtonSave:SetFont("rpt_font_7")
    RPTButtonSave.Paint = function() 
        if RPTButtonSave:IsHovered() then 
            RPTButtonSave:SetTextColor(Realistic_Police.Colors["gray150"]) 
        else 
            RPTButtonSave:SetTextColor(Realistic_Police.Colors["gray200"]) 
        end 
    end 
    RPTButtonSave.DoClick = function()
        if Realistic_Police.JobEditReport[team.GetName(LocalPlayer():Team())] then 
            if IsValid(RPTEntity) then 
                if RPTEntity == LocalPlayer() then RealisticPoliceNotify(Realistic_Police.GetSentence("cantEditSelfSanctions")) return end 
            end 
            if RPTDCombobox:GetValue() == Realistic_Police.GetSentence("unknown") then 
                RPTEntity = nil
            end 
            if RPTActivate then 
                if not istable(RPTable) then 
                    net.Start("RealisticPolice:Report")
                        net.WriteUInt(1, 10)
                        net.WriteString("SaveReport")
                        net.WriteEntity(RPTEntity)
                        net.WriteString(RPTText:GetValue())
                    net.SendToServer()
                else   
                    net.Start("RealisticPolice:Report")
                        net.WriteUInt(RPTIndexSave, 10)
                        net.WriteString("EditReport")
                        net.WriteEntity(RPTSendEntity)
                        net.WriteString(RPTText:GetValue())
                        net.WriteString(RPTDCombobox:GetValue())
                    net.SendToServer()
                end 
                RPTMenu:Remove()
            end 
            timer.Simple(0.4, function()
                if IsValid(RPTScrollLReport) then 
                    Realistic_Police.ActualizeReport(RPTScrollLReport)
                end 
            end ) 
            Realistic_Police.Clic()
        else 
            RealisticPoliceNotify(Realistic_Police.GetSentence("cantDoThat"))
        end 
    end

    local RPTButtonDelete = vgui.Create("DButton", RPTMenu)
    RPTButtonDelete:SetSize(RpRespX*0.04, RpRespY*0.03)
    RPTButtonDelete:SetPos(RpRespX*0.04,RpRespY*0.04)
    RPTButtonDelete:SetText(Realistic_Police.GetSentence("delete"))
    RPTButtonDelete:SetTextColor(Realistic_Police.Colors["gray200"])
    RPTButtonDelete:SetFont("rpt_font_7")
    RPTButtonDelete.Paint = function() 
        if RPTButtonDelete:IsHovered() then 
            RPTButtonDelete:SetTextColor(Realistic_Police.Colors["gray150"]) 
        else 
            RPTButtonDelete:SetTextColor(Realistic_Police.Colors["gray200"]) 
        end 
    end 
    RPTButtonDelete.DoClick = function()
        if Realistic_Police.JobDeleteReport[team.GetName(LocalPlayer():Team())] then 
            if IsValid(RPTEntity) then 
                if RPTEntity == LocalPlayer() then RealisticPoliceNotify(Realistic_Police.GetSentence("cantDeleteSelfSanctions")) return end 
            end 
            if istable(RPTable) then 
                if RPTDCombobox:GetValue() == Realistic_Police.GetSentence("unknown") then 
                    RPTEntity = nil
                end 
                net.Start("RealisticPolice:Report")
                    net.WriteUInt(RPTIndex, 10)
                    net.WriteString("RemoveReport")
                    net.WriteEntity(RPTSendEntity)
                net.SendToServer()
            end 
            timer.Simple(0.2, function()
                if IsValid(RPTScrollLReport) then 
                    Realistic_Police.ActualizeReport(RPTScrollLReport)
                end 
            end ) 
            RPTMenu:Remove()
            Realistic_Police.Clic()
        else    
            RealisticPoliceNotify(Realistic_Police.GetSentence("cantDelete"))
        end 
    end     

    local RPTClose = vgui.Create("DButton", RPTMenu)
    RPTClose:SetSize(RpRespX*0.03, RpRespY*0.028)
    RPTClose:SetPos(RPTMenu:GetWide()*0.9605, RpRespY*0.00448)
    RPTClose:SetText("")
    RPTClose.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["red"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    RPTClose.DoClick = function()
        RPTMenu:Remove()
        Realistic_Police.Clic()
    end     
end 
]=])
A("addons/gms_police/lua/","realistic_police/languages/sh_language_cn.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

Realistic_Police = Realistic_Police or {}
Realistic_Police.Language = Realistic_Police.Language or {}

Realistic_Police.Language["cn"] = {
    ["criminalRecord"] = "犯罪记录",
    ["recordOf"] = "储物柜",
    ["username"] = "姓名",
    ["addUpperCase"] = "添加",
    ["infractionReason"] = "罪行",
    ["create"] = "创建",
    ["cancel"] = "取消",
    ["licenseplate"] = "车牌",
    ["search"] = "搜索",
    ["noVehiclesFound"] = "没有找到车辆",
    ["reportText"] = [[检察官先生/女士，

    本人（姓和名），生于（出生地出生日期），从事（职业），特此通知你对居住在（有关人员或公司的地址名称）的（姓和名/公司名称/组织名称/或X（如不详））进行（犯罪行为）投诉。

    截至(事件发生日期)，本人确实是以下事件的受害者：(请尽可能准确地注明事件的详细情况以及发生地点、事件发生时间和参与犯罪的人员)。我随信附上可能对本案进一步审理有用的任何文件/照片/证据（请附上复印件，不要原件）。

    有几个人目睹了上述犯罪行为。他们是太太/先生（姓和名），住在（证人的地址），可以通过以下号码（证人的电话号码）联系。

    有几个人目睹了上述犯罪行为。他们是夫人/先生（姓和名）。

    检察官先生/女士，请接受我最美好的祝愿，谢谢你，祝你有愉快的一天。

    警务人员签名]],
    ["unknown"] = "未知",
    ["delete"] = "删除",
    ["at"] = "该",
    ["accusedName"] = "被告姓名",
    ["save"] = "保存",
    ["prosecutor"] = "检察官",
    ["accused"] = "已确认",
    ["date"] = "日期",
    ["see"] = "看",
    ["username2"] = "姓名",
    ["allComplaints"] = "所有的投诉",
    ["moveX"] = "X轴位移",
    ["moveY"] = "Y轴位移",
    ["moveZ"] = "Z轴位移",
    ["rotateX"] = "X轴旋转",
    ["rotateY"] = "Y轴旋转",
    ["rotateZ"] = "Z轴旋转",
    ["rotateYY"] = "Y轴旋转",
    ["width"] = "宽度",
    ["height"] = "高度",
    ["configureLicenseplate"] = "选择车辆进行车牌配置。",
    ["placeLicenseplate"] = "把(1)块车牌挂在你车辆的上",
    ["placeLicenseplate2"] = "把(2)块车牌挂在你车辆的上",
    ["undefined"] = "你没有正确的工作来访问computer。",
    ["youWon"] = "你刚刚赢了",
    ["youAddPenality"] = "你增加了一个处罚",
    ["cameraCenter"] = "摄像中心",
    ["cameraSecurityOfCity"] = "市区监控摄像头",
    ["switchCamera"] = "按 使用 键更换摄像头",
    ["cantDelete"] = "你不能删除它",
    ["cantDoThat"] = "你不能这样做",
    ["noSignal"] = "无信号",
    ["connectionProblem"] = "连接错误",
    ["computerMustBeHacked"] = "你必须入侵它才可以打开应用程序。",
    ["cantAffordFine"] = "你没有足够的钱来支付罚款。",
    ["payFine"] = "缴纳罚款",
    ["confirm"] = "确认",
    ["category"] = "类型",
    ["fineBook"] = "罚款书",
    ["noPayFine"] = "没有支付罚款",
    ["personAlreadyHaveFine"] = "这个人已经有罚款了",
    ["vehicleHaveFine"] = "这辆车已经有罚款了",
    ["vehicleCantReceiveFine"] = "不能给这辆车罚款",
    ["noGoodJob"] = "职业错误，不能增加罚单",
    ["userCantReceiveFine"] = "你不能给这名玩家下罚单",
    ["vehicleCantHaveFine"] = "你不能给这辆车下罚单",
    ["richSanctions"] = "你可以增加更多的罚金",
    ["mustSelectPenality"] = "你必须设定罚款金额",
    ["cantAddFineToHimVehicle"] = "你不能给自己的车罚款",
    ["noGoodJobToArrestuser"] = "职业错误，你不能逮捕这个人",
    ["cantArrestPlayer"] = "你不能逮捕这个人",
    ["needHoldPlayerToArrest"] = "你必须抓着玩家才能让他坐牢",
    ["justPaid"] = "你刚付了钱",
    ["cantAfford"] = "你没有足够的钱来做这件事",
    ["arrestMenu"] = "逮捕菜单",
    ["name"] = "名称",
    ["price"] = "价格",
    ["reason"] = "原因",
    ["pay"] = "支付",
    ["arrestedPlayersList"] = "被捕人员名单",
    ["noArrestedPlayer"] = "没有玩家被捕",
    ["noJailPositions"] = "没有设置监狱位置，请联系管理员",
    ["weaponsList"] = "武器列表",
    ["confiscate"] = "充公",
    ["youSurrender"] = "你已投降",
    ["youArrest"] = "你被逮捕了",
    ["years"] = "年",
    ["tooMuchEntities"] = "你有很多实体",
    ["spawnPropText"] = "按[USE]键生成道具",
    ["youUnarrestBy"] = "你被释放了",
    ["youArrestBy"] = "你被逮捕了",
    ["youHaveArrest"] = "逮捕你",
    ["policeCartrunk"] = "警察箱",
    ["cantDeleteSelfSanctions"] = "你不能删除你的惩罚",
    ["cantEditSelfSanctions"] = "你不能编辑你的刑罚",
    ["seconds"] = "秒",
    ["cameraName"] = "相机名称",
    ["cameraConfiguration"] = "相机配置"
}
]=])
A("addons/gms_police/lua/","realistic_police/languages/sh_language_de.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

Realistic_Police = Realistic_Police or {}
Realistic_Police.Language = Realistic_Police.Language or {}

Realistic_Police.Language["de"] = {
    ["criminalRecord"] = "Strafregister",
    ["recordOf"] = "Schließfach von",
    ["username"] = "Name der Person",
    ["addUpperCase"] = "ANZEIGE",
    ["infractionReason"] = "Grund für die Straftat",
    ["create"] = "Erstellen",
    ["cancel"] = "Abbrechen",
    ["licenseplate"] = "Nummernschild",
    ["search"] = "Suche",
    ["noVehiclesFound"] = "Keine Fahrzeuge gefunden",
    ["reportText"] = [[Frau Staatsanwältin, Herr Staatsanwalt,

    Ich, der Unterzeichnete (Vor- und Nachname), geboren am (Geburtsdatum) am (Geburtsort), der den Beruf (Beruf) ausübt, teile Ihnen mit, dass ich Anzeige gegen (Vor- und Nachname / Name des Unternehmens / Name der Organisation / oder X, falls unbekannt), wohnhaft in (Name der Adresse der betreffenden Person oder des Unternehmens), wegen (Qualifikation der Straftat) erstatte.

    Am (Datum des Ereignisses) war ich tatsächlich Opfer des folgenden Sachverhalts: (geben Sie so genau wie möglich die Einzelheiten des Sachverhalts sowie den Ort, an dem er sich ereignet hat, die Uhrzeit des Ereignisses und die an der Zuwiderhandlung beteiligten Personen an). Ich füge diesem Schreiben alle Dokumente/Fotos/Beweise bei, die für den weiteren Verlauf des Falles nützlich sein könnten (bitte fügen Sie Kopien und keine Originale bei).

    Mehrere Personen waren Zeugen der oben genannten Straftat. Es handelt sich um Frau/Herr (Vor- und Nachname).

    Bitte nehmen Sie, sehr geehrte Frau, sehr geehrter Herr Staatsanwalt, den Ausdruck meiner besten Gefühle an.

    Unterschrift des Polizeibeamten]],
    ["unknown"] = "Unbekannt",
    ["delete"] = "Löschen",
    ["at"] = "Die",
    ["accusedName"] = "Angeklagter Name",
    ["save"] = "Speichern",
    ["prosecutor"] = "Staatsanwaltschaft",
    ["accused"] = "Anerkannt",
    ["date"] = "Datum",
    ["see"] = "Schauen",
    ["username2"] = "Name der Person",
    ["allComplaints"] = "Alle Beschwerden",
    ["moveX"] = "Verschiebung der X-Achse",
    ["moveY"] = "Verschiebung der Y-Achse",
    ["moveZ"] = "Verschiebung der Z-Achse",
    ["rotateX"] = "Drehung der X-Achse",
    ["rotateY"] = "Drehung der Y-Achse",
    ["rotateZ"] = "Drehung der Z-Achse",
    ["rotateYY"] = "Drehung der Y-Achse",
    ["width"] = "Breite",
    ["height"] = "Höhe",
    ["configureLicenseplate"] = "Wählen Sie das Fahrzeug \n um das Nummernschild zu konfigurieren",
    ["placeLicenseplate"] = "Bringen Sie das (1) Nummernschild \n Ihrem Fahrzeug an einem geeigneten Platz \n.",
    ["placeLicenseplate2"] = "Bringen Sie das (2) Nummernschild \n Ihrem Fahrzeug an einem geeigneten Platz \n.",
    ["undefined"] = "Sie haben nicht den richtigen Job, um auf den Computer zuzugreifen",
    ["youWon"] = "Du hast gewonnen",
    ["youAddPenality"] = "Sie haben eine Strafe hinzugefügt",
    ["cameraCenter"] = "Kamera-Zentrum",
    ["cameraSecurityOfCity"] = "Sicherheitskamera der Stadt",
    ["switchCamera"] = "Drücken Sie USE um die Kamera zu wechseln",
    ["cantDelete"] = "Sie können das nicht löschen",
    ["cantDoThat"] = "Das kannst du nicht tun",
    ["noSignal"] = "KEIN SIGNAL",
    ["connectionProblem"] = "Problem mit der Verbindung",
    ["computerMustBeHacked"] = "Der Computer muss gehackt werden, um eine Anwendung zu öffnen",
    ["cantAffordFine"] = "Sie haben nicht genug Geld, um die Strafe zu bezahlen",
    ["payFine"] = "Bezahlen Sie die Geldstrafe",
    ["confirm"] = "BESTÄTIGEN",
    ["category"] = "KATEGORIE",
    ["fineBook"] = "Schönes Buch",
    ["noPayFine"] = "Hat die Geldstrafe nicht bezahlt",
    ["personAlreadyHaveFine"] = "Diese Person hat bereits eine Geldstrafe",
    ["vehicleHaveFine"] = "Dieses Fahrzeug hat bereits eine Geldstrafe",
    ["vehicleCantReceiveFine"] = "Dieses Fahrzeug kann keine Geldstrafe haben",
    ["noGoodJob"] = "Sie haben nicht den richtigen Job, um eine Geldstrafe zu zahlen",
    ["userCantReceiveFine"] = "Sie können diesem Spieler keine Geldstrafe auferlegen",
    ["vehicleCantHaveFine"] = "Bei diesem Fahrzeug können keine Bußgelder erhoben werden.",
    ["richSanctions"] = "Sie können weitere Strafen verhängen",
    ["mustSelectPenality"] = "Sie müssen eine Strafe wählen",
    ["cantAddFineToHimVehicle"] = "Sie können Ihr Fahrzeug nicht mit einem Bußgeld belegen",
    ["noGoodJobToArrestuser"] = "Sie haben nicht den richtigen Job, um diese Person zu verhaften",
    ["cantArrestPlayer"] = "Sie können diese Person nicht verhaften",
    ["needHoldPlayerToArrest"] = "Du musst einen Spieler ins Gefängnis bringen",
    ["justPaid"] = "Du hast gerade bezahlt",
    ["cantAfford"] = "Sie haben nicht genug Geld für so etwas",
    ["arrestMenu"] = "Menü Verhaftung",
    ["name"] = "Name",
    ["price"] = "Preis",
    ["reason"] = "Motiv",
    ["pay"] = "Bezahlen",
    ["arrestedPlayersList"] = "Liste der Verhafteten",
    ["noArrestedPlayer"] = "Es wurde kein Spieler verhaftet",
    ["noJailPositions"] = "Es gibt keine Gefängnis position, kontaktiere einen Admin",
    ["weaponsList"] = "Liste der Waffen",
    ["confiscate"] = "KONFISZIEREN",
    ["youSurrender"] = "Du gibst Auf",
    ["youArrest"] = "Sie sind verhaftet",
    ["years"] = "Jahre",
    ["tooMuchEntities"] = "Sie haben zu viele Entities",
    ["spawnPropText"] = "Drücken Sie [USE], um ein Prop zu erzeugen.",
    ["youUnarrestBy"] = "Sie wurden freigelassen von",
    ["youArrestBy"] = "Sie wurden verhaftet von",
    ["youHaveArrest"] = "Sie haben verhaftet",
    ["policeCartrunk"] = "Polizei Kofferraum",
    ["cantDeleteSelfSanctions"] = "Du kannst deine Strafe nicht löschen",
    ["cantEditSelfSanctions"] = "Sie können Ihre Strafe nicht bearbeiten",
    ["seconds"] = "Sekunden",
    ["cameraName"] = "Name der Kamera",
    ["cameraConfiguration"] = "Kamera-Konfiguration",
    ["press"] = "Druk op"
}
]=])
A("addons/gms_police/lua/","realistic_police/languages/sh_language_en.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

Realistic_Police = Realistic_Police or {}
Realistic_Police.Language = Realistic_Police.Language or {}

Realistic_Police.Language["en"] = {
    ["criminalRecord"] = "Criminal Record",
    ["recordOf"] = "Locker of",
    ["username"] = "Name of the Person",
    ["addUpperCase"] = "ADD",
    ["infractionReason"] = "Reason for the offence",
    ["create"] = "Create",
    ["cancel"] = "Cancel",
    ["licenseplate"] = "License Plate",
    ["search"] = "Search",
    ["noVehiclesFound"] = "No vehicles found",
    ["reportText"] = [[Madam, Mr. Prosecutor,

    I, the undersigned (name and surname), born on date of birth in place of birth and practicing the profession of (profession), inform you that I am filing a complaint against (name and surname / name of the company / name of the organization / or X if unknown), residing at (name the address of the person or company concerned) for (qualification of the offence).

    On (date of the event), I was indeed the victim of the following facts: (indicate as precisely as possible the details of the facts as well as the place where they occurred, the time of the event and the persons involved in the infraction). I enclose with this letter any documents / photos / evidence that may be useful in the future of this case (please attach copies and not originals).

    Several people witnessed the above-mentioned offence. They are Mrs/Mr (first and last names).

    Please accept, Madam, Mr. Prosecutor, the expression of my best feelings.

    Signature of the Police Officer]],
    ["unknown"] = "Unknown",
    ["delete"] = "Delete",
    ["at"] = "The",
    ["accusedName"] = "Accused Name",
    ["save"] = "Save",
    ["prosecutor"] = "Prosecutor",
    ["accused"] = "Acknowledged",
    ["date"] = "Date",
    ["see"] = "See",
    ["username2"] = "Name of the Person",
    ["allComplaints"] = "All complaints",
    ["moveX"] = "Displacement X-axis",
    ["moveY"] = "Displacement Y-axis",
    ["moveZ"] = "Displacement Z-axis",
    ["rotateX"] = "Rotation X-axis",
    ["rotateY"] = "Rotation Y-axis",
    ["rotateZ"] = "Rotation Z-axis",
    ["rotateYY"] = "Rotation Y-axis",
    ["width"] = "Width",
    ["height"] = "Height",
    ["configureLicenseplate"] = "Select the vehicle \n for configure the \n license plate",
    ["placeLicenseplate"] = "Place the (1) License \n Plate in the good place \n of your vehicle",
    ["placeLicenseplate2"] = "Place the (2) License \n Plate in the good place \n of your vehicle",
    ["undefined"] = "You don't have the right job to access on the computer",
    ["youWon"] = "You just won",
    ["youAddPenality"] = "You have added a penalty",
    ["cameraCenter"] = "Camera Center",
    ["cameraSecurityOfCity"] = "Security Camera of the City",
    ["switchCamera"] = "Press Use for Change Camera",
    ["cantDelete"] = "You can't delete this",
    ["cantDoThat"] = "You can't do this",
    ["noSignal"] = "NO SIGNAL",
    ["connectionProblem"] = "Problem with the Connexion",
    ["computerMustBeHacked"] = "The computer have to be hacked for open an application",
    ["cantAffordFine"] = "You don't have enough money for pay the fine",
    ["payFine"] = "Pay the Fine",
    ["confirm"] = "CONFIRM",
    ["category"] = "CATEGORY",
    ["fineBook"] = "Fine Book",
    ["noPayFine"] = "Did not pay the fine",
    ["personAlreadyHaveFine"] = "This person have already a fine",
    ["vehicleHaveFine"] = "This vehicle have already a fine",
    ["vehicleCantReceiveFine"] = "This vehicle can't have a fine",
    ["noGoodJob"] = "You don't have the right job for add a fine",
    ["userCantReceiveFine"] = "You can't add a fine to this player",
    ["vehicleCantHaveFine"] = "You can't add fine on this vehicle",
    ["richSanctions"] = "You can add more penalty",
    ["mustSelectPenality"] = "You have to select a penalty",
    ["cantAddFineToHimVehicle"] = "You can't add a fine to your vehicle",
    ["noGoodJobToArrestuser"] = "You don't have the right job to arrest this person",
    ["cantArrestPlayer"] = "You can't arrest this person",
    ["needHoldPlayerToArrest"] = "You must drag a player for jail someone",
    ["justPaid"] = "You just paid",
    ["cantAfford"] = "You don't have enought money for do this",
    ["arrestMenu"] = "Arrest Menu",
    ["name"] = "Name",
    ["price"] = "Price",
    ["reason"] = "Motif",
    ["pay"] = "Pay",
    ["arrestedPlayersList"] = "List of Arrested",
    ["noArrestedPlayer"] = "There is no player arrested",
    ["noJailPositions"] = "There is no jail position contact an administrator",
    ["weaponsList"] = "List of Weapons",
    ["confiscate"] = "CONFISCATE",
    ["youSurrender"] = "You are Surrender",
    ["youArrest"] = "You are Arrested",
    ["years"] = "Years",
    ["tooMuchEntities"] = "You have too many entities",
    ["spawnPropText"] = "Press [USE] to spawn the prop",
    ["youUnarrestBy"] = "You were released by",
    ["youArrestBy"] = "You were arrested by",
    ["youHaveArrest"] = "You arrested",
    ["policeCartrunk"] = "Police Trunk",
    ["cantDeleteSelfSanctions"] = "You can't delete your penalty",
    ["cantEditSelfSanctions"] = "You can't edit your penalty",
    ["seconds"] = "Seconds",
    ["cameraName"] = "Name of the Camera",
    ["cameraConfiguration"] = "Camera Configuration"
}
]=])
A("addons/gms_police/lua/","realistic_police/languages/sh_language_es.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

Realistic_Police = Realistic_Police or {}
Realistic_Police.Language = Realistic_Police.Language or {}

Realistic_Police.Language["es"] = {
    ["criminalRecord"] = "Antecedentes penales",
    ["recordOf"] = "Taquilla de",
    ["username"] = "Nombre de la persona",
    ["addUpperCase"] = "AÑADIR",
    ["infractionReason"] = "Motivo de la infracción",
    ["create"] = "Crear",
    ["cancel"] = "Cancel",
    ["licenseplate"] = "Placa de matrícula",
    ["search"] = "Buscar",
    ["noVehiclesFound"] = "No se han encontrado vehículos",
    ["reportText"] = [[Señora, Señor Fiscal,
    El abajo firmante (nombre y apellidos), nacido en fecha en lugar de nacimiento y ejerciendo la profesión de (profesión), le comunico que interpongo denuncia contra (nombre y apellidos / nombre de la empresa / nombre de la organización / o X si se desconoce), con domicilio en (indicar la dirección de la persona o empresa afectada) por (calificación del delito).
    El (fecha del suceso), fui efectivamente víctima de los siguientes hechos: (indicar con la mayor precisión posible los detalles de los hechos, así como el lugar donde ocurrieron, la hora del suceso y las personas implicadas en la infracción). Adjunto a esta carta cualquier documento / foto / prueba que pueda ser útil en el futuro de este caso (por favor, adjunte copias y no originales).
    Varias personas fueron testigos de la infracción mencionada. Se trata de la Sra./el Sr. (nombre y apellidos).
    Le ruego que acepte, Señora, Señor Fiscal, la expresión de mis mejores sentimientos.
    Firma del funcionario de policía]],
    ["unknown"] = "Desconocido",
    ["delete"] = "Eliminar",
    ["at"] = "En",
    ["accusedName"] = "Nombre del acusado",
    ["save"] = "Guardar",
    ["prosecutor"] = "Fiscal",
    ["accused"] = "Reconocido",
    ["date"] = "Fecha",
    ["see"] = "Ver",
    ["username2"] = "Nombre de la persona",
    ["allComplaints"] = "Todas las denuncias",
    ["moveX"] = "Desplazamiento Eje X",
    ["moveY"] = "Desplazamiento Eje Y",
    ["moveZ"] = "Desplazamiento Eje Z",
    ["rotateX"] = "Rotación eje X",
    ["rotateY"] = "Rotación eje Y",
    ["rotateZ"] = "Rotación eje Z",
    ["rotateYY"] = "Rotación eje Y",
    ["width"] = "Anchura",
    ["height"] = "Altura",
    ["configureLicenseplate"] = "Seleccione el vehículo \n para configurar la \n matrícula",
    ["placeLicenseplate"] = "Coloque la (1) placa \n de matrícula en el lugar adecuado \n de su vehículo.",
    ["placeLicenseplate2"] = "Coloque la (2) placa \n de matrícula en el lugar adecuado \n de su vehículo.",
    ["undefined"] = "No tienes el trabajo adecuado para acceder en el ordenador",
    ["youWon"] = "Has ganado",
    ["youAddPenality"] = "Ha añadido una sanción",
    ["cameraCenter"] = "Centro de cámaras",
    ["cameraSecurityOfCity"] = "Cámara de seguridad de la ciudad",
    ["switchCamera"] = "Pulse Usar para cambiar de cámara",
    ["cantDelete"] = "No puedes eliminar esto",
    ["cantDoThat"] = "No puedes hacer esto",
    ["noSignal"] = "SIN SEÑAL",
    ["connectionProblem"] = "Problema con la conexión",
    ["computerMustBeHacked"] = "Hay que piratear el ordenador para abrir una aplicación",
    ["cantAffordFine"] = "No tienes suficiente dinero para pagar la multa",
    ["payFine"] = "Pagar la multa",
    ["confirm"] = "CONFIRMAR",
    ["category"] = "CATEGORÍA",
    ["fineBook"] = "Libro de multas",
    ["noPayFine"] = "No pagó la multa",
    ["personAlreadyHaveFine"] = "Esta persona ya tiene una multa",
    ["vehicleHaveFine"] = "Este vehículo ya tiene una multa",
    ["vehicleCantReceiveFine"] = "Este vehículo no puede tener una multa",
    ["noGoodJob"] = "No tienes el trabajo adecuado para añadir una multa",
    ["userCantReceiveFine"] = "No se puede añadir una multa a este jugador",
    ["vehicleCantHaveFine"] = "No se puede añadir multa en este vehículo",
    ["richSanctions"] = "Puede añadir más sanciones",
    ["mustSelectPenality"] = "Tienes que seleccionar una sanción",
    ["cantAddFineToHimVehicle"] = "No puedes añadir una multa a tu vehículo",
    ["noGoodJobToArrestuser"] = "No tienes el trabajo adecuado para detener a esta persona",
    ["cantArrestPlayer"] = "No puedes arrestar a esta persona",
    ["needHoldPlayerToArrest"] = "Debes arrastrar al jugador para encarcelarlo",
    ["justPaid"] = "Acabas de pagar",
    ["cantAfford"] = "No tienes suficiente dinero para hacer esto",
    ["arrestMenu"] = "Menú de arrestos",
    ["name"] = "Nombre",
    ["price"] = "Precio",
    ["reason"] = "Motivo",
    ["pay"] = "Pagar",
    ["arrestedPlayersList"] = "Lista de arrestados",
    ["noArrestedPlayer"] = "No hay ningún jugador detenido",
    ["noJailPositions"] = "No hay ninguna celda colocada, contacta con un administrador",
    ["weaponsList"] = "Lista de armas",
    ["confiscate"] = "CONFISCAR",
    ["youSurrender"] = "Te has rendido",
    ["youArrest"] = "Te han arrestado",
    ["years"] = "Años",
    ["tooMuchEntities"] = "Tienes demasiadas entidades",
    ["spawnPropText"] = "Pulsa [USAR] para generar un prop",
    ["youUnarrestBy"] = "Has sido liberado por",
    ["youArrestBy"] = "Has sido arrestado por",
    ["youHaveArrest"] = "Estas arrestado",
    ["policeCartrunk"] = "Maletero policial",
    ["cantDeleteSelfSanctions"] = "No puedes eliminar tu sanción",
    ["cantEditSelfSanctions"] = "No puedes editar tu sanción",
    ["seconds"] = "Segundos",
    ["cameraName"] = "Nombre de la cámara",
    ["cameraConfiguration"] = "Configuración de la cámara"
}
]=])
A("addons/gms_police/lua/","realistic_police/languages/sh_language_fr.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

Realistic_Police = Realistic_Police or {}
Realistic_Police.Language = Realistic_Police.Language or {}

Realistic_Police.Language["fr"] = {
    ["criminalRecord"] = "Casier Judiciaire",
    ["recordOf"] = "Casier de",
    ["username"] = "Nom de la Personne",
    ["addUpperCase"] = "AJOUTER",
    ["infractionReason"] = "Motif de l'infraction",
    ["create"] = "Créer",
    ["cancel"] = "Annuler",
    ["licenseplate"] = "Plaque D'immatriculation",
    ["search"] = "Rechercher",
    ["noVehiclesFound"] = "Aucun Véhicule Trouvé",
    ["reportText"] = [[Madame, Monsieur le Procureur,

    Je soussigné(e) (nom et prénom), né(e) le date de naissance à lieu de naissance et exerçant la profession de (profession), vous informe porter plainte contre (nom et prénom / nom de l'entreprise / nom de l'organisation / ou X si personne non connue), résidant à (nommer l'adresse de la personne ou de l'entreprise concernée) pour (qualification de l'infraction).

    En date du (date de l'événement), j'ai en effet été victime des faits suivants : (indiquer le plus précisément possible le détail des faits ainsi que le lieu où ils se sont produits, l'heure de l'événement et les personnes impliquées dans l'infraction). Je joins à cette lettre les documents / photos / preuves qui pourraient se révéler utiles dans la suite de cette affaire (attention à joindre des copies et non des originaux).

    Plusieurs personnes ont été témoins de l'infraction mentionnée ci-dessus. Il s'agit de Madame / Monsieur (noms et prénoms).

    Je vous prie d'agréer, Madame, Monsieur le Procureur, l'expression de mes sentiments distingués.

    Signature du Policier]],
    ["unknown"] = "Inconnu",
    ["delete"] = "Supprimer",
    ["at"] = "Le",
    ["accusedName"] = "Nom de L'Accusé",
    ["save"] = "Sauvegarder",
    ["prosecutor"] = "Procureur",
    ["accused"] = "Accusé",
    ["date"] = "Date",
    ["see"] = "Voir",
    ["username2"] = "Nom de la Personne",
    ["allComplaints"] = "Toutes les Plaintes",
    ["moveX"] = "Déplacement Axe-X",
    ["moveY"] = "Déplacement Axe-Y",
    ["moveZ"] = "Déplacement Axe-Z",
    ["rotateX"] = "Rotation Axe-X",
    ["rotateY"] = "Rotation Axe-Y",
    ["rotateZ"] = "Rotation Axe-Z",
    ["rotateYY"] = "Rotation Axe-Y",
    ["width"] = "Largeur",
    ["height"] = "Hauteur",
    ["configureLicenseplate"] = "Sélectioner le véhicule \n pour configurer la \n plaque d'imatriculation",
    ["placeLicenseplate"] = "Placer la (1) Plaque \n D'imatriculation au bon endroit \n sur votre  vehicule",
    ["placeLicenseplate2"] = "Placer la (2) Plaque \n D'imatriculation au bon endroit \n sur votre  vehicule",
    ["undefined"] = "Vous n'avez pas le bon métier pour ouvrir l'ordinateur",
    ["youWon"] = "Vous avez gagné",
    ["youAddPenality"] = "Vous avez ajouté une pénalité",
    ["cameraCenter"] = "Centrale des caméras",
    ["cameraSecurityOfCity"] = "Caméras de Sécurité de la ville",
    ["switchCamera"] = "Appuyer sur [UTILISER] pour changer de caméra",
    ["cantDelete"] = "Vous ne pouvez pas supprimer ceci",
    ["cantDoThat"] = "Vous ne pouvez pas faire cela",
    ["noSignal"] = "AUCUN SIGNAL",
    ["connectionProblem"] = "Problème de Connexion",
    ["computerMustBeHacked"] = "L'ordinateur doit être hacké pour ouvrir une application",
    ["cantAffordFine"] = "Vous n'avez pas assez d'argent pour payer l'amende",
    ["payFine"] = "Payer l'Amende",
    ["confirm"] = "CONFIRMER",
    ["category"] = "CATEGORIE",
    ["fineBook"] = "Carnet D'Amendes",
    ["noPayFine"] = "N'a pas payé l'amende",
    ["personAlreadyHaveFine"] = "Cette personne a déjà une amende",
    ["vehicleHaveFine"] = "Ce vehicule a déjà une amende",
    ["vehicleCantReceiveFine"] = "Ce vehicule ne peut pas recevoir d'amende",
    ["noGoodJob"] = "Vous n'avez pas le bon métier pour ajouter une amende",
    ["userCantReceiveFine"] = "Cette personne ne peut pas recevoir d'amende",
    ["vehicleCantHaveFine"] = "Ce vehicule ne peut pas recevoir d'amende",
    ["richSanctions"] = "Vous avez atteint la limite de sanction",
    ["mustSelectPenality"] = "Vous devez sélectionner une pénalité",
    ["cantAddFineToHimVehicle"] = "Vous ne pouvez pas ajouter une amende à votre vehicule",
    ["noGoodJobToArrestuser"] = "Vous n'avez pas le bon métier pour arrêter cette personne",
    ["cantArrestPlayer"] = "Vous ne pouvez pas arrêter cette personne",
    ["needHoldPlayerToArrest"] = "Vous devez tenir une personne menottée pour la mettre en prison",
    ["justPaid"] = "Vous venez de payer",
    ["cantAfford"] = "Vous n'avez pas assez d'argent pour faire ceci",
    ["arrestMenu"] = "Menu d'Arrestation",
    ["name"] = "Nom",
    ["price"] = "Prix",
    ["reason"] = "Motif",
    ["pay"] = "Payer",
    ["arrestedPlayersList"] = "Liste des Prisonniers",
    ["noArrestedPlayer"] = "Aucune personne n'est arrêtée",
    ["noJailPositions"] = "Il n'y a aucune position de prison. Veuillez contacter un administrateur",
    ["weaponsList"] = "Liste des Armes",
    ["confiscate"] = "CONFISQUER",
    ["youSurrender"] = "Vous vous rendez",
    ["youArrest"] = "Vous êtes arrêté",
    ["years"] = "Années",
    ["tooMuchEntities"] = "Vous avez trop d'entités",
    ["spawnPropText"] = "Appuyez sur [UTILISER] pour faire apparaître le prop",
    ["youUnarrestBy"] = "Vous avez été libéré par",
    ["youArrestBy"] = "Vous avez été arrêté par",
    ["youHaveArrest"] = "Vous avez arrêté",
    ["policeCartrunk"] = "Coffre de Police",
    ["cantDeleteSelfSanctions"] = "Vous ne pouvez pas supprimer une de vos sanctions",
    ["cantEditSelfSanctions"] = "Vous ne pouvez pas éditer une de vos sanctions",
    ["seconds"] = "Secondes",
    ["cameraName"] = "Nom de la Caméra",
    ["cameraConfiguration"] = "Configuration des Caméras",
}
]=])
A("addons/gms_police/lua/","realistic_police/languages/sh_language_ptbr.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

Realistic_Police = Realistic_Police or {}
Realistic_Police.Language = Realistic_Police.Language or {}

Realistic_Police.Language["ptbr"] = {
    ["criminalRecord"] = "Registro criminal",
    ["recordOf"] = "Armário de",
    ["username"] = "Nome da Pessoa",
    ["addUpperCase"] = "ADICIONAR",
    ["infractionReason"] = "Motivo da ofensa",
    ["create"] = "Criar",
    ["cancel"] = "Cancelar",
    ["licenseplate"] = "Placa de carro",
    ["search"] = "Procurar",
    ["noVehiclesFound"] = "Nenhum veículo encontrado",
    ["reportText"] = [[Senhora, senhor promotor,

    Eu, abaixo assinado (nome e sobrenome), nascido na data de nascimento no local de nascimento e exercendo a profissão de (profissão), informo que estou apresentando reclamação contra (nome e sobrenome/nome da empresa/nome do organização / ou X se desconhecido), residente em (indicar o endereço da pessoa ou empresa em causa) para (qualificação da infracção).

    Em (data do facto), fui efectivamente vítima dos seguintes factos: (indicar com a maior precisão possível os detalhes dos factos, bem como o local onde ocorreram, a hora do facto e as pessoas envolvidas na infracção ). Anexo a esta carta quaisquer documentos/fotos/evidências que possam ser úteis no futuro deste caso (anexe cópias e não originais).

    Várias pessoas testemunharam o crime acima mencionado. Eles são Sra/Sr (nome e sobrenome).

    Por favor, aceite, Senhora, Senhor Promotor, a expressão dos meus melhores sentimentos.

    Assinatura do Policial]],
    ["unknown"] = "Desconhecido",
    ["delete"] = "Excluir",
    ["at"] = "O",
    ["accusedName"] = "Nome do Acusado",
    ["save"] = "Salvar",
    ["prosecutor"] = "Promotor",
    ["accused"] = "Reconhecido",
    ["date"] = "Data",
    ["see"] = "Ver",
    ["username2"] = "Nome da Pessoa",
    ["allComplaints"] = "Todas as reclamações",
    ["moveX"] = "Deslocamento Eixo X",
    ["moveY"] = "Deslocamento Eixo Y",
    ["moveZ"] = "Deslocamento Eixo Z",
    ["rotateX"] = "Rotação Eixo X",
    ["rotateY"] = "Rotação Eixo Y",
    ["rotateZ"] = "Rotação Eixo Z",
    ["rotateYY"] = "Rotação Eixo Y",
    ["width"] = "Largura",
    ["height"] = "Altura",
    ["configureLicenseplate"] = "Selecione o veículo \n para configurar a \n licença da placa",
    ["placeLicenseplate"] = "Coloque a (1) Licença \n Placa no lugar certo \n do seu veículo",
    ["placeLicenseplate2"] = "Coloque a (2) Licença \n Placa no lugar certo \n do seu veículo",
    ["undefined"] = "Você não tem o emprego certo para acessar o computador",
    ["youWon"] = "Você acabou de ganhar",
    ["youAddPenality"] = "Você adicionou uma penalidade",
    ["cameraCenter"] = "Centro de Câmeras",
    ["cameraSecurityOfCity"] = "Câmera de Segurança da Cidade",
    ["switchCamera"] = "Pressione Usar para alterar a câmera",
    ["cantDelete"] = "Você não pode excluir isso",
    ["cantDoThat"] = "Você não pode fazer isso",
    ["noSignal"] = "SEM SINAL",
    ["connectionProblem"] = "Problema com na conexão",
    ["computerMustBeHacked"] = "O computador precisa ser hackeado para abrir um aplicativo",
    ["cantAffordFine"] = "Você não tem dinheiro suficiente para pagar a multa",
    ["payFine"] = "Pague a multa",
    ["confirm"] = "CONFIRMAR",
    ["category"] = "CATEGORIA",
    ["fineBook"] = "Livro fino",
    ["noPayFine"] = "Não pagou a multa",
    ["personAlreadyHaveFine"] = "Essa pessoa já possui uma multa",
    ["vehicleHaveFine"] = "Este veículo já esta multado",
    ["vehicleCantReceiveFine"] = "Este veículo não pode ter multa",
    ["noGoodJob"] = "Você não tem o emprego certo para adicionar uma multa",
    ["userCantReceiveFine"] = "Você não pode adicionar uma multa a este jogador",
    ["vehicleCantHaveFine"] = "Você não pode adicionar uma multa neste veículo",
    ["richSanctions"] = "Você pode adicionar mais penalidade",
    ["mustSelectPenality"] = "Você tem que selecionar uma penalidade",
    ["cantAddFineToHimVehicle"] = "Você não pode adicionar uma multa ao seu veículo",
    ["noGoodJobToArrestuser"] = "Você não tem o emprego certo para prender essa pessoa",
    ["cantArrestPlayer"] = "Você não pode prender essa pessoa",
    ["needHoldPlayerToArrest"] = "Você deve segurar um jogador para poder prender alguém",
    ["justPaid"] = "Você acabou de pagar",
    ["cantAfford"] = "Você não tem dinheiro suficiente para fazer isso",
    ["arrestMenu"] = "Menu de Prisão",
    ["name"] = "Nome",
    ["price"] = "Preço",
    ["reason"] = "Motivo",
    ["pay"] = "Pagar",
    ["arrestedPlayersList"] = "Lista de presos",
    ["noArrestedPlayer"] = "Não há nenhum jogador preso",
    ["noJailPositions"] = "Não há uma posição na prisão, entre em contato com um administrador",
    ["weaponsList"] = "Lista de Armas",
    ["confiscate"] = "CONFISCAR",
    ["youSurrender"] = "Você está se rendendo",
    ["youArrest"] = "Você está preso",
    ["years"] = "Anos",
    ["tooMuchEntities"] = "Você tem muitas entidades",
    ["spawnPropText"] = "Pressione [USE] para gerar o prop",
    ["youUnarrestBy"] = "Você foi liberado por",
    ["youArrestBy"] = "Você foi preso por",
    ["youHaveArrest"] = "Você foi Preso",
    ["policeCartrunk"] = "Porta-malas da Polícia",
    ["cantDeleteSelfSanctions"] = "Você não pode excluir sua penalidade",
    ["cantEditSelfSanctions"] = "Você não pode editar sua penalidade",
    ["seconds"] = "Segundos",
    ["cameraName"] = "Nome da câmera",
    ["cameraConfiguration"] = "Configuração da câmera"
}
// PT-BR by: pop pic (https://www.gmodstore.com/users/poppic)
]=])
A("addons/gms_police/lua/","realistic_police/languages/sh_language_ru.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

Realistic_Police = Realistic_Police or {}
Realistic_Police.Language = Realistic_Police.Language or {}

Realistic_Police.Language["ru"] = {
    ["criminalRecord"] = "Уголовное прошлое",
    ["recordOf"] = "Шкафчик",
    ["username"] = "Имя человека",
    ["addUpperCase"] = "ДОБАВИТЬ",
    ["infractionReason"] = "Причина преступления",
    ["create"] = "Создать",
    ["cancel"] = "Отменить",
    ["licenseplate"] = "Номерной знак",
    ["search"] = "Поиск",
    ["noVehiclesFound"] = "Не найдено",
    ["reportText"] = [[Мадам, господин прокурор,

    Я, нижеподписавшийся (фамилия и имя), родившийся (дата рождения по месту рождения) и осуществляющий профессию (профессия), настоящим сообщаю вам подать жалобу на (фамилию и имя / название компании / название организации / или X, если неизвестно), проживающий (имя адрес соответствующего лица или компании) для (квалификации преступления).

    По состоянию на (дату события) я действительно стал жертвой следующих фактов: (укажите как можно точнее детали фактов, а также место, где они произошли, время события и лиц, причастных к преступлению). Прилагаю к настоящему письму любые документы / фотографии / доказательства, которые могут быть полезны в дальнейшем ходе этого дела (пожалуйста, приложите копии, а не оригиналы).

    Несколько человек стали свидетелями вышеупомянутого преступления. Они являются г-жой/г-ном (полные имена), проживающими по адресу (адрес свидетелей), и с ними можно связаться по следующему номеру (номер телефона свидетелей).

    Несколько человек стали свидетелями вышеупомянутого преступления. Это миссис / мистер (фамилии и имена).

    Подпись сотрудника полиции]],
    ["unknown"] = "Неизвестный",
    ["delete"] = "Удалить",
    ["at"] = "",
    ["accusedName"] = "Имя обвиняемого",
    ["save"] = "Сохр.",
    ["prosecutor"] = "Прокурор",
    ["accused"] = "Признанный",
    ["date"] = "Дата",
    ["see"] = "Посм.",
    ["username2"] = "Имя человека",
    ["allComplaints"] = "Все жалобы",
    ["moveX"] = "Смещение по гориз.",
    ["moveY"] = "Смещение по вертик.",
    ["moveZ"] = "Смещение по диагон.",
    ["rotateX"] = "Вращение по гориз.",
    ["rotateY"] = "Вращение по вертик.",
    ["rotateZ"] = "Вращение по диагон.",
    ["rotateYY"] = "Вращение по вертик.",
    ["width"] = "Ширина",
    ["height"] = "Высота",
    ["configureLicenseplate"] = "Выберите транспорт \n для настройки \n номерного знака",
    ["placeLicenseplate"] = "Поместите (1) номерной \n знак в хорошее место \n вашего транспорта",
    ["placeLicenseplate2"] = "Поместите (2) номерной \n знак в хорошее место \n вашего транспорта",
    ["undefined"] = "У вас нет нужной работы для доступа к компьютеру",
    ["youWon"] = "Вы получили",
    ["youAddPenality"] = "Вы добавили наказание",
    ["cameraCenter"] = "Камерный центр",
    ["cameraSecurityOfCity"] = "Камера безопасности города",
    ["switchCamera"] = "Нажмите [ИСПОЛЬЗОВАТЬ] для смены камеры",
    ["cantDelete"] = "Вы не можете удалить это",
    ["cantDoThat"] = "Вы не можете сделать это",
    ["noSignal"] = "НЕТ СИГНАЛА",
    ["connectionProblem"] = "Проблема с подключением",
    ["computerMustBeHacked"] = "Компьютер должен быть взломан, чтобы открыть приложение",
    ["cantAffordFine"] = "У вас недостаточно денег, чтобы оплатить штраф",
    ["payFine"] = "Оплатить штраф",
    ["confirm"] = "ПОДТВЕРДИТЬ",
    ["category"] = "КАТЕГОРИЯ",
    ["fineBook"] = "Книга штрафов",
    ["noPayFine"] = "Не оплатил штраф",
    ["personAlreadyHaveFine"] = "Этого человека уже оштрафовали",
    ["vehicleHaveFine"] = "Этот транспорт уже оштрафовали",
    ["vehicleCantReceiveFine"] = "Этот транспорт не может быть оштрафован",
    ["noGoodJob"] = "У вас нет подходящей работы для добавления штрафа",
    ["userCantReceiveFine"] = "Вы не можете оштрафовать этого игрока",
    ["vehicleCantHaveFine"] = "Вы не можете добавить штраф к этому транспорту",
    ["richSanctions"] = "Вы можете добавить ещё одно наказание",
    ["mustSelectPenality"] = "Вы должны выбрать наказание",
    ["cantAddFineToHimVehicle"] = "Вы не можете добавить штраф к вашему транспорту",
    ["noGoodJobToArrestuser"] = "У вас нет подходящей работы для ареста этого человека",
    ["cantArrestPlayer"] = "Вы не можете арестовать этого человека",
    ["needHoldPlayerToArrest"] = "Вы должны вести человека, чтобы посадить его в тюрьму",
    ["justPaid"] = "Вы заплатили",
    ["cantAfford"] = "У вас недостаточно денег для этого",
    ["arrestMenu"] = "Меню ареста",
    ["name"] = "Имя",
    ["price"] = "Цена",
    ["reason"] = "Причина",
    ["pay"] = "Оплатить",
    ["arrestedPlayersList"] = "Список арестованных",
    ["noArrestedPlayer"] = "Нет ни одного арестованного игрока",
    ["noJailPositions"] = "Нет позиции тюрьмы, обратитесь к администратору",
    ["weaponsList"] = "Список оружия",
    ["confiscate"] = "КОНФИСКОВАТЬ",
    ["youSurrender"] = "Вы сдаётесь",
    ["youArrest"] = "Вы арестованы",
    ["years"] = "Лет",
    ["tooMuchEntities"] = "У вас слишком много энтити",
    ["spawnPropText"] = "Нажмите [ИСПОЛЬЗОВАТЬ], чтобы создать табличку",
    ["youUnarrestBy"] = "Вас освободил",
    ["youArrestBy"] = "Вас арестовал",
    ["youHaveArrest"] = "Вы арестованы",
    ["policeCartrunk"] = "Полицейский багажник",
    ["cantDeleteSelfSanctions"] = "Вы не можете удалить своё наказание",
    ["cantEditSelfSanctions"] = "Вы не можете изменить своё наказание",
    ["seconds"] = "сек.",
    ["cameraName"] = "Имя камеры",
    ["cameraConfiguration"] = "Настройка камеры",
    ["press"] = "нажмите"
}
]=])
A("addons/gms_police/lua/","realistic_police/languages/sh_language_tr.lua",[=[
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.8.6 (stable)
*/

Realistic_Police = Realistic_Police or {}
Realistic_Police.Language = Realistic_Police.Language or {}

Realistic_Police.Language["tr"] = {
    ["criminalRecord"] = "Sabika Kaydi",
    ["recordOf"] = "Dolap sahibi",
    ["username"] = "Kisinin Ismi",
    ["addUpperCase"] = "EKLE",
    ["infractionReason"] = "Sucun nedeni",
    ["create"] = "Olustur",
    ["cancel"] = "Iptal Et",
    ["licenseplate"] = "Plaka",
    ["search"] = "Ara",
    ["noVehiclesFound"] = "Hicbir arac bulunamadi",
    ["reportText"] = [[Bayan, Bay. Savci,

    Ben asagida imzasi bulunan (Isim ve soy isim), (Dogum yeri ve dogum gunu) dogan ve meslegi (mesleginiz) olan bir sikayetciyim. Bu vesile ile (Isim ve Soyisim / sirket ismi / organizasyon ismi / veya bilinmiyorsa X), (sirketin veya sahisin adresi)'nde ikamet eden ve (sucun niteligi).

    (olayin tarihi) tarihinde gerceklesen bu olaydan sikayetciyim, Bu olayin kurbani oldugumu su sebeplerle gostereyim: (yasanan olayi tum detaylarla, mekan isimleri,saatiyle beraber her detayına kadar yazin). Bu davanin kisa surmesinde yardimci olan dokuman/fotograf/kanit ve benzeri dokumanlari suraya birakiyorum  (lutfen fotograflari buraya yerlestiriniz).

    Asagida adi gecen birkac sahis olaya taniklik etmislerdir. Bunlar Bay/Bayan (tam adlari), (tanikin istikamet ettigi yer)'da istikamet ediyorlar ve su numaradan ulasilabilir (tanikin telefon numarasi).

    Asagida adi gecen birkac sahis olaya taniklik etmislerdir. Bunlar Bay / Bayan (isim ve soy isimleri).

    Lutfen bu davayi cozmenizi rica ediyorum, Bayan, Bay Savci, size sans dileyip tesekkur ediyorum, iyi gunler.

    Polis Memurunun Imzasi]],
    ["unknown"] = "Bilinmeyen",
    ["delete"] = "Sil",
    ["at"] = "The",
    ["accusedName"] = "Sanik Adi",
    ["save"] = "Kaydet",
    ["prosecutor"] = "Savci",
    ["accused"] = "Taninan",
    ["date"] = "Tarih",
    ["see"] = "Goz At",
    ["username2"] = "Kisinin ismi",
    ["allComplaints"] = "Tum sikayetler",
    ["moveX"] = "Yerlestirmenin X-ekseni",
    ["moveY"] = "Yerlestirmenin Y-ekseni",
    ["moveZ"] = "Yerlestirmenin Z-ekseni",
    ["rotateX"] = "Donmenin X-ekseni",
    ["rotateY"] = "Donmenin Y-ekseni",
    ["rotateZ"] = "Donmenin Z-ekseni",
    ["rotateYY"] = "Donmenin Y-ekseni",
    ["width"] = "Genislik",
    ["height"] = "Yukseklik",
    ["configureLicenseplate"] = "Plakayi yapilandirmak \n icin bir arac seciniz",
    ["placeLicenseplate"] = "Plakayi (1) aracin guzel \n ve gorunulebilir yerine \n yerlestirin",
    ["placeLicenseplate2"] = "Plakayi (2) aracin guzel \n ve gorunulebilir yerine \n yerlestirin",
    ["undefined"] = "Bilgisayara erişmek için doğru işiniz yok",
    ["youWon"] = "Kazandin",
    ["youAddPenality"] = "Bir ceza ekledin",
    ["cameraCenter"] = "Kamera Merkezi",
    ["cameraSecurityOfCity"] = "Sehirin guvenlik kamerasi",
    ["switchCamera"] = "Kamerayi degistirmek icin kullan tusuna basin",
    ["cantDelete"] = "Bunu silemezsin",
    ["cantDoThat"] = "Bunu yapamazsin",
    ["noSignal"] = "SINYAL YOK",
    ["connectionProblem"] = "Baglantida bir problem var",
    ["computerMustBeHacked"] = "Bir uygulamayi acmak icin bilgisayari hacklemen gerekir",
    ["cantAffordFine"] = "Cezayi odemek icin yeterli paran yok",
    ["payFine"] = "Cezayi Ode",
    ["confirm"] = "ONAYLA",
    ["category"] = "KATEGORI",
    ["fineBook"] = "Ceza Defteri",
    ["noPayFine"] = "Para Cezasini Odemedi",
    ["personAlreadyHaveFine"] = "Bu sahis adina zaten bir para cezasi kesilmis durumda",
    ["vehicleHaveFine"] = "Bu arac adina zaten bir para cezasi kesilmis durumda",
    ["vehicleCantReceiveFine"] = "Bu araca ceza kesemezsiniz",
    ["noGoodJob"] = "Ceza eklemek icin dogru meslekte degilsiniz",
    ["userCantReceiveFine"] = "Bu oyuncuya para cezasi kesemezsin",
    ["vehicleCantHaveFine"] = "Bu araca para cezasi kesemezsin",
    ["richSanctions"] = "Daha fazla ceza kesebilirsin",
    ["mustSelectPenality"] = "Bir ceza secmen lazim",
    ["cantAddFineToHimVehicle"] = "Kendi aracina ceza kesemezsin",
    ["noGoodJobToArrestuser"] = "Bu oyuncuyu tutuklamak icin dogru meslege sahip degilsin",
    ["cantArrestPlayer"] = "Bu oyuncuyu tutuklayamazsin",
    ["needHoldPlayerToArrest"] = "Birini hapise atmak icin suruklemen lazim",
    ["justPaid"] = "Su kadar odedin",
    ["cantAfford"] = "Bunu yapmaya yeterli paran yok",
    ["arrestMenu"] = "Tutuklama Menusu",
    ["name"] = "Isim",
    ["price"] = "Ucret",
    ["reason"] = "Motif",
    ["pay"] = "Ode",
    ["arrestedPlayersList"] = "Tutuklananlarin Listesi",
    ["noArrestedPlayer"] = "Hicbir oyuncu tutuklanmamis",
    ["noJailPositions"] = "Ayarlanmis herhangi bir hapis pozisyonu yok, bir admine ulasin",
    ["weaponsList"] = "Silah Listesi",
    ["confiscate"] = "EL KOY",
    ["youSurrender"] = "Teslim Oldunuz",
    ["youArrest"] = "Tutuklusunuz",
    ["years"] = "Yil",
    ["tooMuchEntities"] = "Birçok varlığa sahipsin",
    ["spawnPropText"] = "Pervaneyi oluşturmak için [USE] tuşuna basın",
    ["youUnarrestBy"] = "Tarafından serbest bırakıldınız",
    ["youArrestBy"] = "Tarafından tutuklandın",
    ["youHaveArrest"] = "Tutukladın",
    ["policeCartrunk"] = "Polis Sandıgı",
    ["cantDeleteSelfSanctions"] = "Penalitesini silemezsin",
    ["cantEditSelfSanctions"] = "Penalitesini düzenleyemezsin",
    ["seconds"] = "saniye",
    ["cameraName"] = "Kamera Adı",
    ["cameraConfiguration"] = "Kamera Yapılandırması"
}
]=])

