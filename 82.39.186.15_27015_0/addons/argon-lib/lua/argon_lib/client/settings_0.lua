-- oink.industries
-- lua source: addons/argon-lib/lua/argon_lib/client/settings.lua
local RNDX = Argon.RNDX

function Argon:OpenSettings()

    if IsValid(self.vSettings) then
        self.vSettings:Remove()
    end

    Argon:PlaySound("open")

    local cBackground = Color(0,0,0,255*0.4)
    local cOutline = Color(255,255,255,255*0.05)
    local cShadows = Color(0,0,0,255*0.5)
    local cWhite2 = Color(255,255,255,255*0.1)

    local vFrame = vgui.Create("EditablePanel")
    vFrame:SetSize(RY(1000), RY(600))
    vFrame:Center()
    vFrame:MakePopup()
    self.vSettings = vFrame

    vFrame.Paint = function(self, w, h)
        RNDX.Draw(RY(64), 0, 0, w, h, color_white, RNDX.BLUR)
        RNDX.Draw(RY(64), 0, 0, w, h, color_white, RNDX.BLUR)
        RNDX.Draw(RY(64), 0, 0, w, h, cBackground)
        RNDX.DrawOutlined(RY(64), 0, 0, w, h, cOutline, RY(2))

        Argon:StencilMask(function()
            RNDX.Draw(RY(64), 0, 0, w, h, color_white)
        end, function()
            RNDX.DrawShadows(RY(30), 0, 0, w, h, cShadows, RY(40), RY(40)*2)
        end, true)
    end

    vFrame.PaintOver = function(self, w, h)

        Argon:StencilMask(function()
            RNDX.Draw(RY(64), 0, 0, w, h, color_white)
        end, function()
            RNDX.DrawShadowsOutlined(0, 0, 0, w, h, cWhite2, RY(6), RY(6)*2)
        end)

    end

    vFrame.Close = function(self)

        Argon:PlaySound("close")
        vFrame:AlphaTo(0, 0.1, 0, function()
            self:Remove()
        end)

    end

    vFrame.Think = function(self)
        if input.IsKeyDown(KEY_ESCAPE) then
            self:Close()
            if gui.IsGameUIVisible() then
                gui.HideGameUI()
            end
        end
    end

    local cBackground = Color(255,255,255,255*0.1)
    local cShadows = Color(0,0,0,255*0.4)

    local vLeft = vFrame:Add("DPanel")
    vLeft:Dock(LEFT)
    vLeft:SetWide(RY(300))
    vLeft.Paint = function(self, w, h)
        RNDX.Draw(RY(64), 0, 0, w, h, cBackground, RNDX.NO_BR + RNDX.NO_TR)

        local old = DisableClipping(true)
        Argon:StencilMask(function()
            RNDX.Draw(0, w, 0, w, h, color_white)
        end, function()
            RNDX.DrawShadows(0, 0, 0, w, h, cShadows, RY(40), RY(40)*2)
        end)
        DisableClipping(old)
    end

    local vRight = vFrame:Add("DPanel")
    vRight:Dock(FILL)
    vRight:DockMargin(RY(50), RY(50), RY(50), RY(50))
    vRight:SetPaintBackground(false)

    local sSelectedModuleID = nil

    local function OpenModuleSettings(tModule, sModuleID)
        vRight:Clear()

        local tSettings = Argon:GetModuleSettings(sModuleID) or {}

        for iSetting, tSetting in ipairs(tSettings) do

            local vSetting = vRight:Add("DPanel")
            vSetting:Dock(TOP)
            vSetting:SetTall(RY(40))
            vSetting.Paint = function(self, w, h)
                draw.SimpleText(tSetting.name, Argon:Font(28, "Medium"), 0, h/2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            if tSetting.type == "bool" then
                local vCheck = vSetting:Add("DButton")
                vCheck:Dock(RIGHT)
                vCheck:SetText("")
                vCheck:DockMargin(0, RY(8), 0, RY(8))
                vCheck:SetWide(RY(24))
                
                local cBackground = Color(255,255,255,255*0.1)
                local mCheck = Argon:Material("argon/check.png")

                local iTrueAlpha = 0

                vCheck.Paint = function(self, w, h)
                    
                    local bValue = Argon:GetSetting(sModuleID, tSetting.id)

                    if bValue then
                        iTrueAlpha = Lerp(FrameTime() * 10, iTrueAlpha, 1)
                    else
                        iTrueAlpha = Lerp(FrameTime() * 10, iTrueAlpha, 0)
                    end

                    local iAlpha = self:GetAlpha()/255

                    RNDX.Draw(RY(6), 0, 0, w, h, cBackground)
                    RNDX.DrawOutlined(RY(6), 0, 0, w, h, cBackground, RY(1))
                    surface.SetAlphaMultiplier(iTrueAlpha*iAlpha)
                    RNDX.DrawMaterial(0, 0, 0, w, h, color_white, mCheck)
                    surface.SetAlphaMultiplier(1)
                end

                vCheck.DoClick = function(self)
                    Argon:PlaySound("click")
                    local currentValue = Argon:GetSetting(sModuleID, tSetting.id)
                    Argon:SetSetting(sModuleID, tSetting.id, not currentValue)
                end

            elseif tSetting.type == "color" then
                local vColor = vSetting:Add("DButton")
                vColor:Dock(RIGHT)
                vColor:SetText("")
                vColor:DockMargin(0, RY(8), 0, RY(8))
                vColor:SetWide(RY(24))
                
                local cBackground = Color(255,255,255,255*0.1)
                local mCheck = Argon:Material("argon/check.png")
                local cCurrentColor = Argon:GetSetting(sModuleID, tSetting.id) or Color(255,255,255)

                local iTrueAlpha = 0

                vColor.Paint = function(self, w, h)
                    
                    local bValue = Argon:GetSetting(sModuleID, tSetting.id)

                    if bValue then
                        iTrueAlpha = Lerp(FrameTime() * 10, iTrueAlpha, 1)
                    else
                        iTrueAlpha = Lerp(FrameTime() * 10, iTrueAlpha, 0)
                    end

                    local iAlpha = self:GetAlpha()/255

                    RNDX.Draw(RY(6), 0, 0, w, h, cBackground)
                    RNDX.DrawOutlined(RY(6), 0, 0, w, h, cBackground, RY(1))
                
                    RNDX.Draw(RY(4), RY(4), RY(4), RY(16), RY(16), cCurrentColor)
                end

                vColor.DoClick = function(self)
                    Argon:PlaySound("click")
                    if IsValid(self.vColorPopup) then
                        self.vColorPopup:Remove()
                        return
                    end
                    local vColorPopup = vgui.Create("DColorMixer")
                    self.vColorPopup = vColorPopup
                    vColorPopup:SetSize(RY(300), RY(200))
                    vColorPopup:SetPos(gui.MouseX(), gui.MouseY())
                    vColorPopup:MakePopup()
                    vColorPopup.Think = function(self)
                        if not IsValid(vFrame) then
                            self:Remove()
                        end
                        if not self:IsPopup() then
                            self:Remove()
                        end
                        if input.IsMouseDown(MOUSE_LEFT) and (not self:IsHovered() and not self:IsChildHovered()) and not vColor:IsHovered() then
                            self:Remove()
                        end
                    end

                    vColorPopup.ValueChanged = function(self, color)
                        cCurrentColor = color
                        Argon:SetSetting(sModuleID, tSetting.id, color)
                    end
                end

            end

            vSetting:SetAlpha(0)
            vSetting:AlphaTo(255, 0.5, 0.05 * iSetting)
        
        end

    end

    local vBanner = vLeft:Add("DPanel")
    vBanner:Dock(TOP)
    vBanner:SetTall(RY(141))

    local mBanner = Argon:Material("argon/banner.png")
    local cBanner = Color(217, 217, 217)
    local cOutline = Color(255,255,255,255*0.1)

    local iW,iH = RY(250), RY(91)
    vBanner.Paint = function(self, w, h)
        local iX,iY = RY(25), RY(25)
        RNDX.DrawMaterial(0, iX, iY, iW, iH, cBanner, mBanner)
        RNDX.Draw(0, 0, h-RY(2), w, RY(2), cOutline)
    end

    local tModules = self:GetModules()
    
    local cOutline = Color(255,255,255,255*0.1)

    local iModuleCount = 0
    for sModuleID, tModule in pairs(tModules) do

        iModuleCount = iModuleCount + 1

        local vModuleButton = vLeft:Add("DButton")
        vModuleButton:Dock(TOP)
        vModuleButton:SetTall(RY(50))
        vModuleButton:SetText("")
        vModuleButton.iAlpha = 0.3
        vModuleButton.iBGAlpha = 0
        vModuleButton.iBGTextAlpha = 0
        vModuleButton.iBGX = 0

        local sName = tModule.Name and tModule.Name:upper() or "Unnamed Module"

        vModuleButton.Paint = function(self, w, h)

            if self:IsHovered() or sModuleID == sSelectedModuleID then
                self.iAlpha = Lerp(FrameTime() * 6, self.iAlpha, 1)
                self.iBGAlpha = Lerp(FrameTime() * 6, self.iBGAlpha, 0.1)
                self.iBGTextAlpha = Lerp(FrameTime() * 6, self.iBGTextAlpha, 0.05)
                self.iBGX = Lerp(FrameTime() * 6, self.iBGX, 0)
            else
                self.iAlpha = Lerp(FrameTime() * 6, self.iAlpha, 0.3)
                self.iBGAlpha = Lerp(FrameTime() * 6, self.iBGAlpha, 0)
                self.iBGTextAlpha = Lerp(FrameTime() * 6, self.iBGTextAlpha, 0)
                self.iBGX = Lerp(FrameTime() * 6, self.iBGX, -RY(30))
            end

            local iAlpha = self:GetAlpha()/255

            surface.SetAlphaMultiplier(self.iAlpha*iAlpha)
            draw.SimpleText(sName, Argon:Font(24, "Bold"), RY(20), h/2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            surface.SetAlphaMultiplier(self.iBGAlpha*iAlpha)
            RNDX.Draw(0, 0, 0, w, h, color_white)
            surface.SetAlphaMultiplier(self.iBGTextAlpha*iAlpha)
            draw.SimpleText(sName, Argon:Font(90, "Black"), self.iBGX, h/2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            surface.SetAlphaMultiplier(1)
       
            RNDX.Draw(0, 0, h-RY(1), w, RY(1), cOutline)

        end

        vModuleButton.OnCursorEntered = function(self)
            Argon:PlaySound("hover")
        end

        vModuleButton.DoClick = function(self)
            sSelectedModuleID = sModuleID
            OpenModuleSettings(tModule, sModuleID)
            Argon:PlaySound("click")
        end

        vModuleButton:SetAlpha(0)
        vModuleButton:AlphaTo(255, 0.2, 0.05 * iModuleCount)

    end

    vFrame:SetAlpha(0)
    vFrame:AlphaTo(255, 0.1, 0)

    vLeft:SetAlpha(0)
    vLeft:AlphaTo(255, 0.4, 0)

end

concommand.Add("argon_settings", function()
    gui.HideGameUI()
    Argon:OpenSettings()
end)

list.Set("DesktopWindows","Argon Lib", {
	title = "Argon Lib",
	icon = "argon/logo.png",
	init = function()
        Argon:OpenSettings()
	end
})
