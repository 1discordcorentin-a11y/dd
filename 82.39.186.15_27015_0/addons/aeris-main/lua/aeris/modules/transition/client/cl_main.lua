-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/transition/client/cl_main.lua
Aeris.Transition.Groups = Aeris.Transition.Groups or {}

function Aeris.Transition:OpenMenu()

    local RNDX = Argon.RNDX

    if IsValid(self.vInterface) then
        self.vInterface:Remove()
    end

    local vFrame = vgui.Create("Aeris:Frame")
    vFrame:SetSize(RY(1386),RY(749))
    vFrame:Center()
    vFrame:MakePopup()
    Aeris:DrawBackground(vFrame)

    self.vFrame = vFrame

    local vTopBar = vFrame:Add("DPanel")
    vTopBar:SetSize(vFrame:GetWide(),RY(100))
    vTopBar.Paint = function(self,w,h)
		
		RNDX().Rect(0, 0, w, h)
			:Rad(RY(20))
			:Color(color_white)
			:Blur(3)
			:Draw()
		RNDX.Draw(RY(20),0,0,w,h,Aeris:Color(0, 178, 255, 255*0.1))
		RNDX.DrawOutlined(RY(20),0,0,w,h,Aeris:Color(255, 255, 255, 255*0.1),RY(3))

        draw.SimpleText("Transition",Aeris:Font(34),RY(54),RY(14),color_white)


    end

	local vCloseButton = vTopBar:Add("Aeris:Button")
	vCloseButton:SetSize(RY(50), RY(50))
	vCloseButton:SetPos(vFrame:GetWide()-vCloseButton:GetWide()-RY(30), RY(25))
	vCloseButton:SetText("")
	vCloseButton.Paint = function(self,w,h)
		RNDX.Draw(RY(7),0,0,w,h,color_black)
	end
	vCloseButton.ClickSound = false
	vCloseButton.DoClick = function()
		vFrame:Remove()
	end

    local tTransitionData = {}
    tTransitionData.type = "transition"
    tTransitionData.text = ""
    tTransitionData.duration = 0
    tTransitionData.group = nil

    local vMain = vFrame:Add("DPanel")
    vMain:SetSize(RY(952),vFrame:GetTall()-vTopBar:GetTall()-RY(40))
    vMain:SetPos(0,vTopBar:GetTall()+RY(40))
    vMain.Paint = function(self,w,h)
		RNDX().Rect(0, 0, w, h)
			:Rad(RY(20))
			:Color(color_white)
			:Blur(3)
			:Draw()

        RNDX.Draw(RY(20),0,0,w,h,Aeris:Color(17,17,17,255*0.2))
        RNDX.DrawMaterial(RY(20),0,0,vFrame:GetWide(),h,Aeris:Color(255,255,255,255*0.02),Argon:Material("materials/kojin_shop/contentbg.png"))
        RNDX.DrawOutlined(RY(20),0,0,w,h,Aeris:Color(255,255,255,255*0.1),RY(3))
    

        draw.SimpleText("Type d’écran",Aeris:Font(26,"Medium"),RY(27),RY(38),color_white)

        draw.SimpleText("Texte à afficher",Aeris:Font(26,"Medium"),RY(27),RY(217),color_white)

        draw.SimpleText("Durée (0 = Aucune durée)",Aeris:Font(26,"Medium"),RY(27),RY(396),color_white)
        draw.SimpleText(tTransitionData.duration.."s",Aeris:Font(26,"Medium"),w-RY(31),RY(396),color_white,TEXT_ALIGN_RIGHT)

    end

    local vTransition = vMain:Add("Aeris:Button")
    vTransition:SetSize(RY(395),RY(47))
    vTransition:SetPos(RY(28),RY(79))
    vTransition:SetText("")
    vTransition.BGColor = Aeris:Color(255,255,255,255*0.1)
    vTransition.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,self.BGColor)
        draw.SimpleText("Transition",Aeris:Font(26,"Medium"),w/2,h/2,Aeris:Color(255,255,255,255*0.3),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)

        if tTransitionData.type == "transition" then
            self.BGColor = self.BGColor:Lerp(Aeris:Color(255,255,255,255*0.2),FrameTime()*8)
        else
            self.BGColor = self.BGColor:Lerp(Aeris:Color(255,255,255,255*0.1),FrameTime()*8)
        end
    end
    vTransition.DoClick = function()
        tTransitionData.type = "transition"
    end

    local vNarration = vMain:Add("Aeris:Button")
    vNarration:SetSize(RY(396),RY(47))
    vNarration:SetPos(RY(526),RY(79))
    vNarration:SetText("")
    vNarration.BGColor = Aeris:Color(255,255,255,255*0.1)
    vNarration.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,self.BGColor)
        draw.SimpleText("Narration",Aeris:Font(26,"Medium"),w/2,h/2,Aeris:Color(255,255,255,255*0.3),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)

        if tTransitionData.type == "narration" then
            self.BGColor = self.BGColor:Lerp(Aeris:Color(255,255,255,255*0.2),FrameTime()*8)
        else
            self.BGColor = self.BGColor:Lerp(Aeris:Color(255,255,255,255*0.1),FrameTime()*8)
        end
    end
    vNarration.DoClick = function()
        tTransitionData.type = "narration"
    end

    local vText = vMain:Add("DPanel")
    vText:SetSize(RY(895),RY(47))
    vText:SetPos(RY(26),RY(258))
    vText.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,Aeris:Color(255,255,255,255*0.1))
    end
    local vEntry = vText:Add("DTextEntry")
    vEntry:SetSize(vText:GetWide()-RY(15),vText:GetTall())
    vEntry:SetPos(RY(15),0)
    vEntry:SetFont(Aeris:Font(26,"Medium"))
    vEntry.OnChange = function()
        tTransitionData.text = vEntry:GetValue()
    end
    vEntry.Paint = function(self,w,h)
        if self:GetText() == "" then
            local sOldText = self:GetText()
            self:SetText("Entrez le texte...")
            self:DrawTextEntryText(Aeris:Color(255,255,255,255*0.3),Aeris:Color(255,255,255,255*0.3),Aeris:Color(255,255,255,255*0.3))
            self:SetText(sOldText)
            return
        end
        self:DrawTextEntryText(Aeris:Color(255,255,255,255*0.3),Aeris:Color(255,255,255,255*0.3),Aeris:Color(255,255,255,255*0.3))
    end

    local vSlider = vMain:Add("DPanel")
    vSlider:SetSize(RY(894),RY(10))
    vSlider:SetPos(RY(28),RY(440))
    vSlider.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,h/2-RY(6)/2,w,RY(6),Aeris:Color(255,255,255,255*0.1))
        if not IsValid(self.Button) then return end
        RNDX.Draw(RY(10),0,h/2-RY(6)/2,self.Button:GetX(),RY(6),Aeris:Color(0,187,255),RNDX.NO_TR+RNDX.NO_BR)
    end
    local vSliderButton = vSlider:Add("DButton")
    vSliderButton:SetSize(RY(4),RY(10))
    vSliderButton:SetText("")
    vSliderButton:SetPos(0,0)
    vSliderButton.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,Aeris:Color(0,187,255))
    end
    vSliderButton.Think = function(self)
        if not self:IsDown() then return end
        local iX = select(1, vSlider:LocalCursorPos())
        iX = math.Clamp(iX, 0, vSlider:GetWide() - self:GetWide())
        self:SetX(iX)
        vSlider.iProgress = iX/(vSlider:GetWide()-self:GetWide())*100
        tTransitionData.duration = math.Round(vSlider.iProgress*Aeris.Transition.Config.MaxDuration/100)
    end
    vSlider.Button = vSliderButton

    local vSendToServer = vMain:Add("Aeris:Button")
    vSendToServer:SetSize(RY(272),RY(42))
    vSendToServer:SetPos(RY(27),vMain:GetTall()-vSendToServer:GetTall()-RY(26))
    vSendToServer:SetText("")
    vSendToServer.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,Aeris:Color(38,100,93))
        draw.SimpleText("Envoyer au serveur",Aeris:Font(26,"Medium"),w/2,h/2,Aeris:Color(0,238,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    vSendToServer.DoClick = function()
        Aeris.Modals:CreateModal({
            title = "Confirmation Envoyer au serveur",
            content = "Voulez-vous vraiment envoyer la transition à tout le serveur ?",
            confirm = "Confirmer",
            callback = function(self, tCallbackData)
                net.Start("Aeris.Transition:SendTransition")
                net.WriteString(tTransitionData.type)
                net.WriteString(tTransitionData.text)
                net.WriteUInt(tTransitionData.duration, 32)
                net.WriteString("everyone")
                net.SendToServer()
            end,
            type = "two-choices",
            second_choice_callback = function(self) end,
            second_choice_text = "Annuler",
            second_choice_text_color = Color(255, 50, 71),
            second_choice_color = Color(100, 43, 36),
        })
    end

    local vSendToGroup = vMain:Add("Aeris:Button")
    vSendToGroup:SetSize(RY(272),RY(42))
    vSendToGroup:SetPos(RY(341),vMain:GetTall()-vSendToGroup:GetTall()-RY(26))
    vSendToGroup:SetText("")
    vSendToGroup.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,Aeris:Color(119,76,19))
        draw.SimpleText("Envoyer au groupe",Aeris:Font(26,"Medium"),w/2,h/2,Aeris:Color(231,141,12),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    vSendToGroup.DoClick = function()
        if not tTransitionData.group then return end
        net.Start("Aeris.Transition:SendTransition")
        net.WriteString(tTransitionData.type)
        net.WriteString(tTransitionData.text)
        net.WriteUInt(tTransitionData.duration, 32)
        net.WriteString(tTransitionData.group)
        net.SendToServer()
    end

    local vDeleteTransition = vMain:Add("Aeris:Button")
    vDeleteTransition:SetSize(RY(272),RY(42))
    vDeleteTransition:SetPos(RY(655),vMain:GetTall()-vDeleteTransition:GetTall()-RY(26))
    vDeleteTransition:SetText("")
    vDeleteTransition.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,Aeris:Color(100,43,36))
        draw.SimpleText("Supprimer la transition",Aeris:Font(26,"Medium"),w/2,h/2,Aeris:Color(255,50,71),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    vDeleteTransition.DoClick = function()
        net.Start("Aeris.Transition:DeleteTransition")
        net.WriteString(tTransitionData.group or "everyone")
        net.SendToServer()
    end

    local vGroups = vFrame:Add("DPanel")
    vGroups:SetSize(vFrame:GetWide()-vMain:GetWide()-RY(39),vFrame:GetTall()-vTopBar:GetTall()-RY(40))
    vGroups:SetPos(vMain:GetWide()+RY(38),vTopBar:GetTall()+RY(40))
    vGroups.Paint = function(self,w,h)
        RNDX().Rect(0, 0, w, h)
            :Rad(RY(20))
            :Color(color_white)
            :Blur(3)
            :Draw()

        RNDX.Draw(RY(20),0,0,w,h,Aeris:Color(17,17,17,255*0.2))
        RNDX.DrawMaterial(RY(20),0,0,vFrame:GetWide(),h,Aeris:Color(255,255,255,255*0.02),Argon:Material("materials/kojin_shop/contentbg.png"))
        RNDX.DrawOutlined(RY(20),0,0,w,h,Aeris:Color(255,255,255,255*0.1),RY(3))

        draw.SimpleText("Nom du groupe",Aeris:Font(26,"Medium"),RY(28),RY(38),color_white)

        draw.SimpleText("Joueurs dans le groupe",Aeris:Font(26,"Medium"),RY(28),RY(143),color_white)
    end

    local vGroupName = vGroups:Add("DPanel")
    vGroupName:SetSize(RY(339),RY(47))
    vGroupName:SetPos(RY(28),RY(79))
    vGroupName.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,Aeris:Color(255,255,255,255*0.1))
    end
    local vEntry = vGroupName:Add("DTextEntry")
    vEntry:SetSize(RY(235),vGroupName:GetTall())
    vEntry:SetPos(RY(15),0)
    vEntry:SetFont(Aeris:Font(26,"Medium"))
    vEntry.Paint = function(self,w,h)
        if self:GetText() == "" then
            local sOldText = self:GetText()
            self:SetText("Entrez le texte...")
            self:DrawTextEntryText(Aeris:Color(255,255,255,255*0.3),Aeris:Color(255,255,255,255*0.3),Aeris:Color(255,255,255,255*0.3))
            self:SetText(sOldText)
            return
        end
        self:DrawTextEntryText(Aeris:Color(255,255,255,255*0.3),Aeris:Color(255,255,255,255*0.3),Aeris:Color(255,255,255,255*0.3))
    end
    local vCreateButton = vGroupName:Add("Aeris:Button")
    vCreateButton:SetSize(RY(74),RY(33))
    vCreateButton:SetPos(vGroupName:GetWide()-vCreateButton:GetWide()-RY(7),vGroupName:GetTall()-vCreateButton:GetTall()-RY(7))
    vCreateButton:SetText("")
    vCreateButton.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,Aeris:Color(36,100,93))
        draw.SimpleText("Créer",Aeris:Font(18,"Medium"),w/2,h/2,Aeris:Color(0,238,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    vCreateButton.DoClick = function()
        if vEntry:GetValue() == "" then return end
        net.Start("Aeris.Transition:CreateGroup")
        net.WriteString(vEntry:GetValue())
        net.SendToServer()
    end

    local vPlayerAdd = vGroups:Add("DPanel")
    vPlayerAdd:SetSize(RY(339),RY(47))
    vPlayerAdd:SetPos(RY(28),RY(184))
    vPlayerAdd.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,Aeris:Color(255,255,255,255*0.1))
    end
    local vEntry = vPlayerAdd:Add("DTextEntry")
    vEntry:SetSize(RY(235),vPlayerAdd:GetTall())
    vEntry:SetPos(RY(15),0)
    vEntry:SetFont(Aeris:Font(26,"Medium"))
    vEntry.Paint = function(self,w,h)
        if self:GetText() == "" then
            local sOldText = self:GetText()
            self:SetText("Entrez le texte...")
            self:DrawTextEntryText(Aeris:Color(255,255,255,255*0.3),Aeris:Color(255,255,255,255*0.3),Aeris:Color(255,255,255,255*0.3))
            self:SetText(sOldText)
            return
        end
        self:DrawTextEntryText(Aeris:Color(255,255,255,255*0.3),Aeris:Color(255,255,255,255*0.3),Aeris:Color(255,255,255,255*0.3))
    end
    vEntry.OnChange = function(self)
        if self.AutoCompletion then self.AutoCompletion:Remove() end
        local sValue = self:GetValue()
        if sValue == "" then return end
        local vAutoCompletion = vGroups:Add("DScrollPanel")
        self.AutoCompletion = vAutoCompletion
        vAutoCompletion:SetSize(vPlayerAdd:GetWide(),0)
        vAutoCompletion:SetPos(vPlayerAdd:GetPos())
        vAutoCompletion:SetY(vPlayerAdd:GetY()+vPlayerAdd:GetTall())
        vAutoCompletion:SetZPos(100)
        vAutoCompletion:GetVBar():SetWide(RY(2))
        vAutoCompletion:GetVBar():SetHideButtons(true)
        vAutoCompletion.Paint = function(self,w,h)
            RNDX.Draw(RY(10),0,0,w,h,color_white,RNDX.BLUR)
            RNDX.Draw(RY(10),0,0,w,h,Aeris:Color(255,255,255,255*0.1))
        end
        local iTall = vPlayerAdd:GetTall()
        for _,pPlayer in ipairs(player.GetAll()) do
            if not pPlayer:getDarkRPVar("rpname"):lower():find(sValue:lower()) then continue end
            local vPlayer = vAutoCompletion:Add("Aeris:Button")
            vPlayer:Dock(TOP)
            vPlayer:DockMargin(0,0,0,RY(5))
            vPlayer:SetTall(iTall)
            vPlayer:SetText("")
            vAutoCompletion:SetTall(vAutoCompletion:GetTall()+iTall)
            if vAutoCompletion:GetTall() > RY(200) then
                vAutoCompletion:SetTall(RY(200))
            end
            vPlayer.Paint = function(self,w,h)
                draw.SimpleText(pPlayer:getDarkRPVar("rpname"),Aeris:Font(26,"Medium"),RY(10),h/2,Aeris:Color(255,255,255,255*0.3),TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
            end
            vPlayer.DoClick = function()
                self:SetValue(pPlayer:getDarkRPVar("rpname"))
                self.AutoCompletion:Remove()
            end
        end
    end
    local vAddButton = vPlayerAdd:Add("Aeris:Button")
    vAddButton:SetSize(RY(74),RY(33))
    vAddButton:SetPos(vPlayerAdd:GetWide()-vAddButton:GetWide()-RY(7),vPlayerAdd:GetTall()-vAddButton:GetTall()-RY(7))
    vAddButton:SetText("")
    vAddButton.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,Aeris:Color(36,100,93))
        draw.SimpleText("Ajouter",Aeris:Font(18,"Medium"),w/2,h/2,Aeris:Color(0,238,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    vAddButton.DoClick = function()
        local sPlayerName = vEntry:GetValue()
        for _,pPlayer in ipairs(player.GetAll()) do
            if pPlayer:getDarkRPVar("rpname") == sPlayerName then
                if not tTransitionData.group or not IsValid(pPlayer) then return end
                net.Start("Aeris.Transition:AddPlayerToGroup")
                net.WriteString(tTransitionData.group)
                net.WritePlayer(pPlayer)
                net.SendToServer()
                return
            end
        end
        notification.AddLegacy("Joueur non trouvé.", 1, 5)
    end

    local vGroupsList = vGroups:Add("DPanel")
    vGroupsList:SetSize(RY(339),RY(327))
    vGroupsList:SetPos(RY(28),RY(258))
    vGroupsList.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,Aeris:Color(255,255,255,255*0.1))
    end

    local pSelectedPlayer = nil

    local vScrollPanel = vGroupsList:Add("DScrollPanel")
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RY(15),RY(15),RY(15),RY(50))


    local tGroups = Aeris.Transition.Groups or {}
    local function RefreshGroups()

        vScrollPanel:Clear()
        tGroups = Aeris.Transition.Groups or {}
    
        for sGroup,tPlayers in pairs(tGroups) do
            local vGroup = vScrollPanel:Add("Aeris:Button")
            vGroup:Dock(TOP)
            vGroup:SetTall(RY(16))
            vGroup:SetText("")
            vGroup.ArrowRotation = 0
            vGroup.Paint = function(self,w,h)
                local iTextW,_ = draw.SimpleText("Groupe "..sGroup,Aeris:Font(18,"Medium"),0,h/2,color_white,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    
                surface.SetMaterial(Argon:Material("materials/kojin_transition/arrow.png"))
                surface.SetDrawColor(color_white)
                surface.DrawTexturedRectRotated(iTextW+RY(4)+RY(9)/2,h/2,RY(9),RY(9),self.ArrowRotation)
    
                if not self.Content then return end
    
                if self.Content.TargetTall == 0 then
                    self.ArrowRotation = Lerp(FrameTime()*10,self.ArrowRotation,0)
                else
                    self.ArrowRotation = Lerp(FrameTime()*10,self.ArrowRotation,-90)
                end
            end
    
            local vContent = vScrollPanel:Add("DPanel")
            vGroup.Content = vContent
            vContent:Dock(TOP)
            vContent:DockMargin(0,RY(8),0,RY(8))
            vContent:SetPaintBackground(false)
            vContent:SetTall(RY(1))
            for _,pPlayer in ipairs(tPlayers) do
                local sSteamID = pPlayer:SteamID()
                local sName = pPlayer:Nick()
    
                local vPlayer = vContent:Add("Aeris:Button")
                vPlayer:Dock(TOP)
                vPlayer:DockMargin(0,0,0,RY(5))
                vPlayer:SetTall(RY(12))
                vPlayer:SetText("")
                vPlayer.Paint = function(self,w,h)
                    if pSelectedPlayer == pPlayer then
                        RNDX.Draw(RY(0),0,0,w,h,Aeris:Color(255,255,255,255*0.1))
                    end
                    draw.SimpleText(sName,Aeris:Font(13,"Medium"),0,h/2,color_white,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
                    draw.SimpleText(sSteamID,Aeris:Font(13,"Medium"),w,h/2,color_white,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
                end
                vPlayer.DoClick = function()
                    pSelectedPlayer = pSelectedPlayer != pPlayer and pPlayer or nil
                end
                vContent:SetTall(vContent:GetTall()+vPlayer:GetTall()+RY(5))
            end
            vContent.iContentTall = vContent:GetTall()
            vContent.iTall = 0
            vContent.TargetTall = 0
            vContent.Think = function(self)
                self.iTall = Lerp(FrameTime()*10,self.iTall,self.TargetTall)
                self:SetTall(self.iTall)
            end
    
            vGroup.DoClick = function()
                local bMakeVisible = vContent.TargetTall == 0
                vContent.TargetTall = bMakeVisible and vContent.iContentTall or 0
                tTransitionData.group = bMakeVisible and sGroup or nil
            end
    
        end

    end
    RefreshGroups()
    vFrame.RefreshGroups = RefreshGroups

    local vBringAll = vGroupsList:Add("Aeris:Button")
    local iTextWide = Argon:GetTextWidth("Bring all",Aeris:Font(17,"Medium"))
    vBringAll:SetSize(iTextWide,RY(47))
    vBringAll:SetPos(RY(203),RY(0))
    vBringAll:SetText("")
    vBringAll.Paint = function(self,w,h)
        draw.SimpleText("Bring all",Aeris:Font(17,"Medium"),w/2,h/2,Aeris:Color(0,238,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    vBringAll.DoClick = function()
        if not tTransitionData.group then return end
        Aeris.Modals:CreateModal({
            title = "Confirmation Bring All",
            content = "Voulez-vous vraiment Bring All le groupe ?",
            confirm = "Confirmer",
            callback = function(self, tCallbackData)
                net.Start("Aeris.Transition:BringAllGroupPlayers")
                net.WriteString(tTransitionData.group)
                net.SendToServer()
            end,
            type = "two-choices",
            second_choice_callback = function(self) end,
            second_choice_text = "Annuler",
            second_choice_text_color = Color(255, 50, 71),
            second_choice_color = Color(100, 43, 36),
        })
    end

    local vDeleteGroup = vGroupsList:Add("Aeris:Button")
    local iTextWide = Argon:GetTextWidth("Supprimer",Aeris:Font(17,"Medium"))
    vDeleteGroup:SetSize(iTextWide,RY(47))
    vDeleteGroup:SetPos(RY(264),RY(0))
    vDeleteGroup:SetText("")
    vDeleteGroup.Paint = function(self,w,h)
        draw.SimpleText("Supprimer",Aeris:Font(17,"Medium"),w/2,h/2,Aeris:Color(255,50,71),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    vDeleteGroup.DoClick = function()
        if not tTransitionData.group then return end
        net.Start("Aeris.Transition:DeleteGroup")
        net.WriteString(tTransitionData.group)
        net.SendToServer()
    end

    local vKickPlayer = vGroupsList:Add("Aeris:Button")
    vKickPlayer:SetSize(RY(122),RY(33))
    vKickPlayer:SetPos(vGroupsList:GetWide()-vKickPlayer:GetWide()-RY(14),vGroupsList:GetTall()-vKickPlayer:GetTall()-RY(13))
    vKickPlayer:SetText("")
    vKickPlayer.Paint = function(self,w,h)
        RNDX.Draw(RY(10),0,0,w,h,Aeris:Color(100,43,36))
        draw.SimpleText("Kick la sélection",Aeris:Font(18,"Medium"),w/2,h/2,Aeris:Color(255,50,71),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    vKickPlayer.DoClick = function()
        if not tTransitionData.group or not IsValid(pSelectedPlayer) then return end
        net.Start("Aeris.Transition:RemovePlayerFromGroup")
        net.WriteString(tTransitionData.group)
        net.WritePlayer(pSelectedPlayer)
        net.SendToServer()
    end

end

concommand.Add("aeris_transition_open", function()
    Aeris.Transition:OpenMenu()
    gui.HideGameUI()
end)

net.Receive("Aeris.Transition:UpdateGroups", function()
    Aeris.Transition.Groups = net.ReadTable() or {}
    
    local vFrame = Aeris.Transition.vFrame
    if not IsValid(vFrame) then return end
    if not vFrame.RefreshGroups then return end
    vFrame:RefreshGroups()
end)

Aeris.Transition.CurrentTransition = Aeris.Transition.CurrentTransition or nil
net.Receive("Aeris.Transition:SendTransition", function()
    local sTransitionType = net.ReadString()
    local sTransitionText = net.ReadString()
    local iDuration = net.ReadUInt(32)
    local sGroupName = net.ReadString()

    Aeris.Transition.CurrentTransition = {
        type = sTransitionType,
        text = sTransitionText,
        duration = iDuration,
        group = sGroupName
    }

    if iDuration > 0 then
        timer.Create("Aeris.Transition:TransitionTimer:"..sGroupName, iDuration, 1, function()
            Aeris.Transition.CurrentTransition = nil
        end)
    end
end)

net.Receive("Aeris.Transition:DeleteTransition", function()
    local sGroupName = net.ReadString()
    Aeris.Transition.CurrentTransition = nil
    timer.Remove("Aeris.Transition:TransitionTimer:"..sGroupName)
end)

local iAlpha = 0
local sLabel = ""
local bDrawBG = false
hook.Add("DrawOverlay", "Aeris.Transition:DrawTransition", function()

    local RNDX = Argon.RNDX

    local w, h = ScrW(), ScrH()
    local x = w/2
    local y = h/2

    if bDrawBG then
        RNDX.Draw(0,0,0,w,h,ColorAlpha(color_black,math.Round(iAlpha)))
    end
    draw.SimpleText(sLabel,Aeris:Font(42,"Medium"),x,y,ColorAlpha(color_white,math.Round(iAlpha)),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)

    if not Aeris.Transition.CurrentTransition or not istable(Aeris.Transition.CurrentTransition) then 
        iAlpha = Lerp(FrameTime()*6,iAlpha,0)
        return 
    end
    local tTransition = Aeris.Transition.CurrentTransition
    local sTransitionType = tTransition.type
    local sTransitionText = tTransition.text
    local iDuration = tTransition.duration

    sLabel = sTransitionText
    iAlpha = Lerp(FrameTime()*6,iAlpha,255)
    bDrawBG = sTransitionType == "transition"

end)
