-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_5d604135fceb.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_gangmenu_create.lua",[=[
local PANEL = {}

function PANEL:Init()
    self.animMultiplier = 0
    self.leftBorderW = BRICKS_SERVER.Func.ScreenScale( 6 )
    self.currentStep = 1
end

function PANEL:CreateStepPanel( parent, h, text, subText )
    self.stepPanels = self.stepPanels or {}
    local stepNumber = #self.stepPanels+1

    local rounding = BRICKS_SERVER.Func.ScreenScale( 10 )
    local margin10 = BRICKS_SERVER.Func.ScreenScale( 10 )
    local margin25 = BRICKS_SERVER.Func.ScreenScale( 25 )

    local errorIconMat = Material( "bricks_server/step_error.png", "noclamp smooth" )
    local completedIconMat = Material( "bricks_server/step_completed.png", "noclamp smooth" )
    local iconSize = BRICKS_SERVER.Func.ScreenScale( 24 )

    surface.SetFont( "BRICKS_SERVER_Font22B" )
    local textW, textH = surface.GetTextSize( string.upper( text ) )

    surface.SetFont( "BRICKS_SERVER_Font20B" )
    local subTextW, subTextH = surface.GetTextSize( subText )

    local stepPanel = vgui.Create( "DPanel", parent )
    stepPanel:Dock( TOP )
    stepPanel:SetTall( h )
    stepPanel:DockMargin( 0, margin25, 0, 0 )
    stepPanel.leftW = BRICKS_SERVER.Func.ScreenScale( 50 )
    stepPanel.Paint = function( self2, w, h )
        local isAvailable = true--self.currentStep >= stepNumber or self.stepPanels[stepNumber-1].completed

        if( not isAvailable ) then
            surface.SetAlphaMultiplier( 0.5 )
        end

        draw.RoundedBox( rounding, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
        draw.RoundedBox( rounding, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2, 200 ) )

        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3, 100 ) )
        surface.DrawRect( self.leftBorderW, 0, self2.leftW, h )

        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 10 ) )
        surface.SetMaterial( self2.completed and completedIconMat or errorIconMat )
        surface.DrawTexturedRect( self.leftBorderW+self2.leftW/2-iconSize/2, h/2-iconSize/2, iconSize, iconSize )

        local highlightColor = BRICKS_SERVER.Func.GetTheme( 3 )
        if( isAvailable ) then
            highlightColor = self2.completed and BRICKS_SERVER.DEVCONFIG.BaseThemes.Green or BRICKS_SERVER.DEVCONFIG.BaseThemes.Red
        end

        BRICKS_SERVER.Func.DrawPartialRoundedBox( rounding, 0, 0, 6, h, highlightColor, 2*self.leftBorderW, h )
    
        local leftMargin = self.leftBorderW+self2.leftW+margin25
        draw.SimpleText( string.upper( text ), "BRICKS_SERVER_Font22B", leftMargin, margin25, BRICKS_SERVER.Func.GetTheme( 5 ) )
        draw.SimpleText( subText, "BRICKS_SERVER_Font20B", leftMargin, margin25+textH, BRICKS_SERVER.Func.GetTheme( 6, 50 ) )
        surface.SetAlphaMultiplier( 1 )
    end
    stepPanel.requirementEntries = {}
    stepPanel.AddRequirement = function( self2, requirementText, hasPassed, infoFunc )
        surface.SetFont( "BRS.Font.Bold20" )
        requirementText = string.upper( requirementText )

        local tickIconMat = Material( "bricks_server/accept_16.png" )
        local crossIconMat = Material( "bricks_server/decline_16.png" )
        local iconSize = BRICKS_SERVER.Func.ScreenScale( 16 )
    
        local requirementEntry = vgui.Create( "DPanel", self2.requirementsPanel )
        requirementEntry:Dock( LEFT )
        requirementEntry:SetWide( self2.requirementsPanel:GetTall()+surface.GetTextSize( requirementText )+margin10+(infoFunc and self2.requirementsPanel:GetTall() or 0) )
        requirementEntry:DockMargin( 0, 0, margin10, 0 )
        requirementEntry.hasPassed = hasPassed()
        requirementEntry.Paint = function( self2, w, h )
            local highlightColor = self2.hasPassed and BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen or BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed

            draw.RoundedBox( 5, 0, 0, w, h, Color( highlightColor.r, highlightColor.g, highlightColor.b, 25 ) )

            surface.SetDrawColor( highlightColor )
            surface.SetMaterial( self2.hasPassed and tickIconMat or crossIconMat )
            surface.DrawTexturedRect( h/2-iconSize/2, h/2-iconSize/2, iconSize, iconSize )

            draw.SimpleText( requirementText, "BRS.Font.Bold20", w-margin10-(infoFunc and h or 0), h/2-1, highlightColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
        end

        if( infoFunc ) then
            local infoButton = vgui.Create( "DButton", requirementEntry )
            infoButton:Dock( RIGHT )
            infoButton:SetWide( self2.requirementsPanel:GetTall() )
            infoButton:SetText( "" )
            infoButton.Paint = function( self2, w, h )
                draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 6, 5+(self2:IsHovered() and 5 or 0) ), false, true, false, true )
        
                draw.SimpleText( "!", "BRICKS_SERVER_Font30B", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6, 50 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end
            infoButton.DoClick = infoFunc
        end

        local reqWide = self2.requirementsPanel:GetWide()
        self2.requirementsPanel:SetWide( reqWide+(reqWide != 0 and margin10 or 0)+requirementEntry:GetWide() )

        table.insert( self2.requirementEntries, { requirementEntry, hasPassed } )
    end
    stepPanel.UpdateCompletion = function( self2 )
        local requirementsCompleted = true
        for k, v in ipairs( self2.requirementEntries ) do
            local passed = v[2]()
            v[1].hasPassed = passed

            if( passed ) then continue end
            requirementsCompleted = false
        end

        self2.completed = self2.isCompletedFunc( requirementsCompleted )

        if( not self2.completed or self.currentStep > stepNumber ) then return end
        self.currentStep = stepNumber+1
    end

    stepPanel.requirementsPanel = vgui.Create( "Panel", stepPanel )
    stepPanel.requirementsPanel:SetTall( BRICKS_SERVER.Func.ScreenScale( 30 ) )
    stepPanel.requirementsPanel:SetPos( self.leftBorderW+stepPanel.leftW+margin25+subTextW+margin25, margin25+(textH+subTextH)/2-stepPanel.requirementsPanel:GetTall()/2 )

    table.insert( self.stepPanels, stepPanel )
    return stepPanel
end

function PANEL:FillPanel()
    local rounding = BRICKS_SERVER.Func.ScreenScale( 10 )
    local margin5 = BRICKS_SERVER.Func.ScreenScale( 5 )
    local margin10 = BRICKS_SERVER.Func.ScreenScale( 10 )
    local margin25 = BRICKS_SERVER.Func.ScreenScale( 25 )
    local margin50 = BRICKS_SERVER.Func.ScreenScale( 50 )

    local contentPanel = vgui.Create( "Panel", self )
    contentPanel.OnSizeChanged = function( self2, w, h )
        self2:SetPos( margin50, self.panelHeight/2-h/2 )
    end
    contentPanel:SetSize( self.panelWide-2*margin50, 0 )

    local newPageIconMat = Material( "bricks_server/gang_page_new.png", "noclamp smooth" )
    local newPageIconSize = BRICKS_SERVER.Func.ScreenScale( 75 )
    local newIconMat = Material( "bricks_server/gang_new_banner.png", "noclamp smooth" )
    local newIconSize = BRICKS_SERVER.Func.ScreenScale( 75 )

    surface.SetFont( "BRICKS_SERVER_Font40B" )
    local contentH = select( 2, surface.GetTextSize( "CRÉER UNE NOUVELLE FAMILLE" ) )

    surface.SetFont( "BRICKS_SERVER_Font20B" )
    contentH = contentH+select( 2, surface.GetTextSize( "INVITER VOS AMI(ES) ET GAGNER BEAUCOUP D'ARGENT" ) )-BRICKS_SERVER.Func.ScreenScale( 20 )

    local headerPanel = vgui.Create( "DPanel", contentPanel )
    headerPanel:Dock( TOP )
    headerPanel:SetTall( BRICKS_SERVER.Func.ScreenScale( 150 ) )
    headerPanel.leftW = BRICKS_SERVER.Func.ScreenScale( 175 )
    headerPanel.Paint = function( self2, w, h )
        draw.RoundedBox( rounding, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
        draw.RoundedBox( rounding, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2, 200 ) )

        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3, 100 ) )
        surface.DrawRect( self.leftBorderW, 0, self2.leftW, h )

        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 50 ) )
        surface.SetMaterial( newPageIconMat )
        surface.DrawTexturedRect( self.leftBorderW+self2.leftW/2-newPageIconSize/2, h/2-newPageIconSize/2, newPageIconSize, newPageIconSize )
        
        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 25 ) )
        surface.SetMaterial( newIconMat )
        surface.DrawTexturedRect( self.leftBorderW+self2.leftW-newIconSize, 0, newIconSize, newIconSize )

        local leftMargin = self.leftBorderW+self2.leftW+(h-contentH)/2
        draw.SimpleText( "CRÉER UNE NOUVELLE FAMILLE", "BRICKS_SERVER_Font40B", leftMargin-1, h/2-contentH/2-BRICKS_SERVER.Func.ScreenScale( 10 ), BRICKS_SERVER.Func.GetTheme( 6, 50 ), 0, 0 )
        draw.SimpleText( "INVITER VOS AMI(ES) ET GAGNER BEAUCOUP D'ARGENT", "BRICKS_SERVER_Font20B", leftMargin, h/2+contentH/2+BRICKS_SERVER.Func.ScreenScale( 4 ), BRICKS_SERVER.Func.GetTheme( 6, 50 ), 0, TEXT_ALIGN_BOTTOM )
    
        if( not self2.startLoading or CurTime() >= self2.startLoading+1 or CurTime()-firstPanel.startLoading < 0.2 ) then return end

        local circleThick = BRICKS_SERVER.Func.ScreenScale( 5 )
        local circleR = BRICKS_SERVER.Func.ScreenScale( 25 )
        BRICKS_SERVER.Func.DrawArc( w-h/2, h/2, circleR, circleThick, 0, 360, BRICKS_SERVER.Func.GetTheme( 3 ) )

        local percent = CurTime()*1
        BRICKS_SERVER.Func.DrawArc( w-h/2, h/2, circleR, circleThick, -360*percent, -360*percent+50, BRICKS_SERVER.Func.GetTheme( 5 ) )
    end

    contentPanel:SetTall( headerPanel:GetTall() )

    headerPanel.gradient = vgui.Create( "bricks_server_gradientanim", headerPanel )
    headerPanel.gradient:SetPos( 0, 0 )
    headerPanel.gradient:SetSize( self.leftBorderW, headerPanel:GetTall() )
    headerPanel.gradient:SetDirection( 1 )
    headerPanel.gradient:SetCornerRadius( rounding )
    headerPanel.gradient:SetRoundedBoxDimensions( false, false, 20, false )
    headerPanel.gradient:TasteTheRainbow()
    headerPanel.gradient:StartAnim()

    local pricePanel
    local createButton = vgui.Create( "DButton", headerPanel )
    createButton:Dock( RIGHT )
    createButton:DockMargin( 0, margin50, margin25, margin50 )
    createButton:SetWide( BRICKS_SERVER.Func.ScreenScale( 200 ) )
    createButton:SetText( "" )
    createButton.Paint = function( self2, w, h )
        draw.RoundedBox( rounding, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, 50 ) )

        self2.hoverPercent = math.Clamp( (self2.hoverPercent or 0)+(self2:IsHovered() and 5 or -5), 0, 100 )

        local x, y = self2:LocalToScreen( 0, 0 )
        render.SetScissorRect( x+w/2-w*(self2.hoverPercent/200), y, x+w/2+w*(self2.hoverPercent/200), y+h, true )
        draw.RoundedBox( rounding, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, 100 ) )
        render.SetScissorRect( 0, 0, 0, 0, false )

        draw.SimpleText( "CRÉER", "BRICKS_SERVER_Font30B", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6, 50 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end

    pricePanel = vgui.Create( "DPanel", headerPanel )
    pricePanel:Dock( RIGHT )
    pricePanel:DockMargin( 0, margin50, margin25, margin50 )
    pricePanel:SetWide( BRICKS_SERVER.Func.ScreenScale( 150 ) )
    pricePanel.Paint = function( self2, w, h )
        draw.RoundedBox( rounding, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, 50 ) )

        draw.SimpleText( DarkRP.formatMoney( BRICKS_SERVER.CONFIG.GANGS["Creation Fee"] or 1500 ), "BRICKS_SERVER_Font30B", w/2, h/2, BRICKS_SERVER.DEVCONFIG.BaseThemes.Green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end

    -- First Step
    local firstPanel = self:CreateStepPanel( contentPanel, BRICKS_SERVER.Func.ScreenScale( 150 ), "Nom de la famille", "Un nom cool pour une nouvelle famille" )
    contentPanel:SetTall( contentPanel:GetTall()+margin25+firstPanel:GetTall() )

    local gangNameEntry = vgui.Create( "bricks_server_textentry", firstPanel )
    gangNameEntry:SetSize( contentPanel:GetWide()*0.3, BRICKS_SERVER.Func.ScreenScale( 40 ) )
    gangNameEntry:SetPos( self.leftBorderW+firstPanel.leftW+margin25, firstPanel:GetTall()-margin25-gangNameEntry:GetTall() )
    gangNameEntry:SetFont( "BRICKS_SERVER_Font22" )
    gangNameEntry.backColor = BRICKS_SERVER.Func.GetTheme( 0, 100 )
    local newGangName = ""
    gangNameEntry.OnChange = function()
        newGangName = string.Trim( gangNameEntry:GetValue() )
        firstPanel:UpdateCompletion()
    end

    firstPanel:AddRequirement( "+" .. BRICKS_SERVER.DEVCONFIG.GangNameCharMin .. " Length", function() 
        return string.len( newGangName ) >= BRICKS_SERVER.DEVCONFIG.GangNameCharMin
    end )

    firstPanel:AddRequirement( "< " .. BRICKS_SERVER.DEVCONFIG.GangNameCharMax .. " Length", function() 
        return string.len( newGangName ) <= BRICKS_SERVER.DEVCONFIG.GangNameCharMax
    end )

    firstPanel:AddRequirement( "Only Letters/Numbers", function() 
        return not string.match( string.Replace( newGangName, " ", "" ), "[%W]" )
    end )

    firstPanel.isCompletedFunc = function( requirementsPassed )
        return requirementsPassed
    end

    -- Third Step
    local thirdPanel = self:CreateStepPanel( contentPanel, BRICKS_SERVER.Func.ScreenScale( 160 ), "Couleur de la famille", "Une couleur superbe qui sera affiché dans les meilleurs endroits" )
    contentPanel:SetTall( contentPanel:GetTall()+margin25+thirdPanel:GetTall() )

    thirdPanel.bottom = vgui.Create( "Panel", thirdPanel )
    thirdPanel.bottom:Dock( BOTTOM )
    thirdPanel.bottom:SetTall( BRICKS_SERVER.Func.ScreenScale( 50 ) )
    thirdPanel.bottom:DockMargin( self.leftBorderW+thirdPanel.leftW+margin25, 0, margin25, margin25 )

    local newGangColour

    local colourOptions = { 
        Color( 244, 67, 54 ),
        Color( 233, 30, 99 ),
        Color( 156, 39, 176 ),
        Color( 103, 58, 183 ),
        Color( 63, 81, 181 ),
        Color( 33, 150, 243 ),
        Color( 3, 169, 244 ),
        Color( 0, 188, 212 ),
        Color( 0, 150, 136 ),
        Color( 76, 175, 80 ),
        Color( 139, 195, 74 ),
        Color( 205, 220, 57 ),
        Color( 255, 235, 59 ),
        Color( 255, 193, 7 ),
        Color( 255, 152, 0 ),
        Color( 255, 87, 34 ),
    }

    -- colourOptions = {}
    -- for i = 0, 9 do
    --     table.insert( colourOptions, HSVToColor( (360/10)*i, 0.8, 1 ) )
    -- end

    local colourEntrySize = math.floor( (thirdPanel.bottom:GetTall()-margin5)/2 )

    local colourGrid = vgui.Create( "DIconLayout", thirdPanel.bottom )
    colourGrid:Dock( LEFT )
    colourGrid:SetWide( (math.ceil( #colourOptions/2 )*(colourEntrySize+margin5))-margin5 )
    colourGrid:SetSpaceX( margin5 )
    colourGrid:SetSpaceY( margin5 )
    
    local whiteColour = BRICKS_SERVER.DEVCONFIG.BaseThemes.White
    local circleBorder = BRICKS_SERVER.Func.ScreenScale( 2 )
    for k, v in ipairs( colourOptions ) do
        local colourEntry = vgui.Create( "DButton", colourGrid )
        colourEntry:SetSize( colourEntrySize, colourEntrySize )
        colourEntry:SetText( "" )
        colourEntry.Paint = function( self2, w, h )
            self2.hoverAlpha = math.Clamp( (self2.hoverAlpha or 0)+(self2:IsHovered() and 5 or -5), 0, 100 )

            local isSelected = v == newGangColour
            if( isSelected or self2.hoverAlpha != 0 ) then
                local oldClipping = DisableClipping( true )
                surface.SetAlphaMultiplier( isSelected and 1 or self2.hoverAlpha/255 )
                BRICKS_SERVER.Func.DrawCircle( w/2, h/2, w/2+circleBorder, whiteColour )
                surface.SetAlphaMultiplier( 1 )
                DisableClipping( oldClipping )
            end

            BRICKS_SERVER.Func.DrawCircle( w/2, h/2, w/2, v )
        end
        colourEntry.DoClick = function()
            if( newGangColour == v ) then
                newGangColour = nil
            else
                newGangColour = v
            end

            thirdPanel:UpdateCompletion()
        end
    end

    thirdPanel.isCompletedFunc = function( requirementsPassed )
        return newGangColour != nil
    end

    -- Create Button
    createButton.DoClick = function()
        for k, v in ipairs( self.stepPanels ) do
            if( not v.completed ) then return end
        end
        
        net.Start( "BRS.Net.CreateGang" )
            net.WriteString( newGangName )
        net.SendToServer()
    end
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_gangmenu_create", PANEL, "DPanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_gangmenu_dashboard.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel( gangTable )
    local graphs = {
        [1] = {
            Title = BRICKS_SERVER.Func.L( "gangMembers" ),
            Color1 = Color( 128, 38, 38 ),
            Color2 = Color( 210, 74, 74 ),
            HighlightColor = Color( 201, 70, 70 ),
            SubTitle = function() 
                local memberCount = table.Count( gangTable.Members or {} )
                return memberCount .. ((memberCount != 1 and " MEMBRES") or " MEMBRE")
            end,
            BottomTitle = "MEMBRES EN LIGNE",
            BottomSubTitle = function() 
                local onlineCount = 0
                for k, v in pairs( gangTable.Members or {} ) do
                    local ply = player.GetBySteamID( k )

                    if( IsValid( ply ) ) then
                        onlineCount = onlineCount+1
                    end
                end
                return onlineCount
            end
        },
        [2] = {
            Title = BRICKS_SERVER.Func.L( "gangBalance" ),
            Color1 = Color( 39, 128, 100 ),
            Color2 = Color( 74, 211, 114 ),
            HighlightColor = Color( 71, 204, 112 ),
            SubTitle = function() return DarkRP.formatMoney( gangTable.Money or 0 ) end,
            BottomTitle = "DERNIÈRE TRANSACTION",
            BottomSubTitle = function() 
                local transaction

                if( transaction ) then
                    return {
                        { ((transaction >= 0 and "+") or "-") .. DarkRP.formatMoney( transaction ), "BRICKS_SERVER_Font33", ((transaction >= 0 and Color( 71, 204, 112 )) or Color( 229, 62, 62 )) }
                    }
                else
                    return "???"
                end
            end
        },
        [4] = {
            Title = BRICKS_SERVER.Func.L( "gangLevel" ),
            Color1 = Color( 196, 32, 201 ),
            Color2 = Color( 166, 61, 212 ),
            HighlightColor = Color( 194, 34, 202 ),
            SubTitle = function() return gangTable.Level or 0 end,
            BottomTitle = "PROGRESSION D'XP",
            BottomSubTitle = function() 
                local currentXP = math.max( 0, (gangTable.Experience or 0)-BRICKS_SERVER.Func.GetGangExpToLevel( 0, (gangTable.Level or 0) ) )
                local goalXP = math.max( 0, BRICKS_SERVER.Func.GetGangExpToLevel( (gangTable.Level or 0), (gangTable.Level or 0)+1 ) )
                return {
                    { string.Comma( math.floor( currentXP ) ) }, 
                    { "/" .. string.Comma( math.floor( goalXP ) ) .. "XP", "BRICKS_SERVER_Font28B", Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 75 ) }
                }
            end,
        }
    }

    if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "storage" ) ) then
        graphs[3] = {
            Title = BRICKS_SERVER.Func.L( "gangStorage" ),
            Color1 = Color( 76, 113, 212 ),
            Color2 = Color( 81, 80, 171 ),
            HighlightColor = Color( 80, 84, 175 ),
            SubTitle = function() 
                return {
                    { table.Count( gangTable.Storage or {} ) }, 
                    { "/" .. BRICKS_SERVER.Func.GangGetUpgradeInfo( LocalPlayer():GetGangID(), "StorageSlots" )[1], "BRICKS_SERVER_Font28B" }
                }
            end,
            BottomTitle = "PLACE UTILISÉ DU STOCKAGE",
            BottomSubTitle = function() return math.Clamp( 100*(table.Count( gangTable.Storage or {} )/BRICKS_SERVER.Func.GangGetUpgradeInfo( LocalPlayer():GetGangID(), "StorageSlots" )[1]), 0, 100 ) .. "% REMPLIE" end
        }
    else
        graphs[3] = {
            Title = BRICKS_SERVER.Func.L( "gangStorage" ),
            Color1 = Color( 76, 113, 212 ),
            Color2 = Color( 81, 80, 171 ),
            HighlightColor = Color( 80, 84, 175 ),
            SubTitle = function() 
                return {
                    { 0 }, 
                    { "/" .. 0, "BRICKS_SERVER_Font28B" }
                }
            end,
            BottomTitle = "STOCKAGE DÉSACTIVÉ",
            BottomSubTitle = function() return "0% REMPLIE" end
        }
    end

    local outerMargin = 24

    local panelWide = self.panelWide-(2*outerMargin)
    
    local statisticsBack = vgui.Create( "DPanel", self )
    statisticsBack:Dock( TOP )
    statisticsBack:DockMargin( outerMargin, outerMargin, outerMargin, 0 )
    statisticsBack:DockPadding( 0, 35, 0, 0 )
    statisticsBack:SetTall( BRICKS_SERVER.Func.ScreenScale( 275 ) )
    statisticsBack.Paint = function( self2, w, h ) 
        draw.SimpleText( BRICKS_SERVER.Func.L( "gangInformation" ), "BRICKS_SERVER_Font30", 0, 0, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 150 ), 0, 0 )
    end

    local graphSpacing = 30
    local graphWide = (panelWide-((#graphs-1)*graphSpacing))/#graphs
    local graphBackTall = statisticsBack:GetTall()-35

    for k, v in ipairs( graphs ) do
        local graphBack = vgui.Create( "DPanel", statisticsBack )
        graphBack:Dock( LEFT )
        graphBack:DockMargin( 0, 0, graphSpacing, 0 )
        graphBack:SetWide( graphWide )
        graphBack.Paint = function( self2, w, h ) end

        local graphTop = vgui.Create( "DPanel", graphBack )
        graphTop:Dock( TOP )
        graphTop:SetTall( graphBackTall*0.6 )
        graphTop.Paint = function( self2, w, h ) 
            BRICKS_SERVER.Func.DrawGradientRoundedBox( 8, 0, 0, w, h, 1, v.Color1, v.Color2 )

            draw.SimpleText( string.upper( v.Title ), "BRICKS_SERVER_Font28B", w/2, h/2+4, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 150 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM )

            if( not istable( v.SubTitle() ) ) then
                draw.SimpleText( v.SubTitle(), "BRICKS_SERVER_Font36B", w/2, h/2-4, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, 0 )
            else
                local textW, textH = 0, 0
                for k, v in pairs( v.SubTitle() ) do
                    surface.SetFont( v[2] or "BRICKS_SERVER_Font36B" )
                    local addTextW, addTextH = surface.GetTextSize( v[1] or "" )
                    textW, textH = textW+addTextW, math.max( textH, addTextH )
                end

                local previousTextW = 0
                for k, v in pairs( v.SubTitle() ) do
                    surface.SetFont( v[2] or "BRICKS_SERVER_Font36B" )
                    local newTextW, newTextH = surface.GetTextSize( v[1] or "" )

                    draw.SimpleText( v[1], (v[2] or "BRICKS_SERVER_Font36B"), (w/2)-(textW/2)+previousTextW, h/2-4+textH, (v[3] or BRICKS_SERVER.Func.GetTheme( 6 )), 0, TEXT_ALIGN_BOTTOM )

                    previousTextW = previousTextW+newTextW
                end
            end
        end

        surface.SetFont( "BRICKS_SERVER_Font21" )
        local bottomTitleX, bottomTitleY = surface.GetTextSize( v.BottomTitle or "" )

        surface.SetFont( "BRICKS_SERVER_Font33" )
        local bottomSubTitleX, bottomSubTitleY = 0, 0

        if( not istable( v.BottomSubTitle() ) ) then
            bottomSubTitleX, bottomSubTitleY = surface.GetTextSize( v.BottomSubTitle() or "" )
        else
            for k, v in pairs( v.BottomSubTitle() ) do
                surface.SetFont( v[2] or "BRICKS_SERVER_Font33" )
                local addTextW, addTextH = surface.GetTextSize( v[1] or "" )
                bottomSubTitleX, bottomSubTitleY = bottomSubTitleX+addTextW, math.max( bottomSubTitleY, addTextH )
            end
        end

        local textSpacing = -6
        local contentH = bottomTitleY+textSpacing+bottomSubTitleY

        local graphBottom = vgui.Create( "DPanel", graphBack )
        graphBottom:Dock( BOTTOM )
        graphBottom:SetTall( graphBackTall-graphTop:GetTall()-BRICKS_SERVER.Func.ScreenScale( 20 ) )
        graphBottom.Paint = function( self2, w, h ) 
            draw.RoundedBox( 10, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

            BRICKS_SERVER.Func.DrawPartialRoundedBox( 8, 0, 0, w, 8, v.Color2, w, 20 )

            local startY = 8+((h-8)/2)-(contentH/2)-2

            draw.SimpleText( v.BottomTitle, "BRICKS_SERVER_Font21", 25, startY, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 75 ) )

            if( not istable( v.BottomSubTitle() ) ) then
                draw.SimpleText( v.BottomSubTitle(), "BRICKS_SERVER_Font33", 25, startY+bottomTitleY+textSpacing, BRICKS_SERVER.Func.GetTheme( 6 ) )
            else
                local previousTextW = 0
                for k, v in pairs( v.BottomSubTitle() ) do
                    surface.SetFont( v[2] or "BRICKS_SERVER_Font33" )
                    local newTextW, newTextH = surface.GetTextSize( v[1] or "" )

                    draw.SimpleText( v[1], (v[2] or "BRICKS_SERVER_Font33"), 25+previousTextW, startY+bottomTitleY+textSpacing+bottomSubTitleY, (v[3] or BRICKS_SERVER.Func.GetTheme( 6 )), 0, TEXT_ALIGN_BOTTOM )

                    previousTextW = previousTextW+newTextW
                end
            end
        end
    end

    local bottomBack = vgui.Create( "DPanel", self )
    bottomBack:Dock( FILL )
    bottomBack:DockMargin( outerMargin, outerMargin, outerMargin, outerMargin )
    bottomBack.Paint = function( self2, w, h ) end

    local memberLeftMargin = 25

    local membersBack = vgui.Create( "DPanel", bottomBack )
    membersBack:Dock( LEFT )
    membersBack:SetWide( panelWide*0.38 )
    membersBack.Paint = function( self2, w, h ) 
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

        BRICKS_SERVER.Func.DrawPartialRoundedBox( 8, 0, 0, w, 10, BRICKS_SERVER.Func.GetTheme( 3 ), w, 20 )

        draw.SimpleText( string.upper( BRICKS_SERVER.Func.L( "gangMembers" ) ), "BRICKS_SERVER_Font21", memberLeftMargin, 25, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 75 ) )
    end

    local membersScroll = vgui.Create( "bricks_server_scrollpanel_bar", membersBack )
    membersScroll:Dock( FILL )
    membersScroll:DockMargin( memberLeftMargin, 60, 15, 25 )

    function self.RefreshMembers()
        membersScroll:Clear()

        local showMembers = {}
        for k, v in pairs( gangTable.Members ) do
            local memberPly = player.GetBySteamID( k )

            table.insert( showMembers, { v[2]+((not IsValid( memberPly ) and 100) or 0), IsValid( memberPly ), k, v[1], v[2] } ) -- sort value, online, steamid, name, groupid
        end

        table.SortByMember( showMembers, 1, true )

        for k, v in pairs( showMembers ) do
            local playerEnt = player.GetBySteamID( v[3] )
            local playerName = v[4]
        
            if( IsValid( playerEnt ) ) then
                playerName = playerEnt:Nick()
            end

            local avatarBoxH = BRICKS_SERVER.Func.ScreenScale( 50 )
            local circleRadius = BRICKS_SERVER.Func.ScreenScale( 7 )

            surface.SetFont( "BRICKS_SERVER_Font33" )
            local bottomTitleX, bottomTitleY = surface.GetTextSize( playerName or "" )
    
            surface.SetFont( "BRICKS_SERVER_Font21" )
            local bottomSubTitleX, bottomSubTitleY = surface.GetTextSize( gangTable.Roles[v[5]][1] or "" )
    
            local textSpacing = -2
            local contentH = bottomTitleY+textSpacing+bottomSubTitleY

            local playerBack = vgui.Create( "DPanel", membersScroll )
            playerBack:Dock( TOP )
            playerBack:DockMargin( 0, 0, 0, 15 )
            playerBack:SetTall( avatarBoxH+(circleRadius*0.45) )
            local alpha = 0
            local playerButton
            local clickColor = Color( BRICKS_SERVER.Func.GetTheme( 0 ).r, BRICKS_SERVER.Func.GetTheme( 0 ).g, BRICKS_SERVER.Func.GetTheme( 0 ).b, 50 )
            playerBack.Paint = function( self2, w, h )
                if( IsValid( playerButton ) ) then
                    if( not playerButton:IsDown() and playerButton:IsHovered() ) then
                        alpha = math.Clamp( alpha+3, 0, 50 )
                    else
                        alpha = math.Clamp( alpha-3, 0, 50 )
                    end
            
                    draw.RoundedBox( 5, 0, 0, w, h, Color( BRICKS_SERVER.Func.GetTheme( 0 ).r, BRICKS_SERVER.Func.GetTheme( 0 ).g, BRICKS_SERVER.Func.GetTheme( 0 ).b, alpha ) )
        
                    BRICKS_SERVER.Func.DrawClickCircle( playerButton, w, h, clickColor )
                end

                local startY = (avatarBoxH/2)-(contentH/2)-2

                draw.SimpleText( playerName, "BRICKS_SERVER_Font33", avatarBoxH+15, startY, BRICKS_SERVER.Func.GetTheme( 6 ) )
                draw.SimpleText( string.upper( gangTable.Roles[v[5]][1] ), "BRICKS_SERVER_Font21", avatarBoxH+15+1, startY+bottomTitleY+textSpacing, (gangTable.Roles[v[5]][2] or BRICKS_SERVER.Func.GetTheme( 6 )) )
            end

            local playerIcon = vgui.Create( "bricks_server_rounded_avatar" , playerBack )
            playerIcon:SetPos( 0, 0 )
            playerIcon:SetSize( avatarBoxH, avatarBoxH )
            playerIcon.rounded = 8
            if( IsValid( playerEnt ) ) then
                playerIcon:SetPlayer( playerEnt, 64 )
            else
                playerIcon:SetSteamID( util.SteamIDTo64( v[3] ), 64 )
            end

            playerButton = vgui.Create( "DButton", playerBack )
            playerButton:SetSize( (panelWide*0.38)-memberLeftMargin-15, avatarBoxH+(circleRadius*0.45) )
            playerButton:SetText( "" )
            local x, y, w, h = 0, 0, playerButton:GetWide(), playerButton:GetTall()
            playerButton.Paint = function( self2, w, h )
                local toScreenX, toScreenY = self2:LocalToScreen( 0, 0 )
                if( x != toScreenX or y != toScreenY ) then
                    x, y = toScreenX, toScreenY
                end

                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 2 ) )
                draw.NoTexture()
                BRICKS_SERVER.Func.DrawCircle( h-circleRadius, h-circleRadius, circleRadius+2, 45 )
        
                draw.NoTexture()
                if( IsValid( playerEnt ) ) then
                    surface.SetDrawColor( BRICKS_SERVER.DEVCONFIG.BaseThemes.Green )
                else
                    surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3 ) )
                end
                BRICKS_SERVER.Func.DrawCircle( h-circleRadius, h-circleRadius, circleRadius, 45 )
            end
            playerButton.DoClick = function( self2 )
                self2.Menu = vgui.Create( "bricks_server_dmenu" )

                if( not actions ) then
                    if( LocalPlayer():GangHasPermission( "ChangePlayerRoles" ) ) then
                        self2.Menu:AddOption( "Set rank", function()
                            local options = {}
                            for k, v in pairs( gangTable.Roles or {} ) do
                                options[k] = v[1]
                            end

                            BRICKS_SERVER.Func.ComboRequest( "Gang", BRICKS_SERVER.Func.L( "gangRankQuery" ), groupID, options, function( value, data ) 
                                if( (gangTable.Roles or {})[data] ) then
                                    if( groupID != data ) then
                                        net.Start( "BRS.Net.GangSetRank" )
                                            net.WriteString( v[3] )
                                            net.WriteUInt( data, 16 )
                                        net.SendToServer()
                                    else
                                        notification.AddLegacy( BRICKS_SERVER.Func.L( "gangPlayerAlreadyRank" ), 1, 3 )
                                    end
                                else
                                    notification.AddLegacy( BRICKS_SERVER.Func.L( "gangInvalidRank" ), 1, 3 )
                                end
                            end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ) )
                        end )
                    end

                    if( LocalPlayer():GangHasPermission( "KickPlayers" ) ) then
                        self2.Menu:AddOption( BRICKS_SERVER.Func.L( "gangKick" ), function()
                            BRICKS_SERVER.Func.Query( BRICKS_SERVER.Func.L( "gangKickConfirm" ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ), BRICKS_SERVER.Func.L( "cancel" ), function() 
                                net.Start( "BRS.Net.GangKick" )
                                    net.WriteString( v[3] )
                                net.SendToServer()
                            end )
                        end )
                    end
                else
                    for k, v in pairs( actions ) do
                        self2.Menu:AddOption( v[1], v[2] )
                    end
                end

                self2.Menu:Open()
                self2.Menu:SetPos( x+w+5, y+(h/2)-(self2.Menu:GetTall()/2) )
            end
        end
    end
    self.RefreshMembers()

    local actionsBack = vgui.Create( "DPanel", bottomBack )
    actionsBack:Dock( RIGHT )
    actionsBack:SetWide( graphWide )
    actionsBack:DockPadding( 0, 35, 0, 0 )
    actionsBack.Paint = function( self2, w, h ) 
        draw.SimpleText( string.upper( BRICKS_SERVER.Func.L( "gangActions" ) ), "BRICKS_SERVER_Font21", 0, 0, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 75 ) )
    end

    local actionsScroll = vgui.Create( "bricks_server_scrollpanel", actionsBack )
    actionsScroll:Dock( FILL )

    local actions = {}

    if( LocalPlayer():GangHasPermission( "DepositMoney" ) ) then
        table.insert( actions, {
            Name = BRICKS_SERVER.Func.L( "gangDepositMoney" ),
            Color = Color( 207, 72, 72 ),
            ColorDown = BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed,
            Func = function()
                BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "gangDepositMoneyQuery" ), (BRICKS_SERVER.CONFIG.GANGS["Minimum Deposit"] or 1000), function( number ) 
                    if( ((gangTable.Money or 0)+number or 0) <= (BRICKS_SERVER.Func.GangGetUpgradeInfo( LocalPlayer():GetGangID(), "MaxBalance" )[1] or 1000000000) ) then
                        if( number >= (BRICKS_SERVER.CONFIG.GANGS["Minimum Deposit"] or 1000) ) then
                            net.Start( "BRS.Net.GangDepositMoney" )
                                net.WriteUInt( number, 32 )
                            net.SendToServer()
                        else
                            BRICKS_SERVER.Func.Message( BRICKS_SERVER.Func.L( "gangDepositMoneyLess", DarkRP.formatMoney( BRICKS_SERVER.CONFIG.GANGS["Minimum Deposit"] or 1000 ) ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ) )
                        end
                    else
                        BRICKS_SERVER.Func.Message( BRICKS_SERVER.Func.L( "gangDepositMoneyMuch" ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ) )
                    end
                end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
            end
        } )
    end

    if( LocalPlayer():GangHasPermission( "WithdrawMoney" ) ) then
        table.insert( actions, {
            Name = BRICKS_SERVER.Func.L( "gangWithdrawMoney" ),
            Color = Color( 65, 190, 110 ),
            ColorDown = BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen,
            Func = function()
                BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "gangWithdrawMoneyQuery" ), (BRICKS_SERVER.CONFIG.GANGS["Minimum Withdraw"] or 1000), function( number ) 
                    if( (gangTable.Money or 0) >= number ) then
                        if( number >= (BRICKS_SERVER.CONFIG.GANGS["Minimum Withdraw"] or 1000) ) then
                            net.Start( "BRS.Net.GangWithdrawMoney" )
                                net.WriteUInt( number, 32 )
                            net.SendToServer()
                        else
                            BRICKS_SERVER.Func.Message( BRICKS_SERVER.Func.L( "gangWithdrawMoneyLess", DarkRP.formatMoney( BRICKS_SERVER.CONFIG.GANGS["Minimum Withdraw"] or 1000 ) ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ) )
                        end
                    else
                        BRICKS_SERVER.Func.Message( BRICKS_SERVER.Func.L( "gangWithdrawMoneyMuch" ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ) )
                    end
                end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
            end
        } )
    end

    if( LocalPlayer():GangHasPermission( "InvitePlayers" ) ) then
        table.insert( actions, {
            Name = BRICKS_SERVER.Func.L( "gangInvitePlayer" ),
            Func = function()
                local options = {}
                for k, v in pairs( player.GetAll() ) do
                    if( gangTable.Members[v:SteamID()] ) then continue end
                    
                    options[v:SteamID()] = v:Nick() .. " (" .. ((not v:IsBot() and v:SteamID()) or "BOT") .. ")"
                end
    
                BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "gangInvitePlayerQuery" ), BRICKS_SERVER.Func.L( "none" ), options, function( value, data ) 
                    if( options[data] ) then
                        net.Start( "BRS.Net.GangInvite" )
                            net.WriteString( data )
                        net.SendToServer()
                    else
                        notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidPlayer" ), 1, 3 )
                    end
                end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
            end
        } )
    end

    if( gangTable.Owner == LocalPlayer():SteamID() ) then
        table.insert( actions, {
            Name = BRICKS_SERVER.Func.L( "gangDisband" ),
            Func = function()
                BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "gangDisbandQuery", string.upper( gangTable.Name ) ), "", function( text ) 
                    if( text == string.upper( gangTable.Name ) ) then
                        net.Start( "BRS.Net.GangDisband" )
                        net.SendToServer()
                    end
                end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
            end
        } )

        table.insert( actions, {
            Name = BRICKS_SERVER.Func.L( "gangTransfer" ),
            Func = function()
                local options = {}
                for k, v in pairs( gangTable.Members ) do
                    if( (gangTable.Owner or "") == k ) then continue end

                    options[k] = v[1]
                end
    
                BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "gangTransferQuery" ), BRICKS_SERVER.Func.L( "none" ), options, function( value, data ) 
                    if( options[data] ) then
                        net.Start( "BRS.Net.GangTransfer" )
                            net.WriteString( data )
                        net.SendToServer()
                    else
                        notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidPlayer" ), 1, 3 )
                    end
                end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
            end
        } )
    else
        table.insert( actions, {
            Name = BRICKS_SERVER.Func.L( "gangLeave" ),
            Func = function()
                BRICKS_SERVER.Func.Query( BRICKS_SERVER.Func.L( "gangLeaveQuery" ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ), BRICKS_SERVER.Func.L( "cancel" ), function() 
                    net.Start( "BRS.Net.GangLeave" )
                    net.SendToServer()
                end )
            end
        } )
    end

    for k, v in pairs( actions ) do
        local action = vgui.Create( "DButton", actionsScroll )
        action:Dock( TOP )
        action:SetTall( BRICKS_SERVER.Func.ScreenScale( 50 ) )
        action:DockMargin( 0, 0, 0, BRICKS_SERVER.Func.ScreenScale( 15 ) )
        action:SetText( "" )
        local Alpha = 0
        action.Paint = function( self2, w, h ) 
            if( not self2:IsDown() and self2:IsHovered() ) then
                Alpha = math.Clamp( Alpha+5, 0, 100 )
            else
                Alpha = math.Clamp( Alpha-5, 0, 100 )
            end
        
            draw.RoundedBox( 8, 0, 0, w, h, (v.Color or BRICKS_SERVER.Func.GetTheme( 2 )) )

            surface.SetAlphaMultiplier( Alpha/255 )
            draw.RoundedBox( 8, 0, 0, w, h, (v.ColorDown or BRICKS_SERVER.Func.GetTheme( 3 )) )
            surface.SetAlphaMultiplier( 1 )

            BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, (v.ColorDown or BRICKS_SERVER.Func.GetTheme( 3 )) )

            draw.SimpleText( string.upper( v.Name ), "BRICKS_SERVER_Font21", 15, h/2, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 100 ), 0, TEXT_ALIGN_CENTER )
        end
        action.DoClick = v.Func
    end

    local chatBack = vgui.Create( "DPanel", bottomBack )
    chatBack:Dock( FILL )
    chatBack:DockMargin( outerMargin, 0, outerMargin, 0 )
    chatBack.Paint = function( self2, w, h ) 
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

        BRICKS_SERVER.Func.DrawPartialRoundedBox( 8, 0, 0, w, 10, BRICKS_SERVER.Func.GetTheme( 3 ), w, 20 )

        draw.SimpleText( string.upper( BRICKS_SERVER.Func.L( "gangChat" ) ), "BRICKS_SERVER_Font21", memberLeftMargin, 25, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 75 ) )
    end

    local chatMessageBack
    if( LocalPlayer():GangHasPermission( "SendMessages" ) ) then
        chatMessageBack = vgui.Create( "DPanel", chatBack )
        chatMessageBack:Dock( BOTTOM )
        chatMessageBack:DockMargin( 15, 0, 15, 15 )
        chatMessageBack:SetTall( BRICKS_SERVER.Func.ScreenScale( 40 ) )
        chatMessageBack.Paint = function( self2, w, h ) 
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
        end

        local chatMessageEntry
        local function sendChatMessage()
            if( BRICKS_SERVER.CONFIG.GANGS["Disable Gang Chat"] ) then
                BRICKS_SERVER.Func.Message( BRICKS_SERVER.Func.L( "gangMessageDisabled" ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ) )
                return
            end

            local message = chatMessageEntry:GetValue()
            if( message and message != "" ) then
                net.Start( "BRS.Net.GangSendMessage" )
                    net.WriteString( message )
                net.SendToServer()
            end

            chatMessageEntry:SetText( "" )
        end

        local chatMessageButton = vgui.Create( "DButton", chatMessageBack )
        chatMessageButton:Dock( RIGHT )
        chatMessageButton:SetWide( chatMessageBack:GetTall() )
        chatMessageButton:SetText( "" )
        local Alpha = 0
        local sendMat = Material( "bricks_server/gang_send.png" )
        chatMessageButton.Paint = function( self2, w, h ) 
            if( not self2:IsDown() and self2:IsHovered() ) then
                Alpha = math.Clamp( Alpha+5, 0, 100 )
            else
                Alpha = math.Clamp( Alpha-5, 0, 100 )
            end

            surface.SetAlphaMultiplier( Alpha/255 )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
            surface.SetAlphaMultiplier( 1 )

            BRICKS_SERVER.Func.DrawClickCircle( self2, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )

            surface.SetDrawColor( 255, 255, 255, 20+(235*(Alpha/100)) )
            surface.SetMaterial( sendMat )
            local iconSize = BRICKS_SERVER.Func.ScreenScale( 24 )
            surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
        end
        chatMessageButton.DoClick = sendChatMessage

        chatMessageEntry = vgui.Create( "bricks_server_search", chatMessageBack )
        chatMessageEntry:Dock( FILL )
        chatMessageEntry:DockMargin( 10, 0, 0, 0 )
        chatMessageEntry:SetFont( "BRICKS_SERVER_Font21" )
        chatMessageEntry.backFont = "BRICKS_SERVER_Font21"
        chatMessageEntry.backText = string.upper( BRICKS_SERVER.Func.L( "gangMessage" ) .. "..." )
        chatMessageEntry.backTextColor = Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 75 )
        chatMessageEntry.OnEnter = sendChatMessage
    end

    local chatScroll = vgui.Create( "bricks_server_scrollpanel_bar", chatBack )
    chatScroll:Dock( BOTTOM )
    chatScroll:DockMargin( 15, 0, 15, 15 )
    chatScroll.Paint = function( self2, w, h ) end
    local scrollH = 0
    chatScroll.pnlCanvas.Paint = function( self2, w, h ) 
        if( scrollH != h ) then
            scrollH = h
            chatScroll.VBar:AnimateTo( scrollH, 0 ) 
        end
    end

    local chatScrollMaxH = (ScrH()*0.65)-40-(2*outerMargin)-statisticsBack:GetTall()-outerMargin-60-((chatMessageBack and 55) or 0)-10

    self.chatSlots = 0
    function self.AddGangChatMessage( time, message, memberSteamID )
        self.chatSlots = self.chatSlots+1
        chatScroll:SetTall( math.min( chatScrollMaxH, chatScroll:GetTall()+((self.chatSlots % 2 == 0 and 15) or 0) ) )

        local memberTable = (gangTable.Members or {})[memberSteamID] or {}
        local groupData = (gangTable.Roles or {})[memberTable[2] or 0] or {}

        surface.SetFont( "BRICKS_SERVER_Font21" )
        local bottomTitleX, bottomTitleY = surface.GetTextSize( memberTable[1] or "NIL" )

        surface.SetFont( "BRICKS_SERVER_Font26" )
        local bottomSubTitleX, bottomSubTitleY = surface.GetTextSize( message or "" )

        surface.SetFont( "BRICKS_SERVER_Font17" )
        local timeTextX, timeTextY = surface.GetTextSize( BRICKS_SERVER.Func.FormatTimeInPlace( time ) or "" )

        local bottomTitleFullW = bottomTitleX+8+timeTextX
        local messageWidth = (2*12)+((bottomSubTitleX > bottomTitleFullW and bottomSubTitleX) or bottomTitleFullW)

        local textSpacing = -6
        local contentH = bottomTitleY+textSpacing+bottomSubTitleY

        local messageEntry = vgui.Create( "DPanel", chatScroll )
        messageEntry:Dock( TOP )
        messageEntry:DockMargin( 0, 15, math.max( 10, panelWide-(2*outerMargin)-membersBack:GetWide()-graphWide-messageWidth-30-10 ), 0 )
        messageEntry:SetTall( 60 )
        local messageWrap, lineCount
        messageEntry.Paint = function( self2, w, h ) 
            draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

            local startY = (h/2)-(contentH/2)-2

            draw.SimpleText( (memberTable[1] or "NIL"), "BRICKS_SERVER_Font21", 12, startY, (groupData[2] or BRICKS_SERVER.Func.GetTheme( 5 )) )

            if( not messageWrap ) then
                messageWrap, lineCount = BRICKS_SERVER.Func.TextWrap( message, "BRICKS_SERVER_Font26", w-24 )
                messageEntry:SetTall( 60+((lineCount-1)*bottomSubTitleY) )
                contentH = bottomTitleY+textSpacing+(lineCount*bottomSubTitleY)
                chatScroll:SetTall( math.min( chatScrollMaxH, chatScroll:GetTall()+messageEntry:GetTall() ) )
            end

            BRICKS_SERVER.Func.DrawNonParsedText( messageWrap, "BRICKS_SERVER_Font26", 12, startY+bottomTitleY+textSpacing, BRICKS_SERVER.Func.GetTheme( 6 ), 0 )

            draw.SimpleText( BRICKS_SERVER.Func.FormatTimeInPlace( time ), "BRICKS_SERVER_Font15", 12+bottomTitleX+8, startY+bottomTitleY-1, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 75 ), 0, TEXT_ALIGN_BOTTOM )
        end

        return messageEntry
    end

    function self.RefreshGangChat()
        chatScroll:Clear()
        self.chatSlots = 0

        local gangID = LocalPlayer():GetGangID()

        if( not BRS_GANG_CHATS or not BRS_GANG_CHATS[gangID] ) then return end

        local sortedMessages = table.Copy( BRS_GANG_CHATS[gangID] )
        table.SortByMember( sortedMessages, 1, true )

        for k, v in ipairs( sortedMessages ) do
            local messageEntry = self.AddGangChatMessage( v[1], v[2], v[3] )
        end
    end
    self.RefreshGangChat()

    hook.Add( "BRS.Hooks.InsertGangChat", self, function( self, messageKey )
        if( IsValid( self ) ) then
            local gangID = LocalPlayer():GetGangID()
            local messageTable = ((BRS_GANG_CHATS or {})[gangID] or {})[messageKey]

            if( not messageTable ) then return end

            self.AddGangChatMessage( messageTable[1], messageTable[2], messageTable[3] )
            surface.PlaySound( "UI/buttonclick.wav" ) 
        else
            hook.Remove( "BRS.Hooks.InsertGangChat", self )
        end
    end )

    local inboxButton = vgui.Create( "DButton", self )
    inboxButton:SetSize( BRICKS_SERVER.Func.ScreenScale( 40 ), BRICKS_SERVER.Func.ScreenScale( 40 ) )
    inboxButton:SetPos( panelWide+outerMargin-inboxButton:GetWide(), ((outerMargin+35)/2)-(inboxButton:GetTall()/2) )
    inboxButton:SetText( "" )
    local Alpha = 0
    local inboxMat = Material( "bricks_server/invite.png" )
    inboxButton.Paint = function( self2, w, h )
        if( self2:IsDown() ) then
            Alpha = 0
        elseif( self2:IsHovered() ) then
            Alpha = math.Clamp( Alpha+5, 0, 35 )
        else
            Alpha = math.Clamp( Alpha-5, 0, 35 )
        end
    
        draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 0 ) )
        surface.SetAlphaMultiplier( Alpha/255 )
        draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
        surface.SetAlphaMultiplier( 1 )
    
        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 1 ) )
        surface.SetMaterial( inboxMat )
        local iconSize = BRICKS_SERVER.Func.ScreenScale( 24 )
        surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
    end

    BRICKS_SERVER.Func.GangCreateInbox( self, inboxButton, false, 0, inboxButton:GetPos() )
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_gangmenu_dashboard", PANEL, "DPanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_gangmenu_members.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:FillPanel( gangTable )
    local topBar = vgui.Create( "DPanel", self )
    topBar:Dock( TOP )
    topBar:DockMargin( 10, 10, 10, 5 )
    topBar:SetTall( 40 )
    topBar.Paint = function( self2, w, h ) end

    if( LocalPlayer():GangHasPermission( "InvitePlayers" ) ) then
        local invite = vgui.Create( "DButton", topBar )
        invite:Dock( RIGHT )
        invite:DockMargin( 5, 0, 0, 0 )
        invite:SetWide( 155 )
        invite:SetText( "" )
        local Alpha = 0
        local inviteMat = Material( "bricks_server/invite.png" )
        invite.Paint = function( self2, w, h )
            draw.RoundedBox(4, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( (self2:IsHovered() and 2 or 3) ))
            draw.SimpleText("Inviter un joueur", "BRICKS_SERVER_Font22", w / 2, h / 2, BRICKS_SERVER.Func.GetTheme( 6, (self2:IsHovered() and 255 or 100) ), 1, 1)
        end
        invite.DoClick = function()
            local options = {}
            for k, v in pairs( player.GetAll() ) do
                if( gangTable.Members[v:SteamID()] ) then continue end
                
                options[v:SteamID()] = v:Nick() .. " (" .. ((not v:IsBot() and v:SteamID()) or "BOT") .. ")"
            end

            BRICKS_SERVER.Func.ComboRequest( BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "gangInvitePlayerQuery" ), BRICKS_SERVER.Func.L( "none" ), options, function( value, data ) 
                if( options[data] ) then
                    net.Start( "BRS.Net.GangInvite" )
                        net.WriteString( data )
                    net.SendToServer()
                else
                    notification.AddLegacy( BRICKS_SERVER.Func.L( "invalidPlayer" ), 1, 3 )
                end
            end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), true )
        end
    end

    local sortBy = vgui.Create( "bricks_server_combo", topBar )
    sortBy:Dock( RIGHT )
    sortBy:DockMargin( 5, 0, 0, 0 )
    sortBy:SetWide( 150 )
    sortBy:SetValue( BRICKS_SERVER.Func.L( "gangHighestRank" ) )
    local sortChoice = "rank_low_to_high"
    sortBy:AddChoice( BRICKS_SERVER.Func.L( "gangHighestRank" ), "rank_low_to_high" )
    sortBy:AddChoice( BRICKS_SERVER.Func.L( "gangLowestRank" ), "rank_high_to_low" )
    sortBy.OnSelect = function( self2, index, value, data )
        sortChoice = data
        self.RefreshPanel()
    end

    local searchBarBack = vgui.Create( "DPanel", topBar )
    searchBarBack:Dock( FILL )
    local search = Material( "materials/bricks_server/search.png" )
    local Alpha = 0
    local Alpha2 = 20
    local searchBar
    local color1 = BRICKS_SERVER.Func.GetTheme( 2 )
    searchBarBack.Paint = function( self2, w, h )
        draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

        if( searchBar:IsEditing() ) then
            Alpha = math.Clamp( Alpha+5, 0, 100 )
            Alpha2 = math.Clamp( Alpha2+20, 20, 255 )
        else
            Alpha = math.Clamp( Alpha-5, 0, 100 )
            Alpha2 = math.Clamp( Alpha2-20, 20, 255 )
        end
        
        draw.RoundedBox( 5, 0, 0, w, h, Color( color1.r, color1.g, color1.b, Alpha ) )
    
        surface.SetDrawColor( 255, 255, 255, Alpha2 )
        surface.SetMaterial(search)
        local size = 24
        surface.DrawTexturedRect( w-size-(h-size)/2, (h-size)/2, size, size )
    end
    
    searchBar = vgui.Create( "bricks_server_search", searchBarBack )
    searchBar:Dock( FILL )

    local scrollPanel = vgui.Create( "bricks_server_scrollpanel", self )
    scrollPanel:Dock( FILL )
    scrollPanel:DockMargin( 10, 0, 10, 10 )
    scrollPanel.Paint = function( self, w, h ) end 

    local spacing = 5
    local gridWide = self.panelWide-20
    local slotsWide = 3
    local slotWide = (gridWide-((slotsWide-1)*spacing))/slotsWide
    local slotTall = 75

    local grid = vgui.Create( "DIconLayout", scrollPanel )
    grid:Dock( TOP )
    grid:SetTall( slotTall )
    grid:SetSpaceY( spacing )
    grid:SetSpaceX( spacing )

    local ownerMat = Material( "bricks_server/crown.png" )

    function self.RefreshPanel()
        grid:Clear()
        grid.slots = 0

        local showMembers = {}
        for k, v in pairs( gangTable.Members or {} ) do
            if( (searchBar:GetValue() != "" and not string.find( string.lower( v[1] ), string.lower( searchBar:GetValue() ) )) ) then
                continue
            end

            local memberPly = player.GetBySteamID( k )

            local sortValue = v[2]+((not IsValid( memberPly ) and 100) or 0)

            table.insert( showMembers, { sortValue, k } )
        end
        
        if( sortChoice and string.EndsWith( sortChoice, "high_to_low" ) ) then
            table.SortByMember( showMembers, 1, false )
        else
            table.SortByMember( showMembers, 1, true )
        end

        for k, v in pairs( showMembers ) do
            local memberKey, memberTable = v[2], (gangTable.Members or {})[v[2]]

            grid.slots = (grid.slots or 0)+1
            local slots = grid.slots
            local slotsTall = math.ceil( slots/slotsWide )
            grid:SetTall( (slotsTall*slotTall)+((slotsTall-1)*spacing) ) 

            BRICKS_SERVER.Func.GangCreateMemberSlot( grid, slotWide, slotTall, memberKey, memberTable[1], memberTable[2], gangTable )
        end
    end
    self.RefreshPanel()

    searchBar.OnChange = function()
        self.RefreshPanel()
    end
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_gangmenu_members", PANEL, "DPanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_gangmenu_page_version.lua",[=[
local PANEL = {}

function PANEL:Init()
    self.mainPanel = vgui.Create( "DPanel", self )
    self.mainPanel:Dock( FILL )
    self.mainPanel.Paint = function( self2, w, h ) end

    self.pageWide = ScrW()*0.6-BRICKS_SERVER.DEVCONFIG.MainNavWidth

    hook.Add( "BRS.Hooks.RefreshGang", self, function( self, valuesChanged, refreshGang )
        if( IsValid( self ) ) then
            if( not valuesChanged or valuesChanged["Roles"] or valuesChanged["Members"] or valuesChanged["Icon"] or valuesChanged["Owner"] ) then
                self:RefreshGang()
            end
        else
            hook.Remove( "BRS.Hooks.RefreshGang", self )
        end
    end )

    hook.Add( "BRS.Hooks.ConfigReceived", self, function( self, valuesChanged )
        if( IsValid( self ) ) then
            if( not valuesChanged or valuesChanged.GANGS ) then
                self:RefreshGang()
            end
        else
            hook.Remove( "BRS.Hooks.ConfigReceived", self )
        end
    end )
end

function PANEL:RefreshGang()
    if( IsValid( self.sheet ) ) then
        if( IsValid( self.sheet.ActiveButton ) ) then
            self.previousSheet = self.sheet.ActiveButton.label
        end
        self.sheet:Remove()
    end

    self.mainPanel:Clear()

    self.sheet = vgui.Create( "bricks_server_colsheet", self.mainPanel )
    self.sheet:Dock( FILL )
    self.sheet.Navigation:SetWide( BRICKS_SERVER.DEVCONFIG.MainNavWidth )
    self.sheet.Navigation.Paint = function( self2, w, h )
        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3, 125 ) )
        surface.DrawRect( 0, 0, w, h )
	end

    local gangTable = (BRICKS_SERVER_GANGS or {})[LocalPlayer():GetGangID()]

    local height = 55
    local textStartPos = 65

    local levelBarH = 16
    local levelBack = vgui.Create( "DPanel", self.sheet.Navigation )
    levelBack:Dock( TOP )
    levelBack:DockMargin( 10, 10, 10, 25 )
    levelBack:SetTall( levelBarH+20 )
    levelBack.Paint = function( self2, w, h )
        draw.SimpleText( string.upper( BRICKS_SERVER.Func.L( "levelX", (gangTable or {}).Level or 0) ), "BRICKS_SERVER_Font15", 0, h-levelBarH-3, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_BOTTOM )

        local currentXP = math.max( 0, ((gangTable or {}).Experience or 0)-BRICKS_SERVER.Func.GetGangExpToLevel( 0, ((gangTable or {}).Level or 0) ) )
        local goalXP = math.max( 0, BRICKS_SERVER.Func.GetGangExpToLevel( ((gangTable or {}).Level or 0), ((gangTable or {}).Level or 0)+1 ) )

        draw.SimpleText( string.Comma( math.floor( currentXP ) ) .. "/" .. string.Comma( math.floor( goalXP ) ) .. "XP", "BRICKS_SERVER_Font15", w, h-levelBarH-3, Color( BRICKS_SERVER.Func.GetTheme( 6 ).r, BRICKS_SERVER.Func.GetTheme( 6 ).g, BRICKS_SERVER.Func.GetTheme( 6 ).b, 75 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM )

        draw.RoundedBox( levelBarH/2, 0, h-levelBarH, w, levelBarH, BRICKS_SERVER.Func.GetTheme( 1 ) )
        draw.RoundedBox( levelBarH/2, 0, h-levelBarH, math.Clamp( w*(currentXP/goalXP), 0, w ), levelBarH, BRICKS_SERVER.Func.GetTheme( 5 ) )
    end

    if( not gangTable ) then
        local inboxButton = vgui.Create( "DButton", self.sheet.Navigation )
        inboxButton:SetSize( 36, 36 )
        inboxButton:SetPos( self.sheet.Navigation:GetWide()-10-inboxButton:GetWide(), 10 )
        inboxButton:SetText( "" )
        local Alpha = 0
        local inboxMat = Material( "bricks_server/invite.png" )
        inboxButton.Paint = function( self2, w, h )
            if( self2:IsDown() ) then
                Alpha = 0
            elseif( self2:IsHovered() ) then
                Alpha = math.Clamp( Alpha+5, 0, 75 )
            else
                Alpha = math.Clamp( Alpha-5, 0, 75 )
            end
        
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
            surface.SetAlphaMultiplier( Alpha/255 )
            draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
            surface.SetAlphaMultiplier( 1 )
        
            surface.SetDrawColor( 255, 255, 255, 20+(235*(Alpha/75)) )
            surface.SetMaterial( inboxMat )
            local iconSize = 24
            surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
        end

        BRICKS_SERVER.Func.GangCreateInbox( self, inboxButton, true, inboxButton:GetTall()+5, inboxButton:GetPos() )
    end

    local pages = {}
    if( gangTable ) then
        table.insert( pages, { BRICKS_SERVER.Func.L( "gangDashboard" ), "bricks_server_gangmenu_dashboard", "dashboard.png" } )
        table.insert( pages, { BRICKS_SERVER.Func.L( "gangMembers" ), "bricks_server_gangmenu_members", "gangs_24.png" } )

        if( LocalPlayer():GangHasPermission( "ViewItem" ) and BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "storage" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangStorage" ), "bricks_server_gangmenu_storage", "crate_24.png" } )
        end

        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "achievements" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangAchievements" ), "bricks_server_gangmenu_achievements", "gang_achievements.png" } )
        end

        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "associations" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangAssociations" ), "bricks_server_gangmenu_associations", "gang_relation.png" } )
        end

        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "leaderboards" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangLeaderboards" ), "bricks_server_gangmenu_leaderboards", "gang_leaderboard.png" } )
        end

        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "territories" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangTerritories" ), "bricks_server_gangmenu_territories", "gang_territory.png" } )
        end

        if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "printers" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangPrinters" ), "bricks_server_gangmenu_printers", "gang_printers.png" } )
        end

        if( LocalPlayer():GangHasPermission( "EditSettings" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "settings" ), "bricks_server_gangmenu_settings", "settings_24.png" } )
        end

        if( LocalPlayer():GangHasPermission( "EditRoles" ) ) then
            table.insert( pages, { BRICKS_SERVER.Func.L( "gangRanks" ), "bricks_server_gangmenu_roles", "gang_ranks.png" } )
        end
    else
        table.insert( pages, { BRICKS_SERVER.Func.L( "gangCreate" ), "bricks_server_gangmenu_create", "gang_new.png" } )
    end

    if( BRICKS_SERVER.Func.HasAdminAccess( LocalPlayer() ) ) then
        table.insert( pages, { BRICKS_SERVER.Func.L( "admin" ), "bricks_server_gangmenu_admin", "admin_24.png", BRICKS_SERVER.Func.GetTheme( 4 ), BRICKS_SERVER.Func.GetTheme( 5 ) } )
    end

    for k, v in pairs( pages ) do
        local page = vgui.Create( v[2], self.sheet )
        page:Dock( FILL )
        page.panelWide, page.panelHeight = self.pageWide, ScrH()*0.65-40
        page.Paint = function( self, w, h ) end 

        if( page.FillPanel ) then
            self.sheet:AddSheet( v[1], page, function()
                page:FillPanel( gangTable ) 
            end, v[3], v[4], v[5] )
        else
            self.sheet:AddSheet( v[1], page, false, v[3], v[4], v[5] )
        end
    end

    if( self.previousSheet ) then
        self.sheet:SetActiveSheet( self.previousSheet )
    end
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_gangmenu_page_version", PANEL, "DPanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_gangmenu_roles.lua",[=[
local PANEL = {}

function PANEL:Init()

end

function PANEL:CreatePopup( text )
    if( IsValid( self.popup ) ) then return end

    local margin = 25

    self.popup = vgui.Create( "DPanel", self )
    self.popup:SetSize( self.panelWide-(2*margin), 50 )
    self.popup:SetPos( margin, ScrH()*0.65-40 )
    self.popup:MoveTo( margin, ScrH()*0.65-40-margin-self.popup:GetTall(), 0.2 )
    local yBound = (ScrH()/2)-(ScrH()*0.65/2)
    self.popup.Paint = function( self2, w, h )
        local x, y = self2:LocalToScreen( 0, 0 )

        BRICKS_SERVER.BSHADOWS.BeginShadow( 0, yBound, ScrW(), yBound+(ScrH()*0.65) )
        draw.RoundedBox( 5, x, y, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )			
        BRICKS_SERVER.BSHADOWS.EndShadow( 1, 2, 2, 255, 0, 0, false )
    
        draw.SimpleText( text, "BRICKS_SERVER_Font23", 15, h/2-2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
    end

    return self.popup
end

function PANEL:SettingChanged()
    if( not self.roleChanged ) then
        self.roleChanged = true
        local popup = self:CreatePopup( BRICKS_SERVER.Func.L( "gangUnsavedChanges" ) )

        if( IsValid( popup ) ) then
            surface.SetFont( "BRICKS_SERVER_Font23" )
            local textX, textY = surface.GetTextSize( BRICKS_SERVER.Func.L( "gangSaveChanges" ) )

            local margin = 8

            local saveChanges = vgui.Create( "DButton", popup )
            saveChanges:Dock( RIGHT )
            saveChanges:DockMargin( 0, margin, margin, margin )
            saveChanges:SetWide( textX+10 )
            saveChanges:SetText( "" )
            local alpha = 0
            saveChanges.Paint = function( self2, w, h )
                if( self2:IsDown() ) then
                    alpha = 0
                elseif( self2:IsHovered() ) then
                    alpha = math.Clamp( alpha+10, 0, 255 )
                else
                    alpha = math.Clamp( alpha-10, 0, 255 )
                end

                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.Green )

                surface.SetAlphaMultiplier( alpha/255 )
                    draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen )		
                surface.SetAlphaMultiplier( 1 )
            
                draw.SimpleText( BRICKS_SERVER.Func.L( "gangSaveChanges" ), "BRICKS_SERVER_Font20", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end
            saveChanges.DoClick = function()
                local rolesData = util.Compress( util.TableToJSON( self.rolesTableCopy ) )
                net.Start( "BRS.Net.SaveGangRoles" )
                    net.WriteData( rolesData, string.len( rolesData ) )
                net.SendToServer()
            end

            surface.SetFont( "BRICKS_SERVER_Font23" )
            local text2X, text2Y = surface.GetTextSize( BRICKS_SERVER.Func.L( "gangReset" ) )

            local resetChanges = vgui.Create( "DButton", popup )
            resetChanges:Dock( RIGHT )
            resetChanges:DockMargin( margin, 10, margin, margin )
            resetChanges:SetWide( text2X+10 )
            resetChanges:SetText( "" )
            local alpha = 0
            local whiteColor = BRICKS_SERVER.Func.GetTheme( 6 )
            resetChanges.Paint = function( self2, w, h )
                if( self2:IsDown() ) then
                    alpha = 0
                elseif( self2:IsHovered() ) then
                    alpha = math.Clamp( alpha+10, 0, 255 )
                else
                    alpha = math.Clamp( alpha-10, 0, 255 )
                end

                surface.SetAlphaMultiplier( alpha/255 )
                    draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )		
                surface.SetAlphaMultiplier( 1 )
            
                draw.SimpleText( BRICKS_SERVER.Func.L( "gangReset" ), "BRICKS_SERVER_Font20", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end
            resetChanges.DoClick = function()
                popup:MoveTo( 25, ScrH()*0.65-40, 0.2, 0, -1, function()
                    if( IsValid( popup ) ) then
                        popup:Remove()
                    end
                end )

                self.roleChanged = false
                self.rolesTableCopy = table.Copy( ((BRICKS_SERVER_GANGS or {})[LocalPlayer():GetGangID()] or {}).Roles or {} )

                self.RefreshPanel()
            end
        end
    end
end

function PANEL:FillPanel()
    self:Clear()

    self.sheet = vgui.Create( "bricks_server_colsheet_ranks", self )
    self.sheet:Dock( FILL )
    self.sheet:DockMargin( 10, 10, 10, 10 )

    self.roleChanged = false
    self.rolesTableCopy = table.Copy( ((BRICKS_SERVER_GANGS or {})[LocalPlayer():GetGangID()] or {}).Roles or {} )

    function self.RefreshPanel()
        if( IsValid( self.sheet.ActiveButton ) ) then
            self.previousSheet = self.sheet.ActiveButton.label
        end

        self.sheet:ClearSheets()

        local addNewRole = vgui.Create( "DPanel", self.sheet.Navigation )
        addNewRole:Dock( TOP )
        addNewRole:DockMargin( 0, 0, 0, 0 )
        addNewRole:SetTall( 35 )
        addNewRole.Paint = function( self2, w, h )
            draw.SimpleText( BRICKS_SERVER.Func.L( "gangRanksUpper" ), "BRICKS_SERVER_Font17", 10, h/2, BRICKS_SERVER.Func.GetTheme( 5 ), 0, TEXT_ALIGN_CENTER )
        end

        local addNewRoleButton = vgui.Create( "DButton", addNewRole )
        addNewRoleButton:Dock( RIGHT )
        addNewRoleButton:DockMargin( 0, 0, 0, 0 )
        addNewRoleButton:SetWide( addNewRole:GetTall() )
        addNewRoleButton:SetText( "" )
        local addMat = Material( "bricks_server/add_circle.png" )
        addNewRoleButton.Paint = function( self2, w, h )
            if( self2:IsHovered() ) then
                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 4 ) )
            else
                surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 5 ) )
            end
			surface.SetMaterial( addMat )
			local iconSize = 16
			surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
        end
        addNewRoleButton.DoClick = function()
            if( table.Count( self.rolesTableCopy ) >= BRICKS_SERVER.DEVCONFIG.GangRankLimit ) then
                notification.AddLegacy( BRICKS_SERVER.Func.L( "gangRankLimit", BRICKS_SERVER.DEVCONFIG.GangRankLimit ), 1, 5 )
                return
            end

            if( not self.roleChanged ) then
                self:SettingChanged()
            end

            table.insert( self.rolesTableCopy, { BRICKS_SERVER.Func.L( "gangNewRank" ), Color( 189, 195, 199 ), {} } )

            self.RefreshPanel()
        end

        local draggingButton, dragTarget

        local dropSections, buttons = {}, {}
        local function addDropSection( topMargin, belowRank )
            local dropSection = vgui.Create( "DPanel", self.sheet.Navigation )
            dropSection:Dock( TOP )
            dropSection:DockMargin( 5, (topMargin or 0), 5, 0 )
            dropSection:SetTall( 0 )
            dropSection.belowRank = belowRank
            dropSection.Paint = function( self2, w, h )
                draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
            end
            dropSection.Think = function( self2 )
                if( self2:GetTall() != 0 ) then
                    if( not IsValid( draggingButton ) or dragTarget != self2 ) then
                        self2:SetTall( 0 )
                    else
                        local aboveButton, belowButton = buttons[belowRank], buttons[belowRank+1]

                        local aboveHovered = false
                        if( IsValid( aboveButton ) and aboveButton:IsHovered() ) then
                            aboveHovered = true
                        end

                        local belowHovered = false
                        if( IsValid( belowButton ) and belowButton:IsHovered() ) then
                            belowHovered = true
                        end

                        if( not self2:IsHovered() and not aboveHovered and not belowHovered ) then
                            self2:SetTall( 0 )
                        end
                    end
                end
            end

            table.insert( dropSections, belowRank, dropSection )
        end

        addDropSection( 5, 0 )

        for k, v in ipairs( self.rolesTableCopy ) do
            local rolePanel = vgui.Create( "bricks_server_scrollpanel", self.sheet )
            rolePanel:Dock( FILL )
            rolePanel:DockMargin( 5, 0, 0, 0 )
            rolePanel.Paint = function( self2, w, h ) end
            rolePanel.AddHeader = function( text )
                local roleHeader = vgui.Create( "DPanel", rolePanel )
                roleHeader:Dock( TOP )
                roleHeader:DockMargin( 0, 0, 0, 5 )
                roleHeader:DockPadding( 10, 25, 10, 0 )
                roleHeader:SetTall( 25 )
                roleHeader.Paint = function( self2, w, h )
                    draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )

                    draw.SimpleText( string.upper( text ), "BRICKS_SERVER_Font17", 10, 5, BRICKS_SERVER.Func.GetTheme( 5 ), 0, 0 )
                end

                return roleHeader
            end

            local roleNameBack = rolePanel.AddHeader( BRICKS_SERVER.Func.L( "gangRankName" ) )

            local roleName = vgui.Create( "bricks_server_textentry", roleNameBack )
            roleName:Dock( TOP )
            roleName:DockMargin( 0, 0, 0, 0 )
            roleName:SetTall( 40 )
            roleName:SetValue( v[1] )
            roleName.backColor = BRICKS_SERVER.Func.GetTheme( 2 )
            roleName.OnChange = function()
                if( not self.roleChanged ) then
                    self:SettingChanged()
                end

                self.rolesTableCopy[k][1] = roleName:GetValue()
            end

            roleNameBack:SetTall( roleNameBack:GetTall()+50 )

            local roleColorBack = rolePanel.AddHeader( BRICKS_SERVER.Func.L( "gangRankColor" ) )

            local roleColor = vgui.Create( "DColorMixer", roleColorBack )
            roleColor:Dock( TOP )
            roleColor:DockMargin( 0, 0, 0, 0 )
            roleColor:SetTall( 100 )
            roleColor:SetPalette( false )
            roleColor:SetAlphaBar( false) 
            roleColor:SetWangs( true )
            roleColor:SetColor( v[2] )
            roleColor.ValueChanged = function()
                if( not self.roleChanged ) then
                    self:SettingChanged()
                end

                self.rolesTableCopy[k][2] = roleColor:GetColor()
            end

            roleColorBack:SetTall( roleColorBack:GetTall()+110 )

            local permissions = {}
            for key, val in pairs( BRICKS_SERVER.DEVCONFIG.GangPermissions ) do
                if( not permissions[val[2]] ) then
                    permissions[val[2]] = {}
                end

                permissions[val[2]][key] = val
            end


            for key, val in pairs( permissions ) do
                local rolePermHeaderBack = rolePanel.AddHeader( key .. " Permissions" )
                rolePermHeaderBack:SetTall( rolePermHeaderBack:GetTall()+5 )

                for key2, val2 in pairs( val ) do
                    local rolePermBack = vgui.Create( "DPanel", rolePermHeaderBack )
                    rolePermBack:Dock( TOP )
                    rolePermBack:DockMargin( 0, 0, 0, 5 )
                    rolePermBack:SetTall( 25 )
                    rolePermBack.Paint = function( self2, w, h )
                        draw.SimpleText( val2[1], "BRICKS_SERVER_Font20", 0, h/2, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
                    end

                    local rolePermToggle = vgui.Create( "bricks_server_dcheckbox", rolePermBack )
                    rolePermToggle:Dock( RIGHT )
                    rolePermToggle:DockMargin( 0, (rolePermBack:GetTall()-20)/2, 0, (rolePermBack:GetTall()-20)/2 )
                    rolePermToggle:SetWide( 50 )
                    rolePermToggle:SetValue( v[3][key2] or false )
                    rolePermToggle:SetTitle( "" )
                    rolePermToggle.backgroundCol = BRICKS_SERVER.Func.GetTheme( 2 )
                    rolePermToggle.OnChange = function( value )
                        if( not self.roleChanged ) then
                            self:SettingChanged()
                        end
        
                        self.rolesTableCopy[k][3][key2] = value
                    end

                    rolePermHeaderBack:SetTall( rolePermHeaderBack:GetTall()+30 )
                end
            end

            local actionsBack = vgui.Create( "DPanel", rolePanel )
            actionsBack:Dock( TOP )
            actionsBack:DockMargin( 0, 0, 0, 5 )
            actionsBack:SetTall( 35 )
            actionsBack.Paint = function( self2, w, h ) end

            local actions = {
                [1] = {
                    Name = BRICKS_SERVER.Func.L( "gangClearPerms" ),
                    Color = Color( 127, 140, 141 ),
                    Func = function()
                        if( not self.roleChanged ) then
                            self:SettingChanged()
                        end
        
                        self.rolesTableCopy[k][3] = {}

                        self.RefreshPanel()
                    end
                },
                [2] = {
                    Name = BRICKS_SERVER.Func.L( "gangDeleteRank" ),
                    Color = Color( 231, 76, 60 ),
                    Func = function()
                        BRICKS_SERVER.Func.Query( BRICKS_SERVER.Func.L( "gangDeleteRankQuery" ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ), BRICKS_SERVER.Func.L( "cancel" ), function() 
                            if( table.Count( self.rolesTableCopy ) <= 1 ) then
                                notification.AddLegacy( BRICKS_SERVER.Func.L( "gangRankLowLimit" ), 1, 5 )
                                return
                            end

                            if( not self.roleChanged ) then
                                self:SettingChanged()
                            end
                
                            table.remove( self.rolesTableCopy, k )
                
                            self.RefreshPanel()
                        end )
                    end
                }
            }

            for k, v in ipairs( actions ) do
                surface.SetFont( "BRICKS_SERVER_Font20" )
                local textX, textY = surface.GetTextSize( v.Name )

                local actionButton = vgui.Create( "DButton", actionsBack )
                actionButton:Dock( LEFT )
                actionButton:DockMargin( 0, 0, 5, 0 )
                actionButton:SetText( "" )
                actionButton:SetWide( textX+20 )
                local changeAlpha = 0
                actionButton.Paint = function( self2, w, h )
                    local backColor = v.Color
            
                    if( self2:IsDown() or self2.m_bSelected ) then
                        changeAlpha = math.Clamp( changeAlpha+10, 5, 50 )
                    elseif( self2:IsHovered() ) then
                        changeAlpha = math.Clamp( changeAlpha+10, 5, 25 )
                    else
                        changeAlpha = math.Clamp( changeAlpha-10, 5, 50 )
                    end
            
                    surface.SetAlphaMultiplier( changeAlpha/255 )
                    draw.RoundedBox( 5, 0, 0, w, h, backColor or BRICKS_SERVER.Func.GetTheme( 4 ) )
                    surface.SetAlphaMultiplier( 1 )
            
                    draw.SimpleText( v.Name, "BRICKS_SERVER_Font20", 10, h/2, (backColor or BRICKS_SERVER.Func.GetTheme( 5 )), 0, TEXT_ALIGN_CENTER )
                end
                actionButton.DoClick = v.Func
            end

            local rankSheet = self.sheet:AddSheet( function() return self.rolesTableCopy[k][1] end, rolePanel, function() return self.rolesTableCopy[k][2] end )

            rankSheet.Button.rankID = k
            rankSheet.Button:Droppable( "droppableRank" )
            rankSheet.Button.Think = function( self2 ) 
                if( self2:IsDragging() ) then
                    if( draggingButton != self2 ) then
                        draggingButton = self2
                    end
                elseif( IsValid( draggingButton ) ) then
                    if( draggingButton == self2 ) then
                        draggingButton = nil
                    end

                    if( self2:IsHovered() ) then
                        local targetPanel

                        local w, h = 190, self2:GetTall()
                        local cursorX, cursorY = input.GetCursorPos()
                        local toScreenX, toScreenY = self2:LocalToScreen( 0, 0 )

                        local withinXBounds = false
                        if( cursorX > toScreenX and cursorX < toScreenX+w ) then
                            withinXBounds = true
                        end

                        if( withinXBounds ) then
                            if( cursorY > toScreenY and cursorY < toScreenY+(h/2) ) then
                                if( dropSections[k-1] and IsValid( dropSections[k-1] ) ) then
                                    targetPanel = dropSections[k-1]
                                end
                            elseif( cursorY > toScreenY+(h/2) and cursorY < toScreenY+h ) then
                                if( dropSections[k] and IsValid( dropSections[k] ) ) then
                                    targetPanel = dropSections[k]
                                end
                            end
                            
                            if( IsValid( targetPanel ) and IsValid( draggingButton ) and targetPanel:GetTall() == 0 and targetPanel.belowRank != draggingButton.rankID-1 and targetPanel.belowRank != draggingButton.rankID ) then
                                dragTarget = targetPanel
                                targetPanel:SetTall( 30 )
                            end
                        end
                    end
                end
            end
            rankSheet.Button.OnStopDragging = function( self2 )
                if( not IsValid( dragTarget ) ) then return end

                local dropPanelRank = self2.rankID
                local receiverRank = dragTarget.belowRank

                if( dropPanelRank == receiverRank ) then return end

                local newRankPos
                if( dropPanelRank != 1 and receiverRank == 0 ) then
                    newRankPos = 1
                elseif( receiverRank == #self.rolesTableCopy ) then
                    newRankPos = #self.rolesTableCopy
                elseif( receiverRank != 0 ) then
                    newRankPos = receiverRank+1
                end

                if( newRankPos ) then
                    local rankTable = table.Copy( self.rolesTableCopy[dropPanelRank] )

                    table.remove( self.rolesTableCopy, dropPanelRank )
                    table.insert( self.rolesTableCopy, newRankPos, rankTable )

                    if( not self.roleChanged ) then
                        self:SettingChanged()
                    end
        
                    self.RefreshPanel()
                end
            end

            table.insert( buttons, k, rankSheet.Button )

            addDropSection( 0, k )
        end

        if( self.previousSheet ) then
            self.sheet:SetActiveSheet( self.previousSheet )
        end
    end
    self.RefreshPanel()
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_gangmenu_roles", PANEL, "DPanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_gangmenu_settings.lua",[=[
local PANEL = {}

function PANEL:Init()
    self.animMultiplier = 0
    self.leftBorderW = BRICKS_SERVER.Func.ScreenScale( 6 )

    local margin50 = BRICKS_SERVER.Func.ScreenScale( 50 )

    self.scrollPanel = vgui.Create( "bricks_server_scrollpanel", self )
    self.scrollPanel:Dock( FILL )
    self.scrollPanel:DockMargin( margin50, margin50, margin50, margin50 )
end

function PANEL:FillPanel( gangTable )
    self.gangTable = table.Copy( gangTable )
    self:Refresh()

    hook.Add( "BRS.Hooks.RefreshGang", self, function( self, valuesChanged )
        if( not valuesChanged or not (valuesChanged["Name"] or valuesChanged["Icon"]) ) then return end

        self.gangTable = table.Copy( (BRICKS_SERVER_GANGS or {})[LocalPlayer():GetGangID()] or {} )

        self:Refresh()
    end )
end

function PANEL:CreateSettingPanel( parent, h, text, subText )
    local rounding = BRICKS_SERVER.Func.ScreenScale( 10 )
    local margin10 = BRICKS_SERVER.Func.ScreenScale( 10 )
    local margin25 = BRICKS_SERVER.Func.ScreenScale( 25 )

    local errorIconMat = Material( "bricks_server/step_error.png", "noclamp smooth" )
    local completedIconMat = Material( "bricks_server/step_completed.png", "noclamp smooth" )
    local iconSize = BRICKS_SERVER.Func.ScreenScale( 24 )

    surface.SetFont( "BRICKS_SERVER_Font22B" )
    local textW, textH = surface.GetTextSize( string.upper( text ) )

    surface.SetFont( "BRICKS_SERVER_Font20B" )
    local subTextW, subTextH = surface.GetTextSize( subText )

    local settingPanel = vgui.Create( "DPanel", parent )
    settingPanel:Dock( TOP )
    settingPanel:SetTall( h )
    settingPanel:DockMargin( 0, 0, 0, margin25 )
    settingPanel.leftW = BRICKS_SERVER.Func.ScreenScale( 50 )
    settingPanel.Paint = function( self2, w, h )
        draw.RoundedBox( rounding, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
        draw.RoundedBox( rounding, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2, 200 ) )

        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 3, 100 ) )
        surface.DrawRect( self.leftBorderW, 0, self2.leftW, h )

        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 10 ) )
        surface.SetMaterial( self2.completed and completedIconMat or errorIconMat )
        surface.DrawTexturedRect( self.leftBorderW+self2.leftW/2-iconSize/2, h/2-iconSize/2, iconSize, iconSize )

        BRICKS_SERVER.Func.DrawPartialRoundedBox( rounding, 0, 0, 6, h, self2.completed and BRICKS_SERVER.DEVCONFIG.BaseThemes.Green or BRICKS_SERVER.DEVCONFIG.BaseThemes.Red, 2*self.leftBorderW, h )
    
        local leftMargin = self.leftBorderW+self2.leftW+margin25
        draw.SimpleText( string.upper( text ), "BRICKS_SERVER_Font22B", leftMargin, margin25, BRICKS_SERVER.Func.GetTheme( 5 ) )
        draw.SimpleText( subText, "BRICKS_SERVER_Font20B", leftMargin, margin25+textH, BRICKS_SERVER.Func.GetTheme( 6, 50 ) )
    end
    settingPanel.requirementEntries = {}
    settingPanel.AddRequirement = function( self2, requirementText, hasPassed, infoFunc )
        surface.SetFont( "BRS.Font.Bold20" )
        requirementText = string.upper( requirementText )

        local tickIconMat = Material( "bricks_server/accept_16.png" )
        local crossIconMat = Material( "bricks_server/decline_16.png" )
        local iconSize = BRICKS_SERVER.Func.ScreenScale( 16 )
    
        local requirementEntry = vgui.Create( "DPanel", self2.requirementsPanel )
        requirementEntry:Dock( LEFT )
        requirementEntry:SetWide( self2.requirementsPanel:GetTall()+surface.GetTextSize( requirementText )+margin10+(infoFunc and self2.requirementsPanel:GetTall() or 0) )
        requirementEntry:DockMargin( 0, 0, margin10, 0 )
        requirementEntry.hasPassed = hasPassed()
        requirementEntry.Paint = function( self2, w, h )
            local highlightColor = self2.hasPassed and BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkGreen or BRICKS_SERVER.DEVCONFIG.BaseThemes.DarkRed

            draw.RoundedBox( 5, 0, 0, w, h, Color( highlightColor.r, highlightColor.g, highlightColor.b, 25 ) )

            surface.SetDrawColor( highlightColor )
            surface.SetMaterial( self2.hasPassed and tickIconMat or crossIconMat )
            surface.DrawTexturedRect( h/2-iconSize/2, h/2-iconSize/2, iconSize, iconSize )

            draw.SimpleText( requirementText, "BRS.Font.Bold20", w-margin10-(infoFunc and h or 0), h/2-1, highlightColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
        end

        if( infoFunc ) then
            local infoButton = vgui.Create( "DButton", requirementEntry )
            infoButton:Dock( RIGHT )
            infoButton:SetWide( self2.requirementsPanel:GetTall() )
            infoButton:SetText( "" )
            infoButton.Paint = function( self2, w, h )
                draw.RoundedBoxEx( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 6, 5+(self2:IsHovered() and 5 or 0) ), false, true, false, true )
        
                draw.SimpleText( "!", "BRICKS_SERVER_Font30B", w/2, h/2, BRICKS_SERVER.Func.GetTheme( 6, 50 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end
            infoButton.DoClick = infoFunc
        end

        local reqWide = self2.requirementsPanel:GetWide()
        self2.requirementsPanel:SetWide( reqWide+(reqWide != 0 and margin10 or 0)+requirementEntry:GetWide() )

        table.insert( self2.requirementEntries, { requirementEntry, hasPassed } )
    end
    settingPanel.UpdateCompletion = function( self2 )
        local requirementsCompleted = true
        for k, v in ipairs( self2.requirementEntries ) do
            local passed = v[2]()
            v[1].hasPassed = passed

            if( passed ) then continue end
            requirementsCompleted = false
        end

        self2.completed = self2.isCompletedFunc( requirementsCompleted )
    end

    settingPanel.requirementsPanel = vgui.Create( "Panel", settingPanel )
    settingPanel.requirementsPanel:SetTall( BRICKS_SERVER.Func.ScreenScale( 30 ) )
    settingPanel.requirementsPanel:SetPos( self.leftBorderW+settingPanel.leftW+margin25+subTextW+margin25, margin25+(textH+subTextH)/2-settingPanel.requirementsPanel:GetTall()/2 )

    table.insert( self.settingPanels, settingPanel )
    return settingPanel
end

function PANEL:Refresh()
    self.settingsTable = {
        name = self.gangTable.Name,
        icon = self.gangTable.Icon,
        colour = self.gangTable.Colour
    }

    self.settingPanels = {}
    self.settingsChanged = false

    self.scrollPanel:Clear()

    local rounding = BRICKS_SERVER.Func.ScreenScale( 10 )
    local margin5 = BRICKS_SERVER.Func.ScreenScale( 5 )
    local margin10 = BRICKS_SERVER.Func.ScreenScale( 10 )
    local margin25 = BRICKS_SERVER.Func.ScreenScale( 25 )
    local margin50 = BRICKS_SERVER.Func.ScreenScale( 50 )

    -- First Step
    local firstPanel = self:CreateSettingPanel( self.scrollPanel, BRICKS_SERVER.Func.ScreenScale( 150 ), "Nom de la famille", "Un nom cool pour une nouvelle famille" )

    local gangNameEntry = vgui.Create( "bricks_server_textentry", firstPanel )
    gangNameEntry:SetSize( (self.panelWide-2*margin50)*0.3, BRICKS_SERVER.Func.ScreenScale( 40 ) )
    gangNameEntry:SetPos( self.leftBorderW+firstPanel.leftW+margin25, firstPanel:GetTall()-margin25-gangNameEntry:GetTall() )
    gangNameEntry:SetFont( "BRICKS_SERVER_Font22" )
    gangNameEntry.backColor = BRICKS_SERVER.Func.GetTheme( 0, 100 )
    gangNameEntry:SetValue( self.settingsTable.name )
    gangNameEntry.OnChange = function()
        self.settingsTable.name = string.Trim( gangNameEntry:GetValue() )
        firstPanel:UpdateCompletion()
        self:SettingChanged()
    end

    firstPanel:AddRequirement( "+" .. BRICKS_SERVER.DEVCONFIG.GangNameCharMin .. " Length", function() 
        return string.len( self.settingsTable.name ) >= BRICKS_SERVER.DEVCONFIG.GangNameCharMin
    end )

    firstPanel:AddRequirement( "< " .. BRICKS_SERVER.DEVCONFIG.GangNameCharMax .. " Length", function() 
        return string.len( self.settingsTable.name ) <= BRICKS_SERVER.DEVCONFIG.GangNameCharMax
    end )

    firstPanel:AddRequirement( "Only Letters/Numbers", function() 
        return not string.match( string.Replace( self.settingsTable.name, " ", "" ), "[%W]" )
    end )

    firstPanel.isCompletedFunc = function( requirementsPassed )
        return requirementsPassed
    end

    firstPanel:UpdateCompletion()

    -- Third Step
    -- local thirdPanel = self:CreateSettingPanel( self.scrollPanel, BRICKS_SERVER.Func.ScreenScale( 160 ), "Couleur de la famille", "Une couleur superbe qui sera affiché dans les meilleurs endroits" )

    -- thirdPanel.bottom = vgui.Create( "Panel", thirdPanel )
    -- thirdPanel.bottom:Dock( BOTTOM )
    -- thirdPanel.bottom:SetTall( BRICKS_SERVER.Func.ScreenScale( 50 ) )
    -- thirdPanel.bottom:DockMargin( self.leftBorderW+thirdPanel.leftW+margin25, 0, margin25, margin25 )

    -- local colourOptions = { 
    --     Color( 244, 67, 54 ),
    --     Color( 233, 30, 99 ),
    --     Color( 156, 39, 176 ),
    --     Color( 103, 58, 183 ),
    --     Color( 63, 81, 181 ),
    --     Color( 33, 150, 243 ),
    --     Color( 3, 169, 244 ),
    --     Color( 0, 188, 212 ),
    --     Color( 0, 150, 136 ),
    --     Color( 76, 175, 80 ),
    --     Color( 139, 195, 74 ),
    --     Color( 205, 220, 57 ),
    --     Color( 255, 235, 59 ),
    --     Color( 255, 193, 7 ),
    --     Color( 255, 152, 0 ),
    --     Color( 255, 87, 34 )
    -- }

    -- local colourEntrySize = math.floor( (thirdPanel.bottom:GetTall()-margin5)/2 )

    -- local colourGrid = vgui.Create( "DIconLayout", thirdPanel.bottom )
    -- colourGrid:Dock( LEFT )
    -- colourGrid:SetWide( (math.ceil( #colourOptions/2 )*(colourEntrySize+margin5))-margin5 )
    -- colourGrid:SetSpaceX( margin5 )
    -- colourGrid:SetSpaceY( margin5 )
    
    -- local whiteColour = BRICKS_SERVER.DEVCONFIG.BaseThemes.White
    -- local circleBorder = BRICKS_SERVER.Func.ScreenScale( 2 )
    -- for k, v in ipairs( colourOptions ) do
    --     local colourEntry = vgui.Create( "DButton", colourGrid )
    --     colourEntry:SetSize( colourEntrySize, colourEntrySize )
    --     colourEntry:SetText( "" )
    --     colourEntry.Paint = function( self2, w, h )
    --         self2.hoverAlpha = math.Clamp( (self2.hoverAlpha or 0)+(self2:IsHovered() and 5 or -5), 0, 100 )

    --         local isSelected = v == self.settingsTable.colour
    --         if( isSelected or self2.hoverAlpha != 0 ) then
    --             local oldClipping = DisableClipping( true )
    --             surface.SetAlphaMultiplier( isSelected and 1 or self2.hoverAlpha/255 )
    --             BRICKS_SERVER.Func.DrawCircle( w/2, h/2, w/2+circleBorder, whiteColour )
    --             surface.SetAlphaMultiplier( 1 )
    --             DisableClipping( oldClipping )
    --         end

    --         BRICKS_SERVER.Func.DrawCircle( w/2, h/2, w/2, v )
    --     end
    --     colourEntry.DoClick = function()
    --         if( self.settingsTable.colour == v ) then
    --             self.settingsTable.colour = nil
    --         else
    --             self.settingsTable.colour = v
    --         end

    --         thirdPanel:UpdateCompletion()
    --         self:SettingChanged()
    --     end
    -- end

    -- thirdPanel.isCompletedFunc = function( requirementsPassed )
    --     return self.settingsTable.colour != nil
    -- end

    -- thirdPanel:UpdateCompletion()
end

function PANEL:SettingChanged()
    if( self.settingsChanged ) then
        local shouldRemove = true
        if( self.settingsTable.name != self.gangTable.Name ) then
            shouldRemove = false
        elseif( self.settingsTable.icon != self.gangTable.Icon ) then
            shouldRemove = false
        end

        if( shouldRemove and IsValid( self.popup ) ) then
            self.settingsChanged = false
            self.popup:Close()
        end

        return 
    end

    self.settingsChanged = true

    if( IsValid( self.popup ) ) then return end

    local margin25 = BRICKS_SERVER.Func.ScreenScale( 25 )

    local warningIconMat = Material( "bricks_server/gang_warning.png", "noclamp smooth" )
    local warningIconSize = BRICKS_SERVER.Func.ScreenScale( 64 )

    local popup = vgui.Create( "DPanel", self )
    popup:SetSize( self.panelWide-(2*margin25), BRICKS_SERVER.Func.ScreenScale( 100 ) )
    popup:SetPos( margin25, ScrH()*0.65-40 )
    popup:MoveTo( margin25, ScrH()*0.65-40-margin25-popup:GetTall(), 0.2 )
    local yBound = (ScrH()/2)-(ScrH()*0.65/2)
    popup.Paint = function( self2, w, h )
        local x, y = self2:LocalToScreen( 0, 0 )

        BRICKS_SERVER.BSHADOWS.BeginShadow( 0, yBound, ScrW(), yBound+(ScrH()*0.65) )
        draw.RoundedBox( 8, x, y, w, h, BRICKS_SERVER.Func.GetTheme( 1 ) )
        BRICKS_SERVER.BSHADOWS.EndShadow( 1, 1, 1, 255, 0, 0, false )

        draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, 50 ) )
    
        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 15 ) )
        surface.SetMaterial( warningIconMat )
        surface.DrawTexturedRect( self.leftBorderW+h/2-warningIconSize/2, h/2-warningIconSize/2, warningIconSize, warningIconSize )

        draw.SimpleText( "WARNING", "BRICKS_SERVER_Font30B", h, h/2+BRICKS_SERVER.Func.ScreenScale( 2 ), BRICKS_SERVER.Func.GetTheme( 5 ), 0, TEXT_ALIGN_BOTTOM )
        draw.SimpleText( BRICKS_SERVER.Func.L( "gangUnsavedChanges" ), "BRICKS_SERVER_Font21", h, h/2-BRICKS_SERVER.Func.ScreenScale( 2 ), BRICKS_SERVER.Func.GetTheme( 6, 100 ), 0, 0 )
    end
    popup.Close = function( self2 )
        self2:MoveTo( margin25, ScrH()*0.65-40, 0.2, 0, -1, function()
            self2:Remove()
        end )
    end

    self.popup = popup

    local gradient = vgui.Create( "bricks_server_gradientanim", popup )
    gradient:SetPos( 0, 0 )
    gradient:SetSize( self.leftBorderW, popup:GetTall() )
    gradient:SetDirection( 1 )
    gradient:SetCornerRadius( rounding )
    gradient:SetRoundedBoxDimensions( false, false, 20, false )
    gradient:TasteTheRainbow()
    gradient:StartAnim()

    surface.SetFont( "BRICKS_SERVER_Font22B" )
    local text2X, text2Y = surface.GetTextSize( BRICKS_SERVER.Func.L( "gangReset" ) )

    local resetChanges = vgui.Create( "DButton", popup )
    resetChanges:Dock( RIGHT )
    resetChanges:DockMargin( 0, margin25, margin25, margin25 )
    resetChanges:SetWide( text2X+BRICKS_SERVER.Func.ScreenScale( 25 ) )
    resetChanges:SetText( "" )
    local alpha = 0
    local whiteColor = BRICKS_SERVER.Func.GetTheme( 6 )
    resetChanges.Paint = function( self2, w, h )
        self2.hoverAlpha = math.Clamp( (self2.hoverAlpha or 0)+(self2:IsHovered() and 5 or -5), 0, 100 )

        draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, 25+self2.hoverAlpha ) )
    
        draw.SimpleText( BRICKS_SERVER.Func.L( "gangReset" ), "BRICKS_SERVER_Font22B", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6, 25 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
    resetChanges.DoClick = function()
        popup:Close()
        self:Refresh()
    end

    surface.SetFont( "BRICKS_SERVER_Font22B" )
    local textX = surface.GetTextSize( BRICKS_SERVER.Func.L( "gangSaveChanges" ) )

    local saveIconMat = Material( "bricks_server/gang_save.png", "noclamp smooth" )
    local saveIconSize = BRICKS_SERVER.Func.ScreenScale( 24 )
    
    local contentMargin = BRICKS_SERVER.Func.ScreenScale( 10 )

    local saveChanges = vgui.Create( "DButton", popup )
    saveChanges:Dock( RIGHT )
    saveChanges:DockMargin( 0, margin25, margin25, margin25 )
    saveChanges:SetWide( textX+saveIconSize+2*contentMargin+BRICKS_SERVER.Func.ScreenScale( 10 ) )
    saveChanges:SetText( "" )
    local alpha = 0
    saveChanges.Paint = function( self2, w, h )
        self2.hoverAlpha = math.Clamp( (self2.hoverAlpha or 0)+(self2:IsHovered() and 5 or -5), 0, 100 )

        self2.isPossible = true
        for k, v in ipairs( self.settingPanels ) do
            if( not v.completed ) then 
                self2.isPossible = false
                break
            end
        end

        draw.RoundedBox( 8, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3, 50+self2.hoverAlpha ) )

        local edgeH = 4
        BRICKS_SERVER.Func.DrawPartialRoundedBox( 8, 0, h-edgeH, w, edgeH, self2.isPossible and BRICKS_SERVER.DEVCONFIG.BaseThemes.Green or BRICKS_SERVER.DEVCONFIG.BaseThemes.Red, w, 2*edgeH, 0, h-2*edgeH )

        surface.SetDrawColor( BRICKS_SERVER.Func.GetTheme( 6, 50 ) )
        surface.SetMaterial( saveIconMat )
        surface.DrawTexturedRect( contentMargin, h/2-saveIconSize/2, saveIconSize, saveIconSize )
    
        draw.SimpleText( BRICKS_SERVER.Func.L( "gangSaveChanges" ), "BRICKS_SERVER_Font22B", w-contentMargin, h/2-1, BRICKS_SERVER.Func.GetTheme( 6, 50 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
    end
    saveChanges.DoClick = function( self2 )
        if( not self2.isPossible ) then return end

        popup:Close()

        net.Start( "BRS.Net.SaveGangSettings" )
            net.WriteString( self.settingsTable.name )
            -- net.WriteColor( self.settingsTable.colour )
        net.SendToServer()
    end
end

function PANEL:Paint( w, h )

end

vgui.Register( "bricks_server_gangmenu_settings", PANEL, "DPanel" )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/modules/gangs/vgui/bricks_server_gangmenu_upgrades.lua",[=[
local PANEL = {}

function PANEL:Init()
    self:DockMargin( 10, 10, 10, 10 )
end

function PANEL:FillPanel( gangTable )
    function self.RefreshPanel()
        self:Clear()

        local sortedUpgrades = {}
        for k, v in pairs( BRICKS_SERVER.CONFIG.GANGS.Upgrades or {} ) do
            local upgradeTable = v
            upgradeTable.Key = k
            upgradeTable.SortValue = 1+((not v.Tiers and 100) or 0)

            table.insert( sortedUpgrades, upgradeTable )
        end

        table.SortByMember( sortedUpgrades, "SortValue", true )

        -- for k, v in pairs( sortedUpgrades ) do
        --     local k = v.Key
        --     local upgradeDevConfig = BRICKS_SERVER.DEVCONFIG.GangUpgrades[v.Type or k] or {}
        --     local upgradeTiers = v.Tiers

        --     if( #(upgradeTiers or {}) <= 0 ) then continue end

        --     local upgrade
        --     if( not upgradeDevConfig.Unlimited ) then
        --         upgrade = 0
        --         if( gangTable and gangTable.Upgrades and gangTable.Upgrades[k] ) then
        --             upgrade = gangTable.Upgrades[k] or 0
        --         end
        --     else
        --         upgrade = (BRICKS_SERVER.Func.GangGetUpgradeBought( LocalPlayer():GetGangID(), k ) and 1) or 0
        --     end

        --     local upgradeBack = vgui.Create( "DPanel", self )
        --     upgradeBack:Dock( TOP )
        --     upgradeBack:DockMargin( 0, 0, 0, 5 )
        --     upgradeBack:SetTall( 80 )
        --     upgradeBack.Paint = function( self2, w, h ) 
        --         draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
        --     end

        --     local upgradeIcon = vgui.Create( "DPanel", upgradeBack )
        --     upgradeIcon:Dock( LEFT )
        --     upgradeIcon:DockMargin( 0, 0, 0, 0 )
        --     upgradeIcon:SetWide( upgradeBack:GetTall() )
        --     local iconMat = Material( "bricks_server/upgrades.png" )
        --     if( v.Icon ) then
        --         BRICKS_SERVER.Func.GetImage( v.Icon, function( mat ) 
        --             iconMat = mat 
        --         end )
        --     end
        --     upgradeIcon.Paint = function( self2, w, h ) 
        --         surface.SetDrawColor( 255, 255, 255, 255 )
        --         surface.SetMaterial( iconMat )
        --         local iconSize = 64
        --         surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
        --     end

        --     local upgradeInfo = vgui.Create( "DPanel", upgradeBack )
        --     upgradeInfo:Dock( LEFT )
        --     upgradeInfo:DockMargin( 0, 10, 0, 10 )
        --     upgradeInfo:SetWide( 125 )
        --     upgradeInfo.Paint = function( self2, w, h ) 
        --         draw.SimpleText( (v.Name or BRICKS_SERVER.Func.L( "gangNewUpgrade" )), "BRICKS_SERVER_Font17", 0, 5, BRICKS_SERVER.Func.GetTheme( 5 ), 0, 0 )
        --     end

        --     local upgradeDescription = vgui.Create( "DPanel", upgradeInfo )
        --     upgradeDescription:Dock( FILL )
        --     upgradeDescription:DockMargin( 0, 22, 0, 0 )
        --     upgradeDescription.Paint = function( self2, w, h )
        --         local description = BRICKS_SERVER.Func.TextWrap( (v.Description or BRICKS_SERVER.Func.L( "noDescription" )), "BRICKS_SERVER_Font17", w )

        --         BRICKS_SERVER.Func.DrawNonParsedText( description, "BRICKS_SERVER_Font17", 0, 0, BRICKS_SERVER.Func.GetTheme( 6 ), 0 )
        --     end

        --     local completed = (not upgradeDevConfig.Unlimited and upgrade >= #upgradeTiers) or (upgradeDevConfig.Unlimited and upgrade == 1)
        --     if( LocalPlayer():GangHasPermission( "PurchaseUpgrades" ) and not completed ) then
        --         local price = v.Price or (upgradeTiers[upgrade+1].Price or 0)

        --         local upgradeButton = vgui.Create( "DButton", upgradeBack )
        --         upgradeButton:Dock( RIGHT )
        --         upgradeButton:DockMargin( 0, 10, 10, 10 )
        --         upgradeButton:SetWide( upgradeBack:GetTall()-20 )
        --         upgradeButton:SetText( "" )
        --         local Alpha = 0
        --         local upgradeMat = Material( "bricks_server/gang_upgrade.png" )
        --         upgradeButton.Paint = function( self2, w, h )
        --             if( self2:IsDown() ) then
        --                 Alpha = 0
        --             elseif( self2:IsHovered() ) then
        --                 Alpha = math.Clamp( Alpha+5, 0, 75 )
        --             else
        --                 Alpha = math.Clamp( Alpha-5, 0, 75 )
        --             end

        --             draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )
        --             surface.SetAlphaMultiplier( Alpha/255 )
        --             draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 3 ) )
        --             surface.SetAlphaMultiplier( 1 )

        --             surface.SetDrawColor( 255, 255, 255, 20+(235*(Alpha/75)) )
        --             surface.SetMaterial( upgradeMat )
        --             local iconSize = 32
        --             surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
        --         end
        --         upgradeButton.DoClick = function()
        --             if( (upgradeTiers and not upgradeTiers[upgrade+1]) or (upgradeDevConfig.Unlimited and upgrade == 1) ) then return end

        --             BRICKS_SERVER.Func.Query( BRICKS_SERVER.Func.L( "gangBuyUpgrade", DarkRP.formatMoney( price ) ), BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "confirm" ), BRICKS_SERVER.Func.L( "cancel" ), function() 
        --                 net.Start( "BRS.Net.GangUpgrade" )
        --                     net.WriteString( k )
        --                 net.SendToServer()
        --             end )
        --         end
        --     elseif( completed ) then
        --         local completedBack = vgui.Create( "DPanel", upgradeBack )
        --         completedBack:Dock( RIGHT )
        --         completedBack:DockMargin( 0, 10, 10, 10 )
        --         completedBack:SetWide( upgradeBack:GetTall()-20 )
        --         local completedMat = Material( "bricks_server/gang_upgrade_bought.png" )
        --         completedBack.Paint = function( self2, w, h )
        --             draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

        --             surface.SetDrawColor( 255, 255, 255, 20 )
        --             surface.SetMaterial( completedMat )
        --             local iconSize = 32
        --             surface.DrawTexturedRect( (w/2)-(iconSize/2), (h/2)-(iconSize/2), iconSize, iconSize )
        --         end 
        --     end

        --     if( not upgradeDevConfig.Unlimited and upgradeTiers ) then
        --         local upgradeProgress = vgui.Create( "DPanel", upgradeBack )
        --         upgradeProgress:Dock( BOTTOM )
        --         upgradeProgress:DockMargin( 5, 0, 5, 10 )
        --         upgradeProgress:SetTall( 32 )
        --         local themeColor = BRICKS_SERVER.Func.GetTheme( 0 )
        --         local overlayColor = Color( themeColor.r, themeColor.g, themeColor.b, 125 )
        --         upgradeProgress.Paint = function( self2, w, h ) 
        --             draw.RoundedBox( 5, 0, 0, w, h, BRICKS_SERVER.Func.GetTheme( 2 ) )

        --             local decimal = math.Clamp( upgrade/#upgradeTiers, 0, 1 )

        --             draw.RoundedBox( 5, 0, 0, w*decimal, h, overlayColor )

        --             draw.SimpleText( BRICKS_SERVER.Func.L( "gangUpgradeTier", math.min( upgrade, #upgradeTiers ), #upgradeTiers ), "BRICKS_SERVER_Font17", 10, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), 0, TEXT_ALIGN_CENTER )
                    
        --             draw.SimpleText( math.floor( decimal*100 ) .. "%", "BRICKS_SERVER_Font17", w-10, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
        --         end

        --         local upgradeReqInfoBack = vgui.Create( "DPanel", upgradeBack )
        --         upgradeReqInfoBack:Dock( FILL )
        --         upgradeReqInfoBack:DockMargin( 5, 10, 5, 5 )
        --         upgradeReqInfoBack.Paint = function( self2, w, h ) end
        --         upgradeReqInfoBack.AddInfo = function( text, dockRight, color )
        --             surface.SetFont( "BRICKS_SERVER_Font17" )
        --             local textX, textY = surface.GetTextSize( text )

        --             local upgradeReqInfo = vgui.Create( "DPanel", upgradeReqInfoBack )
        --             upgradeReqInfo:Dock( (dockRight and RIGHT) or LEFT )
        --             upgradeReqInfo:DockMargin( (dockRight and 5) or 0, 0, (not dockRight and 5) or 0, 0 )
        --             upgradeReqInfo:SetWide( textX+15 )
        --             upgradeReqInfo.Paint = function( self2, w, h ) 
        --                 draw.RoundedBox( 5, 0, 0, w, h, (color or BRICKS_SERVER.Func.GetTheme( 4 )) )

        --                 draw.SimpleText( text, "BRICKS_SERVER_Font17", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        --             end
        --         end

        --         local currentText = BRICKS_SERVER.Func.L( "gangCurrent", 0 )
        --         local currentReqInfo = v.Default or {}
        --         if( upgradeTiers[upgrade] and upgradeTiers[upgrade].ReqInfo ) then
        --             currentReqInfo = upgradeTiers[upgrade].ReqInfo
        --         end

        --         if( upgradeDevConfig.Format ) then
        --             currentText = BRICKS_SERVER.Func.L( "gangCurrent", upgradeDevConfig.Format( currentReqInfo ) )
        --         else
        --             currentText = BRICKS_SERVER.Func.L( "gangCurrent", currentReqInfo[1] or 0 )
        --         end

        --         upgradeReqInfoBack.AddInfo( currentText, false )

        --         local nextTierTable = upgradeTiers[upgrade+1]
        --         if( nextTierTable ) then
        --             local nextText = BRICKS_SERVER.Func.L( "gangNext", 0 )
        --             local nextReqInfo = {}
        --             if( nextTierTable and nextTierTable.ReqInfo and nextTierTable.ReqInfo ) then
        --                 nextReqInfo = nextTierTable.ReqInfo
        --             end

        --             if( upgradeDevConfig.Format ) then
        --                 nextText = BRICKS_SERVER.Func.L( "gangNext", upgradeDevConfig.Format( nextReqInfo ) )
        --             else
        --                 nextText = BRICKS_SERVER.Func.L( "gangNext", nextReqInfo[1] or 0 )
        --             end

        --             upgradeReqInfoBack.AddInfo( nextText, true, Color(39, 174, 96) )

        --             if( nextTierTable.Level ) then
        --                 upgradeReqInfoBack.AddInfo( BRICKS_SERVER.Func.L( "levelX", nextTierTable.Level ), true )
        --             end

        --             if( nextTierTable.Group ) then
        --                 local groupTable
        --                 for k, v in pairs( BRICKS_SERVER.CONFIG.GENERAL.Groups ) do
        --                     if( v[1] == nextTierTable.Group ) then
        --                         groupTable = v
        --                     end
        --                 end

        --                 if( groupTable ) then
        --                     upgradeReqInfoBack.AddInfo( (groupTable[1] or BRICKS_SERVER.Func.L( "none" )), true, groupTable[3] )
        --                 end
        --             end
        --         end
        --     else
        --         local upgradeReqInfoBack = vgui.Create( "DPanel", upgradeBack )
        --         upgradeReqInfoBack:Dock( TOP )
        --         upgradeReqInfoBack:SetTall( 23 )
        --         upgradeReqInfoBack:DockMargin( 5, 10, 5, 5 )
        --         upgradeReqInfoBack.Paint = function( self2, w, h ) end
        --         upgradeReqInfoBack.AddInfo = function( text, dockRight, color )
        --             surface.SetFont( "BRICKS_SERVER_Font17" )
        --             local textX, textY = surface.GetTextSize( text )

        --             local upgradeReqInfo = vgui.Create( "DPanel", upgradeReqInfoBack )
        --             upgradeReqInfo:Dock( (dockRight and RIGHT) or LEFT )
        --             upgradeReqInfo:DockMargin( (dockRight and 5) or 0, 0, (not dockRight and 5) or 0, 0 )
        --             upgradeReqInfo:SetWide( textX+15 )
        --             upgradeReqInfo.Paint = function( self2, w, h ) 
        --                 draw.RoundedBox( 5, 0, 0, w, h, (color or BRICKS_SERVER.Func.GetTheme( 4 )) )

        --                 draw.SimpleText( text, "BRICKS_SERVER_Font17", w/2, h/2-1, BRICKS_SERVER.Func.GetTheme( 6 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        --             end
        --         end

        --         if( v.Level ) then
        --             upgradeReqInfoBack.AddInfo( BRICKS_SERVER.Func.L( "levelX", v.Level ), true )
        --         end

        --         if( v.Group ) then
        --             local groupTable
        --             for key, val in pairs( BRICKS_SERVER.CONFIG.GENERAL.Groups ) do
        --                 if( val[1] == v.Group ) then
        --                     groupTable = val
        --                 end
        --             end

        --             if( groupTable ) then
        --                 upgradeReqInfoBack.AddInfo( (groupTable[1] or BRICKS_SERVER.Func.L( "none" )), true, groupTable[3] )
        --             end
        --         end
        --     end
        -- end
    end
    self.RefreshPanel()

    hook.Add( "BRS.Hooks.RefreshGang", self, function( self, valuesChanged )
        if( IsValid( self ) ) then
            if( valuesChanged and valuesChanged["Upgrades"] ) then
                self.RefreshPanel()
            end
        else
            hook.Remove( "BRS.Hooks.RefreshGang", self )
        end
    end )
end

function PANEL:Paint( w, h )
end

vgui.Register( "bricks_server_gangmenu_upgrades", PANEL, "bricks_server_scrollpanel" )]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/client/cl_blockedmodels.lua",[=[
local deleteNames = {
	["#spawnmenu.menu.delete"] = true,
	["#collision_off"] = true,
	["#spawnmenu.menu.spawn_with_toolgun"] = true
}

local function addOptions(menu, type, tbl, copy, prespacer, postspacer)
	tbl = util.TableToJSON(tbl)
	if prespacer then
		menu:AddSpacer()
	end

	menu:AddOption( gProtect.config.Prefix..slib.getLang("gprotect", gProtect.config.SelectedLanguage, type == "model" and "add-blocked-models" or "add-blacklisted-ents"), function()
		net.Start("gP:Networking")
		net.WriteUInt(2,2)
		net.WriteUInt(type == "model" and 1 or 2, 2)
		net.WriteString(tbl)
		net.WriteBool(true)
		net.SendToServer()
	end ):SetIcon("icon16/add.png")

	menu:AddOption( gProtect.config.Prefix..slib.getLang("gprotect", gProtect.config.SelectedLanguage, type == "model" and "remove-blocked-models" or "remove-blacklisted-ents"), function()
		net.Start("gP:Networking")
		net.WriteUInt(2,2)
		net.WriteUInt(type == "model" and 1 or 2, 2)
		net.WriteString(tbl)
		net.WriteBool(false)
		net.SendToServer()
	end ):SetIcon("icon16/delete.png")

	if copy then
		menu:AddOption( gProtect.config.Prefix..slib.getLang("gprotect", gProtect.config.SelectedLanguage, "copy-clipboard"), function()
			SetClipboardText(copy)
		end ):SetIcon("icon16/page_copy.png")
	end

	if postspacer then
		menu:AddSpacer()
	end
end

local function HandleMenuOptions(state, menu, name)
	local hovered = vgui.GetHoveredPanel()
	local data = IsValid(hovered) and hovered:GetTable() or {}
	local ply = LocalPlayer()
	if IsValid(hovered) and deleteNames[name] then
		if state == "pre" then
			if data.m_strModelName and name ~= "#spawnmenu.menu.spawn_with_toolgun" then
				addOptions(menu, "model", {[data.m_strModelName] = true}, data.m_strModelName, false, true)
			end
		else
			if data.m_Type == "entity" then
				addOptions(menu, "entity", {[data.m_SpawnName] = true}, data.m_SpawnName, true, true)
			end

			if hovered.ClassName == "ContextMenu" then
				local ent = ply:GetEyeTrace().Entity
				if IsValid(ent) then
					if string.find(ent:GetClass(), "prop_") then
						local mdl = ent:GetModel()
						addOptions(menu, "model", {[mdl] = true}, mdl, true)
					else
						local classname = ent:GetClass()
						addOptions(menu, "entity", {[classname] = true}, classname, true, true)
					end
				end
			end
		end
	end
end

hook.Add("gP:PreAddedDMenuOption", "gP:OverrideMenuOptions", HandleMenuOptions)
hook.Add("gP:PostAddedDMenuOption", "gP:OverrideMenuOptions", HandleMenuOptions)

timer.Simple(1, function()
	local dmenu = baseclass.Get("DMenu")
	slib.wrapFunction(dmenu, "AddOption", function(menu, str) hook.Run("gP:PreAddedDMenuOption", "pre", menu, str) end, function(menu, str) hook.Run("gP:PostAddedDMenuOption", "post", menu, str) end)

	hook.Add( "SpawnlistOpenGenericMenu", "DragAndDropSelectionMenu", function( canvas )

		local selected = canvas:GetSelectedChildren()
		local allow = {}

		for k, v in pairs(selected) do
			if !IsValid(v) then continue end
			local data = v:GetTable()
			if data.m_Type == "entity" then allow["entity"] = true end
			if data.m_strModelName then allow["prop"] = true break end
		end

		local menu = DermaMenu()
	
		-- This is less than ideal
		local spawnicons = 0
		local icon = nil
		for id, pnl in pairs( selected ) do
			if ( pnl.InternalAddResizeMenu ) then
				spawnicons = spawnicons + 1
				icon = pnl
			end
		end
	
		if ( spawnicons > 0 ) then
			icon:InternalAddResizeMenu( menu, function( w, h )
	
				for id, pnl in pairs( selected ) do
					if ( !pnl.InternalAddResizeMenu ) then continue end
					pnl:SetSize( w, h )
					pnl:InvalidateLayout( true )
					pnl:GetParent():OnModified()
					pnl:GetParent():Layout()
					pnl:SetModel( pnl:GetModelName(), pnl:GetSkinID(), pnl:GetBodyGroup() )
				end
	
			end, language.GetPhrase( "spawnmenu.menu.resizex" ):format( spawnicons ) )
	
			menu:AddOption( language.GetPhrase( "spawnmenu.menu.rerenderx" ):format( spawnicons ), function()
				for id, pnl in pairs( selected ) do
					if ( !pnl.RebuildSpawnIcon ) then continue end
					pnl:RebuildSpawnIcon()
				end
			end ):SetIcon( "icon16/picture.png" )
		end

		if allow["prop"] and gProtect.HasPermission(LocalPlayer(), "gProtect_Settings") then
			local models = {}
			for k, v in pairs( selected ) do
				if !IsValid(v) then continue end
				local data = v:GetTable()
				if !data.m_strModelName then continue end
				models[data.m_strModelName] = true
			end

			addOptions(menu, "model", models, false, true, true)
		end

		if allow["entity"] and gProtect.HasPermission(LocalPlayer(), "gProtect_Settings") then
			local entities = {}
			for k, v in pairs( selected ) do
				if !IsValid(v) then continue end
				local data = v:GetTable()
				if !data.m_SpawnName then continue end
				entities[data.m_SpawnName] = true
			end

			addOptions(menu, "entity", entities, false, true, true)
		end

		menu:AddOption( language.GetPhrase( "spawnmenu.menu.deletex" ):format( #selected ), function()

			for k, v in pairs( selected ) do
				v:Remove()
			end
	
			hook.Run( "SpawnlistContentChanged" )
	
		end ):SetIcon( "icon16/bin_closed.png" )

		menu:Open()

	end )
end)]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/client/cl_buddies.lua",[=[
if gProtect.config.DisableBuddySystem then return end

gProtect = gProtect or {}
gProtect.BuddiesData = gProtect.BuddiesData or {}

if (file.Exists( "gp_buddies.txt", "DATA" )) then
	local data = file.Read( "gp_buddies.txt")
	data = util.JSONToTable(data)

	gProtect.BuddiesData = data or {}
end

local classtoInt = {
	["weapon_physcannon"] = 1,
	["weapon_physgun"] = 2,
	["gmod_tool"] = 3,
	["canProperty"] = 4,
	["canUse"] = 5
}

local permissions = {
	{title = slib.getLang("gprotect", gProtect.config.SelectedLanguage, "toolgun"), classname = "gmod_tool", int = 3},
	{title = slib.getLang("gprotect", gProtect.config.SelectedLanguage, "gravity-gun"), classname = "weapon_physcannon", int = 1},
	{title = slib.getLang("gprotect", gProtect.config.SelectedLanguage, "physgun"), classname = "weapon_physgun", int = 2},
	{title = slib.getLang("gprotect", gProtect.config.SelectedLanguage, "canproperty"), classname = "canProperty", int = 4},
	{title = slib.getLang("gprotect", gProtect.config.SelectedLanguage, "canuse"), classname = "canUse", int = 5}
}

local function handleBuddies(ply, weapon, int, forced)
	if !IsValid(ply) or !weapon or !int then return end

	local sid = ply:SteamID()
	local lsid = LocalPlayer():SteamID()

	gProtect.BuddiesData[lsid] = gProtect.BuddiesData[lsid] or {}
	gProtect.BuddiesData[lsid][weapon] = gProtect.BuddiesData[lsid][weapon] or {}

	local isBuddy = forced and forced or !gProtect.BuddiesData[lsid][weapon][sid]

	net.Start("gP:Buddies")
	net.WriteInt(ply:EntIndex(), 15)
	net.WriteUInt(int, 3)
	net.WriteBool(isBuddy)
	net.SendToServer()

	if !isBuddy then isBuddy = nil end

	-- Rappel au serveur d'une permission deja enregistree : rien a reecrire sur le disque
	if forced and gProtect.BuddiesData[lsid][weapon][sid] then return end

	gProtect.BuddiesData[lsid][weapon][sid] = isBuddy

	if(file.Exists( "gp_buddies.txt", "DATA" )) then
		local data = file.Read( "gp_buddies.txt")
		data = util.JSONToTable(data) or {}

		data[lsid] = data[lsid] or {}
		data[lsid][weapon] = data[lsid][weapon] or {}
		data[lsid][weapon][sid] = isBuddy
		
		file.Write("gp_buddies.txt", util.TableToJSON(data))
	else
		local data = {[lsid] = {[weapon] = {[sid] = isBuddy}}}
		file.Write("gp_buddies.txt", util.TableToJSON(data))
	end
end

-- SUNSET 21/12/2026 : le serveur ignore un message recu moins de 0,1 s apres le precedent (sv_buddies.lua) :
-- a la connexion ou a l'arrivee d'un ami, seule la premiere permission etait retablie. Elles partent
-- maintenant une par une, toutes les 0,2 s.
local tAttente = {}
local function rappelBuddy(ply, weapon, int)
	tAttente[#tAttente + 1] = { ply, weapon, int }
	if timer.Exists("gP:RappelBuddies") then return end
	timer.Create("gP:RappelBuddies", .2, 0, function()
		local t = table.remove(tAttente, 1)
		if !t then timer.Remove("gP:RappelBuddies") return end
		-- Permission retiree dans le menu pendant l'attente : on ne la redonne pas
		local lply = LocalPlayer()
		local d = IsValid(t[1]) and IsValid(lply) and gProtect.BuddiesData[lply:SteamID()]
		if d and d[t[2]] and d[t[2]][t[1]:SteamID()] then handleBuddies(t[1], t[2], t[3], true) end
	end)
end

local function openBuddies()
	local buddies = vgui.Create("SFrame")
    buddies:SetSize(slib.getScaledSize(400, "x"),slib.getScaledSize(370, "y"))
    :setTitle(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "buddies-title"))
    :Center()
    :addCloseButton()
    :MakePopup()

	local player_list = vgui.Create("SListPanel", buddies.frame)
    player_list:setTitle(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "player-list"))
	:addSearchbar()
	:Dock(FILL)
	:DockMargin(slib.getTheme("margin"),slib.getTheme("margin"),slib.getTheme("margin"),slib.getTheme("margin"))

    for k,v in pairs(player.GetAll()) do
        if v:IsBot() or v == LocalPlayer() then continue end
		local _, entry = player_list:addEntry(v)
		if v:GetFriendStatus() == "friend" then entry:SetZPos(-10) end
	end
	
	for k,v in ipairs(permissions) do
		local _, bttn = player_list:addButton(v.title, function() handleBuddies(player_list.selected, v.classname, v.int) end)
		bttn:setToggleable(true)

		bttn.toggleCheck = function()
			local lply = LocalPlayer()
			local ply = player_list.selected

			if !ply or !lply then return slib.getTheme("maincolor", 20) end

			local lsid = lply:SteamID()
			local sid = ply:SteamID()

			return (gProtect.BuddiesData[lsid] and gProtect.BuddiesData[lsid][v.classname] and gProtect.BuddiesData[lsid][v.classname][sid] and true or false)
		end
	end
end

// SUNSET PERF 28/10/2026 : capture client du 28/10 : 0,065 ms et 101 Ko/s par image. Sans liste d'amis
// (presque tout le monde), la boucle du bas sortait des le 1er joueur (return) avant hook.Remove : ce
// Think tournait a chaque image pour toujours, en recreant le hook OnEntityCreated et la liste des
// joueurs. Meme attente (il s'arrete quand une liste d'amis existe), mais le hook n'est pose qu'une
// fois et on teste la liste d'amis avant de parcourir les joueurs.
local joinedFriendsHookAdded = false

// SUNSET PERF 21/12/2026 : 4 fois par seconde au lieu de chaque image
hook.Remove("Think", "gP:WaitOnLocalPlayer")
timer.Create("gP:WaitOnLocalPlayer", .25, 0, function()
	if !IsValid(LocalPlayer()) then return end
	if !joinedFriendsHookAdded then
		joinedFriendsHookAdded = true

		hook.Add("OnEntityCreated", "gP:HandleJoinedFriends", function(ent)
			if ent:IsPlayer() then
				local lply = LocalPlayer()

				if !IsValid(lply) then return end

				local lsid = lply:SteamID()
				local sid = ent:SteamID()
				if !gProtect.BuddiesData[lsid] then return end
				for k,v in pairs(gProtect.BuddiesData[lsid]) do
					if v[sid] then
						rappelBuddy(ent, k, classtoInt[k])
					end
				end
			end
		end)
	end

	if !gProtect.BuddiesData[LocalPlayer():SteamID()] then return end

	for k,ply in ipairs(player.GetAll()) do
		local lsid = LocalPlayer():SteamID()
		local sid = ply:SteamID()
		if !gProtect.BuddiesData[lsid] then return end
		for k,v in pairs(gProtect.BuddiesData[lsid]) do
			if v[sid] then
				rappelBuddy(ply, k, classtoInt[k])
			end
		end
	end

	timer.Remove("gP:WaitOnLocalPlayer")
end)

list.Set("DesktopWindows", "gp_buddies",{
	title = "gP: Buddies",
	icon = "gProtect/buddies.png",
	init = openBuddies
})

concommand.Add("buddies", openBuddies)
concommand.Add("gp_buddies", openBuddies)]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/client/cl_gprotect.lua",[=[
gProtect = gProtect or {}
gProtect.TouchPermission = gProtect.TouchPermission or {}
gProtect.LoadedModules = gProtect.LoadedModules or {}
gProtect.CachedPlayers = gProtect.CachedPlayers or {}
gProtect.NetworkOwnershipQueue = gProtect.NetworkOwnershipQueue or {}

local highLighted = {}
local highlightedPlys = {}

local function doPlayerAction(ply, channel, int)
	net.Start("gP:Networking")
	net.WriteUInt(1, 2)
	net.WriteUInt(channel, 2)
	net.WriteUInt(int, 3)
	if ply then
		net.WriteEntity(ply)
	end
	net.SendToServer()
end

local generalActions = {
	["ghost-everyones-props"] = {zpos = -99, option = function() doPlayerAction(nil, 2, 1) end},
	["freeze-everyones-props"] = {zpos = -98, option = function() doPlayerAction(nil, 2, 2) end},
	["remove-disconnected-entities"] = {zpos = -97, option = function() doPlayerAction(nil, 2, 3) end}
}

local cmds = {
	["gprotect_ghostprops"] = function() doPlayerAction(nil, 2, 1) end,
	["gprotect_freezeprops"] = function() doPlayerAction(nil, 2, 2) end,
	["gprotect_removedisc_props"] = function() doPlayerAction(nil, 2, 3) end,
}

for k,v in pairs(cmds) do
	concommand.Add(k, v)
end

local playerActions = {
	[1] = {name = "ghost-props", option = function(ply) doPlayerAction(ply, 1, 3) end},
	[2] = {name = "freeze-props", option = function(ply) doPlayerAction(ply, 1, 1) end},
	[3] = {name = "remove-props", option = function(ply) doPlayerAction(ply, 1, 2) end},
	[4] = {name = "remove-entities", option = function(ply) doPlayerAction(ply, 1, 4) end}
}

local function openSettingsMenu()
	local gprotect_menu = vgui.Create("SFrame")
	:setTitle(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "title"))
	:SetSize(slib.getScaledSize(gProtect.config.FrameSize.x, "x"),slib.getScaledSize(gProtect.config.FrameSize.y, "y"))
    :Center()
    :addCloseButton()
	:MakePopup()

	for k, v in pairs(gProtect.config.modules) do
		local _, tab = gprotect_menu:addTab(slib.getLang("gprotect", gProtect.config.SelectedLanguage, k), "gprotect/tabs/"..k..".png")
		tab:SetZPos(gProtect.config.ModuleCoordination[k])

		if isfunction(gProtect.config.ModuleShouldDisplay[k]) and gProtect.config.ModuleShouldDisplay[k]() == false then
			tab:SetVisible(false)
		end
		
		local scroller = vgui.Create("SScrollPanel", tab:getFrame())
		:Dock(FILL)

		scroller:GetCanvas():DockPadding(0,slib.getTheme("margin"),0,slib.getTheme("margin"))

		for option, data in pairs(v) do

			if gProtect.LoadedModules[k] and gProtect.LoadedModules[k][option] ~= nil then
				data = gProtect.LoadedModules[k][option]
			else
				data = gProtect.config.modules[k][option]
			end

			if data == nil then continue end
			if isbool(gProtect.config.modules[k][option]) then data = tobool(data) end
			local setting = vgui.Create("SStatement", scroller)
            local _, element = setting:SetZPos(gProtect.config.sortOrders[k][option])
			:addStatement(slib.getLang("gprotect", gProtect.config.SelectedLanguage, k.."_"..option), data)

			local statement = slib.getStatement(data)

			if statement == "int" then
				if gProtect.config.valueRules[k] and gProtect.config.valueRules[k][option] and gProtect.config.valueRules[k][option].intLimit then
					element:SetMin(gProtect.config.valueRules[k][option].intLimit.min)
					element:SetMax(gProtect.config.valueRules[k][option].intLimit.max)
				end
			end

			if statement == "table" then
					element.onElementOpen = function(s)
						if !gProtect.HasPermission(LocalPlayer(), "gProtect_Settings") then slib.notify(gProtect.config.Prefix..slib.getLang("gprotect", gProtect.config.SelectedLanguage, "insufficient-permission")) s:Remove() return end
						local tbl
						if gProtect.config.valueRules[k] and gProtect.config.valueRules[k][option] and gProtect.config.valueRules[k][option].tableAlternatives then
							tbl = gProtect.config.valueRules[k][option].tableAlternatives
							if isfunction(gProtect.config.valueRules[k][option].tableAlternatives) then
								tbl = gProtect.config.valueRules[k][option].tableAlternatives()
							end
						end

						s:addSuggestions(tbl)
						s:sortValues(s.viewer)
						s:sortValues(s.suggestions)
						s:addEntry()
						s:addSearch(s.viewbox, s.viewer)
						s:addSearch(s.suggestionbox, s.suggestions)
						s:setIdentifiers(k, option)
						if gProtect.config.valueRules[k] and gProtect.config.valueRules[k][option] then
							if gProtect.config.valueRules[k][option].toggleableValue then
								s:setToggleable(k, option, gProtect.config.valueRules[k][option].toggleableValue)
							end

							if gProtect.config.valueRules[k][option].onlymodifytable then
								s:setOnlyModifyTable(true)
							end

							if gProtect.config.valueRules[k][option].undeleteableTable then
								s:setundeleteableTable(k, option, gProtect.config.valueRules[k][option].undeleteableTable)
							end

							if gProtect.config.valueRules[k][option].addRules then
								s:setAddRules(gProtect.config.valueRules[k][option].addRules)
							end

							if gProtect.config.valueRules[k][option].tableDeletable then
								s:setTableDeletable(true)
							end

							if gProtect.config.valueRules[k][option].customTable == "int" then
								s:setCustomValues(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "submit"), slib.getLang("gprotect", gProtect.config.SelectedLanguage, "input_number"), true)
							end
						end

						s.OnRemove = function()
							if s.modified then
								element.onValueChange(s.viewer.tbl)
							end
						end
					end

			end
			
			element.onValueChange = function(value)
				if !gProtect.HasPermission(LocalPlayer(), "gProtect_Settings") then slib.notify(gProtect.config.Prefix..slib.getLang("gprotect", gProtect.config.SelectedLanguage, "insufficient-permission")) return false end

				net.Start("gP:Networking")
				net.WriteUInt(3, 2)
				net.WriteString(k)
				net.WriteString(option)

				local statement = slib.getStatement(value)

				if statement == "bool" then
					net.WriteBool(value)
				elseif statement == "int" then
					net.WriteInt(value, 18)
				elseif statement == "color" or statement == "table" then
					value = util.Compress(util.TableToJSON(value))
					net.WriteUInt(#value, 32)
					net.WriteData(value, #value)
				end
				
				net.SendToServer()
			end

			local tooltip = slib.getLang("gprotect", gProtect.config.SelectedLanguage, k.."_"..option.."_tooltip")

			if tooltip then
				slib.createTooltip(tooltip, setting)
			end
		end
		
		if k ~= "general" then
			local search = vgui.Create("SSearchBar", tab:getFrame())
			search:addIcon()
			
			search.entry.onValueChange = function(newval)
				for k,v in pairs(scroller:GetCanvas():GetChildren()) do
					if !v.name then continue end
					if !string.find(string.lower(v.name), string.lower(newval)) then
						v:SetVisible(false)
					else
						v:SetVisible(true)
					end
		
					scroller:GetCanvas():InvalidateLayout(true)
				end
			end
		end
	end

	gprotect_menu:setActiveTab(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "general"))

	local generalScroller = gprotect_menu.tab[slib.getLang("gprotect", gProtect.config.SelectedLanguage, "general")]:GetChildren()[1]

	local player_list = vgui.Create("SListPanel", generalScroller)
	player_list:SetZPos(-100)
    player_list:setTitle(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "player-list"))
    :addSearchbar()
	:SetZPos(-200)

	for k, v in ipairs(playerActions) do
		player_list:addButton(slib.getLang("gprotect", gProtect.config.SelectedLanguage, v.name), function(s)
			if !s.selected or !IsValid(s.selected) then return end
			v.option(s.selected)
		end)
	end

	player_list:addButton(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "highlight-ents"), function(s)
		if !s.selected or !IsValid(s.selected) then return end
		highlightedPlys[s.selected] = !highlightedPlys[s.selected]
		for k,v in pairs(ents.GetAll()) do
			if gProtect.GetOwner(v) == s.selected then
				if highlightedPlys[s.selected] then
					table.insert(highLighted, v)
				else
					table.RemoveByValue(highLighted, v)
				end
			end
		end
	end,
    function(s, bttn)
        if !s.selected or !IsValid(s.selected) then
            bttn:setTitle(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "highlight-ents"))    
        return end
		if highlightedPlys[s.selected] then 
            bttn:setTitle(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "unhighlight-ents")) 
        else 
            bttn:setTitle(slib.getLang("gprotect", gProtect.config.SelectedLanguage, "highlight-ents")) 
        end
    end)

    for k,v in ipairs(player.GetAll()) do
        if v:IsBot() then continue end
        player_list:addEntry(v)
	end
	
	for k,v in pairs(generalActions) do
		local action = vgui.Create("SStatement", generalScroller)
		local _, element = action:SetZPos(v.zpos)
		:addStatement(slib.getLang("gprotect", gProtect.config.SelectedLanguage, k), v.option)
	end
end

local ent
// SUNSET PERF 21/12/2026 : capture du 21/12 : 0,116 ms par image et 27 Ko/s. Quand on ne vise pas directement
// un objet, FindAlongRay releve tout ce qui est sur un rayon qui peut traverser la carte : 5 fois par
// seconde au lieu de 20 (la visee directe reste a 20).
local rayEnt, rayNext = nil, 0

timer.Create("gP:updateLookAt", .05, 0, function()
	local ply = LocalPlayer()
	if !IsValid(ply) then return end

	local detected

	local trace = ply:GetEyeTraceNoCursor()
	local foundent = trace and trace.Entity

	if foundent and IsValid(foundent) and !foundent:IsPlayer() then
		detected = foundent
	elseif !gProtect.config.DisableOwnershipRayDetection then
		if RealTime() >= rayNext then
			rayNext, rayEnt = RealTime() + .2, nil
			local raytrace = ents.FindAlongRay(trace.StartPos, trace.HitPos)
			if raytrace then
				for k, v in ipairs(raytrace) do
					if !IsValid(v) or v:IsWeapon() or v:IsPlayer() or gProtect.config.IgnoreEntitiesHUD[v] then continue end

					rayEnt = v
				end
			end
		end
		if IsValid(rayEnt) then detected = rayEnt end
	end

	ent = detected
end)

hook.Add("OnEntityCreated", "gP:CachePlayerNames", function(ent)
	if ent:IsPlayer() then
		gProtect.CachedPlayers[ent:SteamID()] = ent:Nick()
	end

	// SUNSET PERF 21/12/2026 : seulement si un joueur est surligne (staff) : ce minuteur tournait pour
	// chaque entite creee, chez tout le monde
	if next(highlightedPlys) == nil then return end

	timer.Simple(.1, function()
		if !IsValid(ent) then return end
		local owner = gProtect.GetOwner(ent)
		if owner and highlightedPlys[owner] then
			table.insert(highLighted, ent)
		end
	end)
end )

local permissionColor = slib.getTheme("successcolor")

// SUNSET PERF 29/10/2026 : capture joueur du 28/10 23h47 : gP:EntInfo 96 Ko/s et 0,077 ms par image. A chaque
// image, slib.getTheme copiait 3 couleurs (table.Copy : table neuve + metatable + hash agrandi 3 fois),
// slib.lerpColor en copiait une 4e et slib.getLang creait une table {...}. Memes calculs ici, faits dans
// des tables reutilisees (le resultat est lu tout de suite par le dessin) : memes valeurs, meme ordre.
// Seulement si ces 4 fonctions sont bien celles de slib (empreinte de leur code relu dans
// slib/sh_util.lua) ; sinon elles sont appelees telles quelles, comme avant.
local tSlibEmpreintes = {
	getLang = "323:1507329813",
	createFont = "467:3514032308",
	lerpColor = "545:3529319389",
	getTheme = "250:649182364",
}

// Empreinte du code d'une fonction (ses lignes relues dans son fichier, sans les espaces)
local function gP_empreinte(fn)
	if !isfunction(fn) then return end
	local info = debug.getinfo(fn, "S")
	if info.what ~= "Lua" or info.source:sub(1, 1) ~= "@" then return end
	local sChemin = info.source:sub(2)
	local sLua = sChemin:match("^lua/(.+)$") or sChemin:match("/lua/(.+)$")
	local sTexte = (sLua and file.Read(sLua, "LUA")) or file.Read(sChemin, "LUA") or file.Read(sChemin, "GAME")
	if !sTexte then return end
	local t, i = {}, 0
	for sLigne in (sTexte .. "\n"):gmatch("(.-)\n") do
		i = i + 1
		if i > info.lastlinedefined then break end
		if i >= info.linedefined then t[#t + 1] = sLigne end
	end
	local s, h = table.concat(t):gsub("%s", ""), 0
	for k = 1, #s do h = (h * 31 + s:byte(k)) % 4294967296 end
	return #s .. ":" .. h
end

local tSlibVerifiees = setmetatable({}, { __mode = "k" }) // [fonction] = empreinte bonne ou non
local fOkLang, fOkFont, fOkLerp, fOkTheme // dernieres fonctions verifiees bonnes
local function gP_slibOrigine()
	if !slib then return false end
	local fLang, fFont, fLerp, fTheme = slib.getLang, slib.createFont, slib.lerpColor, slib.getTheme
	if fLang ~= nil and fLang == fOkLang and fFont == fOkFont and fLerp == fOkLerp and fTheme == fOkTheme then return true end
	for sNom, sEmpreinte in pairs(tSlibEmpreintes) do
		local fn = slib[sNom]
		if !isfunction(fn) then return false end
		local b = tSlibVerifiees[fn]
		if b == nil then
			b = gP_empreinte(fn) == sEmpreinte
			tSlibVerifiees[fn] = b
		end
		if !b then return false end
	end
	fOkLang, fOkFont, fOkLerp, fOkTheme = fLang, fFont, fLerp, fTheme
	return true
end

// = slib.getTheme(sVar, iOffset), dans tDst au lieu d'une copie neuve
local function gP_theme(tDst, sVar, iOffset)
	local val = slib.theme[sVar]
	if !istable(val) then return val end

	for k, v in pairs(val) do
		if istable(v) then return slib.getTheme(sVar, iOffset) end // copie profonde : on laisse faire slib
	end

	for k in pairs(tDst) do
		if val[k] == nil then tDst[k] = nil end
	end
	local mt = debug.getmetatable(val)
	if debug.getmetatable(tDst) ~= mt then setmetatable(tDst, mt) end

	for k, v in pairs(val) do
		tDst[k] = v
	end

	if iOffset then
		for k, v in pairs(tDst) do
			tDst[k] = v + iOffset
		end

		if tDst.r and tDst.g and tDst.b and tDst.a then
			for k, v in pairs(tDst) do
				tDst[k] = math.Clamp(v, 0, 255)
			end
		end
	end

	return tDst
end

// = slib.lerpColor(sId, tWanted) ; tWanted n'est que lu (slib en faisait une copie)
local function gP_lerpColor(sId, tWanted)
	local tCached = slib.colorCached[sId]
	if !tCached or !istable(tWanted) then return slib.lerpColor(sId, tWanted) end

	local multiplier = 1
	local basespeed = (RealFrameTime() * 3)
	local speed = basespeed * multiplier

	if minspeed then speed = minspeed > speed and minspeed or speed end

	for k,v in pairs(tCached) do
		local percentageleft = math.abs(tWanted[k] - v)

		tCached[k] = math.Approach(v, tWanted[k], speed * percentageleft)
	end

	return tCached
end

local tColSuccess, tColFail, tColText, tMargin = {}, {}, {}, {}

// SUNSET PERF 21/12/2026 : capture du 21/12 : 0,14 ms par image. Le proprietaire, la traduction et le droit
// de toucher sont relus 10 fois par seconde (et des que l'objet vise change) au lieu de chaque image. Le
// contour est dessine sans repasser 10 fois par draw.SimpleText : meme police, memes 9 positions, meme
// texte par-dessus que draw.SimpleTextOutlined.
local infoEnt, infoTexte, infoDroit, infoNext = nil, nil, false, 0

local function gP_texteInfo(bSlib)
	local info = gProtect.GetOwner(ent)
	if !info then
		local result = gProtect.GetOwnerString(ent)
		info = string.sub(result, 1, 5) == "STEAM" and "Disconnected" or "World"
	end

	if isstring(info) then
		local translation
		if bSlib then
			// = slib.getLang("gprotect", langue, id) sans argument de format
			local addon, lang, id = "gprotect", gProtect.config.SelectedLanguage, string.lower(info)
			translation = slib.lang[addon] and slib.lang[addon][lang] and slib.lang[addon][lang][id]
			if !translation then translation = slib.lang[addon] and slib.lang[addon]["en"] and slib.lang[addon]["en"][id] or id end
		else
			translation = slib.getLang("gprotect", gProtect.config.SelectedLanguage, string.lower(info))
		end
		if !translation then return end
		info = translation
		local cachedPly = gProtect.CachedPlayers[gProtect.GetOwnerString(ent)]

		if cachedPly then
			info = info.." ("..cachedPly..")"
		end
	end

	return !isstring(info) and info:Nick() or info
end

local function gP_texteContour(sTexte, sFont, x, y, col, colContour)
	surface.SetFont(sFont)
	local _, h = surface.GetTextSize(sTexte)
	y = y - h / 2

	surface.SetTextColor(colContour.r, colContour.g, colContour.b, colContour.a)
	for dx = -1, 1 do
		for dy = -1, 1 do
			surface.SetTextPos(math.ceil(x + dx), math.ceil(y + dy))
			surface.DrawText(sTexte)
		end
	end

	surface.SetTextColor(col.r, col.g, col.b, col.a)
	surface.SetTextPos(math.ceil(x), math.ceil(y))
	surface.DrawText(sTexte)
end

hook.Add("HUDPaint", "gP:EntInfo", function()
	if !gProtect.config.EnableOwnershipHUD or !ent or !IsValid(ent) then return end

	local bSlib = gP_slibOrigine()

	if ent != infoEnt or RealTime() >= infoNext then
		infoEnt, infoNext = ent, RealTime() + .1
		infoTexte = gP_texteInfo(bSlib)
		infoDroit = infoTexte and gProtect.HandlePermissions(LocalPlayer(), ent) and true or false
	end
	if !infoTexte then return end

	if !bSlib then
		local wantedcolor = infoDroit and slib.getTheme("successcolor", -60) or slib.getTheme("failcolor", -60)
		draw.SimpleTextOutlined( infoTexte, slib.createFont("Roboto", 16), slib.getTheme("margin"), ScrH() * .5, slib.getTheme("textcolor"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, slib.lerpColor("gP:PermissionDisplay", wantedcolor))
		return
	end

	local wantedcolor = infoDroit and gP_theme(tColSuccess, "successcolor", -60) or gP_theme(tColFail, "failcolor", -60)
	local sFont = "slib.Roboto16.500" // = slib.createFont("Roboto", 16), une fois la police creee
	if !slib.cachedFonts[sFont] then sFont = slib.createFont("Roboto", 16) end
	gP_texteContour(infoTexte, sFont, gP_theme(tMargin, "margin"), ScrH() * .5, gP_theme(tColText, "textcolor"), gP_lerpColor("gP:PermissionDisplay", wantedcolor))
end)

net.Receive("gP:Networking", function()
	local action = net.ReadUInt(2)

	if action == 0 then
		local data = net.ReadString()
		data = util.JSONToTable(data)
	
		local exclusive = net.ReadString()

		gProtect.TouchPermission[exclusive] = data
	elseif action == 1 then
		local len = net.ReadUInt(32)
		local data = net.ReadData(len)
		local module = net.ReadString()
		
		data = util.JSONToTable(util.Decompress(data))
		if module and module ~= "" then
			gProtect.LoadedModules[module] = gProtect.LoadedModules[module] or {}

			for k,v in pairs(data) do
				gProtect.LoadedModules[module][k] = v
			end
		else
			gProtect.LoadedModules = data
		end

		hook.Run("gP:ConfigUpdated", module)
	elseif action == 2 then
		local entIndex = net.ReadUInt(14)
		local owner = net.ReadString()

		owner = owner != "" and owner or nil

		local ent = Entity(entIndex)

		if IsValid(ent) then
			ent.gPOwner = owner
			gProtect.NetworkOwnershipQueue[entIndex] = nil
		else
			gProtect.NetworkOwnershipQueue[entIndex] = owner
		end	
	end
end)

hook.Add("OnEntityCreated", "gP:EntOwnershipQueue", function(ent)
	if !IsValid(ent) then return end

	local entIndex = ent:EntIndex()
	local owner = gProtect.NetworkOwnershipQueue[entIndex]

	if owner then
		ent.gPOwner = owner

		gProtect.NetworkOwnershipQueue[entIndex] = nil
	end
end)

local grn_col = Color(0, 200, 0)

hook.Add("PreDrawHalos", "gP:HighLightPlyEnts", function()
	halo.Add(highLighted, grn_col, 5, 5, 2)
end)

concommand.Add("gprotect_settings", function( ply, cmd, args )
	if !gProtect.HasPermission(LocalPlayer(), "gProtect_Settings") and !gProtect.HasPermission(LocalPlayer(), "gProtect_DashboardAccess") then return end
	if !gProtect.InitialLoaded then gProtect.InitialLoaded = true RunConsoleCommand("say", "!gprotect") return end

    openSettingsMenu()
end)]=])
A("addons/gms_gprotect_1.12.98/lua/","g_protect/client/cl_overrides.lua",[=[
local custom_for_all_tabs = CreateConVar( "wire_tool_menu_custom_menu_for_all_tabs", 0, {FCVAR_ARCHIVE} ) -- Wiremod Support

local updateToolMenu = function()
    if !gProtect.config.HideToolsInSpawnMenu then return end
    
    local lp = LocalPlayer()

    if !IsValid(lp) or !gProtect or !gProtect.LoadedModules or !gProtect.LoadedModules["toolgunsettings"] then return end

    local perms = gProtect.LoadedModules["toolgunsettings"]
    local usergroup = lp:GetUserGroup()
    local groupToolsRestrictions = perms["groupToolRestrictions"][usergroup]
    
    local wiremodCustomTabs = custom_for_all_tabs:GetBool()
    
    local toolMenu = g_SpawnMenu:GetToolMenu()
    local toolsTab = toolMenu.ToolPanels[1]
    local tabCanvas = toolsTab.List:GetChildren()[1]
    local wireTabCanvas = wiremodCustomTabs and tabCanvas:GetChildren()[1]:GetChildren()[4]

    for _, tab in ipairs((wireTabCanvas or tabCanvas):GetChildren()) do
        local visibleTabs = 0
        local wireTab = wiremodCustomTabs and tab:GetChildren()[3]

        if wireTab then tab = wireTab end

        for _, tool in ipairs(tab:GetChildren()) do
            if !tool.Name then continue end

            local blockedByGroups = groupToolsRestrictions and groupToolsRestrictions and groupToolsRestrictions.list and (groupToolsRestrictions.list[tool.Name] == (groupToolsRestrictions.isBlacklist or false))
            local isBlocked = (perms["restrictTools"][tool.Name] and !perms["bypassGroups"][usergroup]) or blockedByGroups

            tool:SetVisible(!isBlocked)

            if !isBlocked then
                visibleTabs = visibleTabs + 1
            end
        end

        if !wireTab then
            tab:SetVisible(visibleTabs > 0)
        else
            wireTab:GetParent():SetVisible(visibleTabs > 0)
            wireTab:InvalidateLayout(true)
        end

        tab:InvalidateLayout(true)
    end

    tabCanvas:InvalidateLayout(true)
end

hook.Add("gP:ConfigUpdated", "gP:FilterTools", function(moduleName)
    if moduleName == "toolgunsettings" then
        updateToolMenu()
    end
end)

hook.Add("OnSpawnMenuOpen", "gP:FilterTools", function()
    timer.Simple(0, function() updateToolMenu() end)
end)]=])

