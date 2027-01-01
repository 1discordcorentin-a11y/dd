-- oink.industries
-- lua source: addons/slawer_elections/lua/slawer_elections/client/vgui/voting.lua
local PANEL = {}

local matGradientDown = Material("vgui/gradient-d")

function PANEL:Init()
    local iW, iH = ScrH() * 0.8, ScrH() * 0.4

    self:SetSize(iW, iH)
    self:Center()
    
    self:SetTitleYOffset(self:GetTall() * 0.07)
    self:SetTitle(Slawer.Elections:L("elections"))

    self.lblVoters = Label(Slawer.Elections:L("up_to_x_can_vote"):format(player.GetCount()), self)
    self.lblVoters:SetSize(iW * 0.43, iH * 0.074)
    self.lblVoters:SetPos(iW * 0.02, iH * 0.91)
    self.lblVoters:SetFont("Slawer.Elections:M22")
    self.lblVoters:SetContentAlignment(6)

    self.pnlList = vgui.Create("Slawer.Elections:DScrollPanel", self)
    self.pnlList:SetSize(iW * 0.43, iH * 0.75)
    self.pnlList:SetPos(iW * 0.02, iH * 0.15)

    self.pnlCandidate = vgui.Create("DPanel", self)
    self.pnlCandidate:SetSize(iW * 0.51, iH * 0.815)
    self.pnlCandidate:SetPos(iW * 0.47, iH * 0.15)
    self.pnlCandidate:SetVisible(false)
    self.pnlCandidate.cLeftBar = color_white
    self.pnlCandidate.tSplittedProgram = {}
    function self.pnlCandidate:Paint(iW, iH)
        draw.RoundedBox(8, 0, 0, iW, iH, Slawer.Elections.CFG.Colors.Secondary)
        draw.RoundedBoxEx(4, 0, 0, 6, iH, self.cLeftBar, true, false, true, false)

        local iYFirst = iH * 0.635 - ((#self.tSplittedProgram) * iH * 0.06) / 2

        for k, v in ipairs(self.tSplittedProgram) do
            draw.SimpleText(v, "Slawer.Elections:M22", iW * 0.5 + 3, iYFirst + (k - 1) * (iH * 0.06), color_white, 1)
        end
    end

    local iW, iH = self.pnlCandidate:GetWide(), self.pnlCandidate:GetTall()

    self.pnlCandidate.pnlAvatar = vgui.Create("DModelPanel", self.pnlCandidate)
    self.pnlCandidate.pnlAvatar:SetSize(iH * 0.25, iH * 0.25)
    self.pnlCandidate.pnlAvatar:SetPos(iW * 0.5 - self.pnlCandidate.pnlAvatar:GetWide() * 0.5 + 3, iH * 0.01)
    self.pnlCandidate.pnlAvatar:SetFOV(10)
    self.pnlCandidate.pnlAvatar:SetCamPos(Vector(85, 0, 50))
    self.pnlCandidate.pnlAvatar:SetLookAt(Vector(0, 0, 66))
    self.pnlCandidate.pnlAvatar:SetAnimated(true)
    self.pnlCandidate.pnlAvatar:SetDirectionalLight(BOX_LEFT, color_white)
    self.pnlCandidate.pnlAvatar:SetDirectionalLight(BOX_RIGHT, color_white)
    function self.pnlCandidate.pnlAvatar:LayoutEntity()end

    self.pnlCandidate.lblName = vgui.Create("DLabel", self.pnlCandidate)
    self.pnlCandidate.lblName:SetSize(iW * 0.9, iH * 0.08)
    self.pnlCandidate.lblName:SetPos(iW * 0.05 + 3, iH * 0.29)
    self.pnlCandidate.lblName:SetText("")
    self.pnlCandidate.lblName:SetTextColor(color_white)
    self.pnlCandidate.lblName:SetFont("Slawer.Elections:B28")
    self.pnlCandidate.lblName:SetContentAlignment(5)

    self.pnlCandidate.lblGroup = vgui.Create("DLabel", self.pnlCandidate)
    self.pnlCandidate.lblGroup:SetSize(iW * 0.9, iH * 0.06)
    self.pnlCandidate.lblGroup:SetPos(iW * 0.05 + 3, iH * 0.37)
    self.pnlCandidate.lblGroup:SetText("")
    self.pnlCandidate.lblGroup:SetTextColor(color_white)
    self.pnlCandidate.lblGroup:SetFont("Slawer.Elections:M22")
    self.pnlCandidate.lblGroup:SetContentAlignment(5)

    self.pnlCandidate.btnVote = vgui.Create("Slawer.Elections:DButton", self.pnlCandidate)
    self.pnlCandidate.btnVote:SetSize(iW * 0.9, iH * 0.1)
    self.pnlCandidate.btnVote:SetPos(iW * 0.05 + 3, iH * 0.86)
    self.pnlCandidate.btnVote:SetText("")
    self.pnlCandidate.btnVote.pCandidate = nil
    function self.pnlCandidate.btnVote:DoClick()
        if not IsValid(self.pCandidate) then return end
        
        Slawer.Elections:NetStart("vote", {pCandidate = self.pCandidate:UserID()})
    end
end

function PANEL:UpdateCandidate(pCandidate, tInfo)
    local iPoliticalGroup = Slawer.Elections.CFG.PoliticalGroups[tInfo.iPoliticalGroup]

    self.pnlCandidate.lblName:SetText(pCandidate:Nick())
    self.pnlCandidate.lblGroup:SetText(iPoliticalGroup.name)
    self.pnlCandidate.pnlAvatar:SetModel(pCandidate:GetModel())
    self.pnlCandidate.cLeftBar = iPoliticalGroup.color
    self.pnlCandidate.btnVote.pCandidate = pCandidate
    self.pnlCandidate.btnVote:SetBackgroundColor(iPoliticalGroup.color)
    self.pnlCandidate.btnVote:SetText(Slawer.Elections:L("vote_for_x"):format(pCandidate:Nick()))

    self.pnlCandidate.btnVote:SetVisible(not (Slawer.Elections.MyVoteInfo and Slawer.Elections.MyVoteInfo.bVoted))

    self.pnlCandidate.tSplittedProgram = string.Explode("\n", DarkRP.textWrap(tInfo.sProgram, "Slawer.Elections:M22", self.pnlCandidate:GetWide() * 0.9))
end

function PANEL:SelectCandidate(pCandidate, tInfo)
    if not self.pnlCandidate:IsVisible() then
        self:UpdateCandidate(pCandidate, tInfo)
        self.pnlCandidate:SetVisible(true)

        return
    end

    local iX, iY = self.pnlCandidate:GetPos()
    
    self.bAnimating = true

    -- begins
    self.pnlCandidate:AlphaTo(0, 0.15)
    self.pnlCandidate:MoveTo(iX + 10, iY, 0.15, 0, -1, function()
        self.pnlCandidate.pnlAvatar:SetVisible(false)

        timer.Simple(0.15, function()
            if IsValid(self) and IsValid(self.pnlCandidate) then
                -- displaying    
                self.pnlCandidate:AlphaTo(255, 0.15)
                self.pnlCandidate:MoveTo(iX, iY, 0.15, 0, -1, function()
                    self.bAnimating = false
                end)
                
                -- updating
                self:UpdateCandidate(pCandidate, tInfo)
                self.pnlCandidate.pnlAvatar:SetVisible(true)
            end
        end)
    end)

end

function PANEL:Populate(tCandidates)
    local pnlSelf = self
    local iW, iH = self:GetWide(), self:GetTall()

    local pnlSelected

    self.tCandidates = tCandidates

    for k, v in SortedPairsByMemberValue(tCandidates, "iVotes", true) do
        if not IsValid(k) then continue end

        local iPoliticalGroup = Slawer.Elections.CFG.PoliticalGroups[v.iPoliticalGroup]

        local pnlCandidate = vgui.Create("DPanel", self.pnlList)
        pnlCandidate:SetTall(iH * 0.15)
        pnlCandidate:Dock(TOP)
        pnlCandidate.iLerp = 0
        pnlCandidate.cGradient = ColorAlpha(iPoliticalGroup.color, 100)
        function pnlCandidate:Paint(iW, iH)
            if not IsValid(k) then
                return self:Remove()
            end

            self.iLerp = Lerp(RealFrameTime() * 5, self.iLerp, pnlSelected == self and iH or 0)

            if Slawer.Elections.MyVoteInfo and Slawer.Elections.MyVoteInfo.bVoted and Slawer.Elections.MyVoteInfo.pCandidate == k then
                draw.RoundedBoxEx(8, 0, 0, iW, iH, iPoliticalGroup.color, true, true, false, false)
                draw.RoundedBoxEx(8, 1, 1, iW - 2, iH - 2, Slawer.Elections.CFG.Colors.Secondary, true, true, false, false)
            else
                draw.RoundedBoxEx(8, 0, 0, iW, iH, Slawer.Elections.CFG.Colors.Secondary, true, true, false, false)
            end
            
            surface.SetMaterial(matGradientDown)
            surface.SetDrawColor(self.cGradient)
            surface.DrawTexturedRect(0, iH - math.floor(self.iLerp), iW, self.iLerp)

            draw.SimpleText((Slawer.Elections.Candidates[k] or {}).iVotes or 0, "Slawer.Elections:B35", iW * 0.95, iH * 0.5, color_white, 2, 1)
            draw.SimpleText(k:Nick(), "Slawer.Elections:B22", iW * 0.23, iH * 0.18, color_white)
            draw.SimpleText(iPoliticalGroup.name, "Slawer.Elections:M22", iW * 0.23, iH * 0.46, color_white)
        end

        local pnlModel = vgui.Create("DModelPanel", pnlCandidate)
        pnlModel:SetSize(iH * 0.15, iH * 0.15)
        pnlModel:SetPos(iH * 0.02)
        pnlModel:SetModel(k:GetModel())
        pnlModel:SetFOV(10)
        pnlModel:SetCamPos(Vector(85, 0, 50))
        pnlModel:SetLookAt(Vector(0, 0, 66))
        pnlModel:SetAnimated(true)
        pnlModel:SetDirectionalLight(BOX_LEFT, color_white)
        pnlModel:SetDirectionalLight(BOX_RIGHT, color_white)
        function pnlModel:LayoutEntity()end

        local pnlBar = vgui.Create("DPanel", self.pnlList)
        pnlBar:Dock(TOP)
        pnlBar:SetTall(iH * 0.016)
        pnlBar:DockMargin(0, 0, 0, iH * 0.033)
        pnlBar.iLerp = 0
        pnlBar.iVotes = (Slawer.Elections.Candidates[k] or {}).iVotes or 0
        function pnlBar:SetProgress(iVotes)
        end
        function pnlBar:Paint(iW, iH)
            self.iVotes = (Slawer.Elections.Candidates[k] or {}).iVotes or 0
        
            self.iLerp = Lerp(RealFrameTime() * 5, self.iLerp, self:GetWide() / player.GetCount() * self.iVotes)

            draw.RoundedBoxEx(8, 0, 0, self.iLerp, iH, iPoliticalGroup.color, false, false, true, true)
        end

        local btnSelect = vgui.Create("DButton", pnlCandidate)
        btnSelect:Dock(FILL)
        btnSelect:SetText("")
        btnSelect.Paint = nil
        function btnSelect:DoClick()
            if pnlSelf.bAnimating then return end

            pnlSelected = self:GetParent()
            pnlSelf:SelectCandidate(k, v)
        end
    end
end

function PANEL:Think()
    if not LocalPlayer():Alive() or GetGlobalInt("Slawer.Elections:CurrentState") ~= 2 then return self:Delete() end
end

vgui.Register("Slawer.Elections:Voting", PANEL, "Slawer.Elections:EditablePanel")

