-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_d4bd5a72ca59.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_livreur/lua/","sdeliverys/client/cl_functions.lua",[=[
SDeliverys.ScrW = SDeliverys.ScrW or ScrW()
SDeliverys.ScrH = SDeliverys.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * SDeliverys.ScrW end
RY = RY or function(y) return y / 1080 * SDeliverys.ScrH end

function SDeliverys:Font(sFont, iSize, iWeigth, b3D2D)

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not SDeliverys:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "SDeliverys:Font:3D2D:%s:%i" or "SDeliverys:Font:%s:%i")):format(sFont, iSize)

    if not SDeliverys.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        SDeliverys.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function SDeliverys:Font3D2D(sFont, iSize)
    return self:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
function SDeliverys:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local iTextSize = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if iTextSize then
			
			iCurrentLine = iCurrentLine + 1
			
			tLines[iCurrentLine] = tLines[iCurrentLine] or ""
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s

		else
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s
		end

	end

	local sShouldDraw = ""
	for i, s in ipairs(tLines) do
		sShouldDraw = sShouldDraw .. (i > 1 and "\n" or "") .. s
	end

	return sShouldDraw

end

-- Draw a 3D2D Sphere on a position
-- Draw a 3D2D Sphere on a position
function SDeliverys:Draw3D2DSphere(vecPos, iRadius, cColor, iDistance, iSphereQuality, iOffset, bDrawSphere)

    -- Patch : si vecPos est une string, on la convertit en Vector
    if isstring(vecPos) then
        local clean = vecPos:gsub("[%[%],]", " ")
        local x, y, z = clean:match("(-?[%d%.]+)%s+(-?[%d%.]+)%s+(-?[%d%.]+)")
        if x then
            vecPos = Vector(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0)
        else
            vecPos = Vector(0, 0, 0)
        end
    elseif istable(vecPos) then
        vecPos = Vector(tonumber(vecPos.x or vecPos[1] or 0), tonumber(vecPos.y or vecPos[2] or 0), tonumber(vecPos.z or vecPos[3] or 0))
    end

    iRadius = iRadius or 100
    cColor = cColor or color_white
    iDistance = iDistance or 500 ^ 2
    iSphereQuality = iSphereQuality or 30
    iOffset = iOffset or 10
    bDrawSphere = bDrawSphere or true

    if not isvector(vecPos) then return end
    if LocalPlayer():GetPos():DistToSqr(vecPos) > iDistance ^ 2 then return end
    
    local iCurrentRadius = 10
    local iAnimStart = 0
    local iAnimDuration = 0.5
    local vecCurrentColor = cColor:ToVector()
    local vecNewColor = cColor:ToVector()

    local cNegative = ColorAlpha(color_black, 0)

    if iCurrentRadius ~= iRadius then
        iCurrentRadius = Lerp((SysTime() - iAnimStart) / iAnimDuration, iCurrentRadius, iRadius)
        if math.ceil(iCurrentRadius) == math.ceil(iRadius) then
            iCurrentRadius = iRadius
        end
    end

    vecCurrentColor = LerpVector(FrameTime(), vecCurrentColor, vecNewColor)

    -- Clear stencil
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(0)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_KEEP)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.ClearStencil()

    -- Draw our stencil
    render.SetColorMaterial()
    render.ClearStencil()
    render.SetStencilEnable(true)

    render.SetStencilTestMask(0xFF)
    render.SetStencilWriteMask(0xFF)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)

    render.SetStencilZFailOperation(STENCILOPERATION_REPLACE)
    render.DrawSphere(vecPos, -iCurrentRadius, iSphereQuality, iSphereQuality, cNegative)
    render.SetStencilZFailOperation(STENCILOPERATION_DECR)
    render.DrawSphere(vecPos, iCurrentRadius, iSphereQuality, iSphereQuality, cNegative)
    render.SetStencilZFailOperation(STENCILOPERATION_INCR)
    render.DrawSphere(vecPos, -(iCurrentRadius - iOffset), iSphereQuality, iSphereQuality, cNegative)
    render.SetStencilZFailOperation(STENCILOPERATION_DECR)
    render.DrawSphere(vecPos, iCurrentRadius - iOffset, iSphereQuality, iSphereQuality, cNegative)
    
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)

    cam.Start2D()
        surface.SetDrawColor(vecCurrentColor:ToColor())
        surface.DrawRect(0, 0, SDeliverys.ScrW, SDeliverys.ScrH)
    cam.End2D()

    render.SetStencilEnable(false)
    render.ClearStencil()

end
]=])
A("addons/sunseteasy_livreur/lua/","sdeliverys/client/cl_hooks.lua",[=[
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "SDeliverys:OnScreenSizeChanged", function()

    SDeliverys.ScrW = ScrW()
    SDeliverys.ScrH = ScrH()

    SDeliverys.tRegistedFonts = {}

end)

-- Style "Epure" du serveur (13/12/2026) : pas de boite, textes contoures et trait
-- de couleur. Outils Sunset.Epure de la lib, pris a la premiere image (la lib peut
-- se charger apres ce fichier).
local E

-- Marqueur "GPS" dans le monde : le titre et la distance contoures au-dessus du
-- point, et un petit trait qui bat pour montrer l'endroit exact.
-- Caché si le point est derrière le joueur (la distance reste dans le récapitulatif).
local function DrawWorldBeacon(vWorldPos, sTitle, sDistance, cAccent)

    local vScreen = vWorldPos:ToScreen()
    if not vScreen.visible then return end

    local U = E.U
    local x, y = vScreen.x, vScreen.y

    local hTrait = U(12)
    local yTrait = y - U(8) - hTrait
    E.Trait(x - math.max(3, U(3)) / 2, yTrait, hTrait, cAccent, 0.55 + 0.45 * math.abs(math.sin(CurTime() * 3)))
    E.Texte(sDistance, Sunset:CreateFont("Bold", 15), x, yTrait - U(3), cAccent, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    E.Texte(sTitle, Sunset:CreateFont("Bold", 17), x, yTrait - U(21), E.cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

end

-- SUNSET PERF 22/12/2026 : GetTool() cherche le toolgun a chaque appel ; on ne le demande que s'il est en main
local function OutilEnMain()

    local eArme = LocalPlayer():GetActiveWeapon()
    if not IsValid(eArme) or eArme:GetClass() ~= "gmod_tool" then return false end

    local tOutil = LocalPlayer():GetTool()
    return tOutil and tOutil.Mode == "sdeliverys_config" or false

end

-- Draw the delivery HUD
hook.Add("HUDPaint", "SDeliverys:HUDPaint", function()

    if not LocalPlayer():Alive() then return end
    -- SUNSET PERF 22/12/2026 : ce test etait en tete des deux cas plus bas ; un joueur d'un autre metier sort ici
    if not SDeliverys.Config.DeliveryJobs[team.GetName(LocalPlayer():Team())] then return end

    E = E or (Sunset and Sunset.Epure)
    if not E then return end

    if LocalPlayer():IsOnDelivery() then

        local vecPointPos = LocalPlayer():GetDeliveryPoint()
        local iDistance = LocalPlayer():GetPos():DistToSqr(vecPointPos)

        -- recapitulatif en haut a gauche, range avec les autres (E.Pile, 5 = metier)
        local U = E.U
        local pTitre, pPetit, pVal = Sunset:CreateFont("Bold", 15), Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 14)
        local hTitre, hLigne = U(22), U(20)
        local h = hTitre + 3 * hLigne
        local x = U(25)
        local y = E.Pile("hg", "livreur", 5, h)
        local xT = x + E.Trait(x, y + U(2), h - U(4), E.cBleu) + U(9)

        local tw = E.Texte("LIVRAISON", pTitre, xT, y + hTitre / 2, E.cTexte)
        E.Texte(("%i / %i"):format(LocalPlayer():GetDeliveryStage(), LocalPlayer():GetMaxMissions()), pPetit, xT + tw + U(9), y + hTitre / 2, E.cBleu)

        local xVal = xT + (E.Largeur("Distance", pPetit)) + U(14)
        local ly = y + hTitre + hLigne / 2
        E.Texte("Point", pPetit, xT, ly, E.cGris)
        E.Texte(tostring(LocalPlayer():GetDeliveryPointName()), pVal, xVal, ly, E.cTexte)
        E.Texte("Objet", pPetit, xT, ly + hLigne, E.cGris)
        E.Texte(tostring(LocalPlayer():GetDeliveryPackage()), pVal, xVal, ly + hLigne, E.cTexte)
        E.Texte("Distance", pPetit, xT, ly + hLigne * 2, E.cGris)
        E.Texte(Sunset:ConvertMeters(iDistance), pVal, xVal, ly + hLigne * 2, E.cBleu)

        DrawWorldBeacon(vecPointPos, "Point de livraison", Sunset:ConvertMeters(iDistance), E.cBleu)

    else

        -- SUNSET PERF 24/09/2026 : PNJ mis en cache (FindNPC = ents.FindByClass a
        -- chaque image). On ne recherche que si le cache est invalide, 1x/s max.
        local eDeliveryNPC = SDeliverys.eCachedNPC
        if not IsValid(eDeliveryNPC) then
            if (SDeliverys.fNextNPCSearch or 0) > CurTime() then return end
            SDeliverys.fNextNPCSearch = CurTime() + 1
            eDeliveryNPC = SDeliverys:FindNPC()
            SDeliverys.eCachedNPC = eDeliveryNPC or nil
        end
        if not IsValid(eDeliveryNPC) then return end

        local vecNPCpos = eDeliveryNPC:GetPos() + Vector(0, 0, 70)
        local iDistance = LocalPlayer():GetPos():DistToSqr(vecNPCpos)

        DrawWorldBeacon(vecNPCpos, "PDG de l'entreprise", Sunset:ConvertMeters(iDistance), E.cVert)

    end

    if OutilEnMain() then

        if #SDeliverys.tToolData == 0 then return end

        for i, t in ipairs(SDeliverys.tToolData) do

            local x, y = t.vecPos:ToScreen().x, t.vecPos:ToScreen().y
            local iDistance = LocalPlayer():GetPos():DistToSqr(t.vecPos)
        
            draw.SimpleText(Sunset:ConvertMeters(iDistance), SDeliverys:Font("Medium", 22), x, y - RY(10), color_white, 0, 0)
            draw.SimpleText(("Point n°%i"):format(i), SDeliverys:Font("Bold", 25), x, y + RY(5), color_white, 0, 0)
        
        end

	end

end)    

-- Draw a sphere when a player use the tool in the world
hook.Add("PostDrawTranslucentRenderables", "SDeliverys:PostDrawTranslucentRenderables", function(bDepth, bSky)

    if bDepth or bSky then return end

    if OutilEnMain() then

        local vecEndPos = LocalPlayer():GetEyeTrace().HitPos
        SDeliverys:Draw3D2DSphere(vecEndPos, 60, SDeliverys:GetColor("blue_bg1"), 2500, 30)

        if not SDeliverys.tToolData or #SDeliverys.tToolData == 0 then return end

        for i, t in ipairs(SDeliverys.tToolData) do
            SDeliverys:Draw3D2DSphere(t.vecPos, 60, SDeliverys:GetColor("blue_bg1"), 2000, 30)
        end

	end

    if LocalPlayer():IsOnDelivery() then
        SDeliverys:Draw3D2DSphere(LocalPlayer():GetDeliveryPoint(), 60, SDeliverys:GetColor("blue_bg1"), 1500, 30)
    end
		
end)]=])
A("addons/sunseteasy_livreur/lua/","sdeliverys/client/cl_interfaces.lua",[=[
-- Open the tool config menu
function SDeliverys:OpenToolMenu(vecPos)

    if not isvector(vecPos) then return end
	if not SDeliverys.Config.AdminRanks[LocalPlayer():GetUserGroup()] then return end

    if IsValid(self.vToolMenu) then
        self.vToolMenu:Remove()
    end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(400), RY(180))
    vFrame:Center()
    vFrame:SetTitle("SunsetEasy - Configuration")
    vFrame:MakePopup()

    vFrame:ActiveOpenAnim(true)
    vFrame:ActiveCloseAnim(true)

    self.vToolMenu = vFrame

    local vTextEntry = vgui.Create("DTextEntry", vFrame)
    vTextEntry:Dock(TOP)
    vTextEntry:DockMargin(RX(15), RY(15), RX(15), RY(5))
    vTextEntry:SetTall(RY(40))
    vTextEntry:SetText("")
    vTextEntry:SetPlaceholderText("Nom du point")
    vTextEntry:SetPlaceholderColor(color_white)
    vTextEntry:SetFont(SDeliverys:Font("Medium", 18))
    vTextEntry:SetTextColor(color_white)
    vTextEntry:SetDrawLanguageID(false)
    function vTextEntry:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("black_bg2"))
        self:DrawTextEntryText(color_white, color_white, color_white)

        draw.SimpleText((#self:GetText() >= 1 and "" or self:GetPlaceholderText()), self:GetFont(), RX(10), h / 2 - RY(1), (#self:GetText() >= 1 and self:GetTextColor() or self:GetPlaceholderColor()), 0, 1)

    end

    local vValidate = vgui.Create("DButton", vFrame)
    vValidate:Dock(BOTTOM)
    vValidate:DockMargin(RX(15), RY(5), RX(15), RY(15))
    vValidate:SetTall(RY(40))
    vValidate:SetText("")
    function vValidate:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("blue_bg1"))
        draw.SimpleText("Valider", SDeliverys:Font("Medium", 18), w / 2, h / 2, color_white, 1, 1)

    end
    function vValidate:DoClick()

        local sPointName = vTextEntry:GetText()
        if not isstring(sPointName) or #sPointName < 1 then return end

        net.Start("SDeliverys:ActionsMenu")
            net.WriteUInt(1, 8)
            net.WriteString(sPointName)
            net.WriteVector(vecPos)
        net.SendToServer()

    end

end

-- Open the main menu
function SDeliverys:OpenMainMenu(bNoAnim)

    bNoAnim = bNoAnim or false
	if not SDeliverys.Config.DeliveryJobs[team.GetName(LocalPlayer():Team())] then return end

    if IsValid(self.vMainMenu) then
        self.vMainMenu:Remove()
    end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(400), RY(400))
    vFrame:Center()
    vFrame:SetTitle("SunsetEasy - Livraisons")
    vFrame:MakePopup()
    vFrame.tPanels = {}
    function vFrame:CustomPaint(w, h)

        draw.SimpleText(("Bonjour à vous %s"):format(LocalPlayer():Nick()), SDeliverys:Font("Bold", 22), w / 2, RY(80), color_white, 1, 1)

        draw.DrawText("Nous vous souhaitons la bienvenue dans notre\nentreprise de livraison.", SDeliverys:Font("Medium", 20), w / 2, RY(105), color_white, 1, 1)
        draw.DrawText("Nous proposons des misssions de livraison simple\navec une bonne prime à la clé.", SDeliverys:Font("Medium", 20), w / 2, RY(150), color_white, 1, 1)
        draw.DrawText("A vous de faire du bon boulot", SDeliverys:Font("Bold", 22), w / 2, RY(205), color_white, 1, 1)

    end
    function vFrame:Clear()

        for i, v in ipairs(self.tPanels) do
            if IsValid(v) then
                v:Remove()
            end
        end

    end

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vMainMenu = vFrame

    local iAmountPrime = (LocalPlayer():GetMissionWinning() or 0)
    if LocalPlayer():CanReceiveMoney() and iAmountPrime ~= 0 then
        
        local vMoneyButton = vgui.Create("DButton", vFrame)
        vMoneyButton:Dock(BOTTOM)
        vMoneyButton:DockMargin(RX(15), RY(5), RX(15), RY(15))
        vMoneyButton:SetTall(RY(40))
        vMoneyButton:SetText("")
        function vMoneyButton:Paint(w, h)
    
            draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("green_bg2"))
            draw.SimpleText(("Recupèrer ma prime (%s)"):format(DarkRP.formatMoney(iAmountPrime)), SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 20), w / 2, h / 2, color_white, 1, 1)  
    
        end
        function vMoneyButton:DoClick()
    
            net.Start("SDeliverys:ActionsMenu")
                net.WriteUInt(3, 8)
            net.SendToServer()
    
        end

        vFrame.tPanels[#vFrame.tPanels + 1] = vMoneyButton

    end 

    local vTakeMission = vgui.Create("DButton", vFrame)
    vTakeMission:Dock(BOTTOM)
    vTakeMission:DockMargin(RX(15), RY(5), RX(15), RY((iAmountPrime ~= 0 and 5 or 20)))
    vTakeMission:SetTall(RY(40))
    vTakeMission:SetText("")
    function vTakeMission:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("blue_bg1"))
        draw.SimpleText("Prendre une mission", SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 20), w / 2, h / 2, color_white, 1, 1)  

    end
    function vTakeMission:DoClick()

        net.Start("SDeliverys:ActionsMenu")
            net.WriteUInt(2, 8)
        net.SendToServer()

    end

    vFrame.tPanels[#vFrame.tPanels + 1] = vTakeMission

    local vStoreButton = vgui.Create("DButton", vFrame)
    vStoreButton:Dock(BOTTOM)
    vStoreButton:DockMargin(RX(15), RY(5), RX(15), RY(5))
    vStoreButton:SetTall(RY(40))
    vStoreButton:SetText("")
    function vStoreButton:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("yellow_bg1"))
        draw.SimpleText("Boutique", SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 20), w / 2, h / 2, color_white, 1, 1)  

    end
    function vStoreButton:DoClick()
        SDeliverys:ShowStoreMenu(vFrame)
    end

    vFrame.tPanels[#vFrame.tPanels + 1] = vStoreButton

end

-- Open the store menu
function SDeliverys:ShowStoreMenu(vFrame)

    if not IsValid(vFrame) then return end

    vFrame:Clear()
    vFrame.CustomPaint = nil

    local vScrollList = vgui.Create("DScrollPanel", vFrame)
    vScrollList:Dock(FILL)
    vScrollList:DockMargin(RX(15), RY(15), RX(15), RY(15))
    vScrollList:GetVBar():SetWide(0)

    vFrame.tPanels[#vFrame.tPanels + 1] = vScrollList

    for sBoostId, t in pairs(SDeliverys.Config.ShopConfig) do
        
        local vBoostButton = vgui.Create("DButton", vScrollList)
        vBoostButton:Dock(TOP)
        vBoostButton:DockMargin(0, 0, 0, RY(5))
        vBoostButton:SetTall(RY(40))
        vBoostButton:SetText("")
        function vBoostButton:Paint(w, h)

            draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("black_bg5"))
            draw.SimpleText(t.sName, SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 18), w / 2, h / 2, color_white, 1, 1)  

        end
        function vBoostButton:DoClick()
            SDeliverys:ShowBoostMenu(sBoostId, vFrame)
        end

    end

    local vStoreButton = vgui.Create("DButton", vFrame)
    vStoreButton:Dock(BOTTOM)
    vStoreButton:DockMargin(RX(15), RY(5), RX(15), RY(20))
    vStoreButton:SetTall(RY(40))
    vStoreButton:SetText("")
    function vStoreButton:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("red_bg1"))
        draw.SimpleText("Retourner au menu", SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 20), w / 2, h / 2, color_white, 1, 1)  

    end
    function vStoreButton:DoClick()
        SDeliverys:OpenMainMenu(true)
    end

    vFrame.tPanels[#vFrame.tPanels + 1] = vStoreButton

end

-- Show the boost menu
function SDeliverys:ShowBoostMenu(sBoostId, vFrame)

    if not IsValid(vFrame) then return end
    sBoostId = sBoostId or ""

    vFrame:Clear()
    function vFrame:CustomPaint(w, h)
    local tConfig = SDeliverys.Config.ShopConfig[sBoostId]
    local iBarW = w / tConfig.iMaxLevel - RX(22)

    local iBoostLevel = tonumber(SDeliverys.tLocalData[sBoostId])
    draw.RoundedBox(0, RX(15), RY(70), w - RX(30), RY(50), SDeliverys:GetColor("black_bg6"))

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, RX(25) + (i - 1) * (iBarW + 10), RY(80), iBarW, RY(30), SDeliverys:GetColor((iBoostLevel >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), SDeliverys:Font("Bold", 20), RX(25) + (i - 1) * (iBarW + 10) + iBarW / 2, RY(95), color_black, 1, 1)
    end

    draw.RoundedBox(0, RX(15), RY(135), w - RX(30), RY(140), SDeliverys:GetColor("black_bg6"))
    
    local sDescription = SDeliverys:AutoWrapText(tConfig.sDesc, w - RX(120), SDeliverys:Font("Bold", 20), 5)
    draw.DrawText(sDescription, SDeliverys:Font("Bold", 20), RX(30), RY(150), color_white, 0, 1)

    end

    local tBoost = SDeliverys.Config.ShopConfig[sBoostId]
    if not tBoost then return end

    local vBuyButton = vgui.Create("DButton", vFrame)
    vBuyButton:Dock(BOTTOM)
    vBuyButton:DockMargin(RX(15), RY(5), RX(15), RY(20))
    vBuyButton:SetTall(RY(40))
    vBuyButton:SetText("")
    function vBuyButton:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("blue_bg1"))
        draw.SimpleText(("Acheter - %s sunCoins"):format(tBoost.iCoinsPrice), SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 20), w / 2, h / 2, color_white, 1, 1)  

    end
    function vBuyButton:DoClick()

        net.Start("SDeliverys:ActionsMenu")
            net.WriteUInt(4, 8)
            net.WriteString(sBoostId)
        net.SendToServer()

    end
    
    vFrame.tPanels[#vFrame.tPanels + 1] = vBuyButton    

    local vReturnButton = vgui.Create("DButton", vFrame)
    vReturnButton:Dock(BOTTOM)
    vReturnButton:DockMargin(RX(15), RY(5), RX(15), RY(5))
    vReturnButton:SetTall(RY(40))
    vReturnButton:SetText("")
    function vReturnButton:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, SDeliverys:GetColor("red_bg1"))
        draw.SimpleText("Retourner au menu", SDeliverys:Font((self:IsHovered() and "Bold" or "Medium"), 20), w / 2, h / 2, color_white, 1, 1)  

    end
    function vReturnButton:DoClick()
        SDeliverys:ShowStoreMenu(vFrame)
    end

    vFrame.tPanels[#vFrame.tPanels + 1] = vReturnButton

end]=])
A("addons/sunseteasy_livreur/lua/","sdeliverys/client/cl_network.lua",[=[
SDeliverys.tLocalData = SDeliverys.tLocalData or {}
SDeliverys.tToolData = SDeliverys.tToolData or {}

-- When a player do a action with the menu
net.Receive("SDeliverys:ActionsMenu", function()

    local iAction = net.ReadUInt(8)
    if iAction == 1 then
        
        if IsValid(SDeliverys.vToolMenu) then
            SDeliverys.vToolMenu:CustomRemove()
        end

        if IsValid(SDeliverys.vMainMenu) then
            SDeliverys.vMainMenu:CustomRemove()
        end

    elseif iAction == 2 then
        SDeliverys:OpenMainMenu(net.ReadBool() or false)
    elseif iAction == 3 then

        local tPlayerData = net.ReadTable()
        SDeliverys.tLocalData = tPlayerData

    elseif iAction == 4 then

        local tToolConfig = net.ReadTable()
        SDeliverys.tToolData = tToolConfig

    elseif iAction == 5 then

        local sBoostId = net.ReadString()

        if IsValid(SDeliverys.vMainMenu) then
            SDeliverys.vMainMenu:Remove()
        end

        SDeliverys:OpenMainMenu(true)
        SDeliverys:ShowBoostMenu(sBoostId, SDeliverys.vMainMenu)

    end

end)]=])
A("addons/sunseteasy_livreur/lua/","sdeliverys/libraries/localnwvars.lua",[=[
-- LocalNWVar - Allowing you to use NWVars but local to a player
-- You can use this library for variables you want to network only to a single player (hunger, stamina...)
-- Made by Wasied :)
LocalNWVars = LocalNWVars or {}
LocalNWVars.tTypes = LocalNWVars.tTypes or {}
LocalNWVars.tValues = LocalNWVars.tValues or {}

local PLAYER = FindMetaTable("Player")

-- Callbacks depending on the type of the var we want to send
-- Don't hesitate to issue/PR to add new types :)
local tCallbacks = {
    ["string"] = {
        fcWrite = function(s) net.WriteString(s) end,
        fcRead = function() return net.ReadString() end
    },
    ["number"] = {
        fcWrite = function(i) net.WriteInt(i, 32) end, -- since we don't know what the value will be, use 32 bits by default
        fcRead = function() return net.ReadInt(32) end
    },
    ["boolean"] = {
        fcWrite = function(b) net.WriteBool(b) end,
        fcRead = function() return net.ReadBool() end
    },
    ["table"] = {
        fcWrite = function(t) net.WriteTable(t) end,
        fcRead = function() return net.ReadTable() end
    },
    ["Vector"] = {
        fcWrite = function(v) net.WriteVector(v) end,
        fcRead = function() return net.ReadVector() end
    },
    ["Angle"] = {
        fcWrite = function(a) net.WriteAngle(a) end,
        fcRead = function() return net.ReadAngle() end
    },
    ["Entity"] = {
        fcWrite = function(e) net.WriteEntity(e) end,
        fcRead = function() return net.ReadEntity() end
    },
    ["Player"] = {
        fcWrite = function(p) net.WritePlayer(p) end,
        fcRead = function() return net.ReadPlayer() end
    },
    ["Vehicle"] = {
        fcWrite = function(e) net.WriteEntity(e) end,
        fcRead = function() return net.ReadEntity() end
    },
    ["nil"] = { -- Reset a variable
        fcWrite = function() end,
        fcRead = function() end
    }
}

--[[ SERVER-SIDE ]]--
if SERVER then

    -- Network register
    util.AddNetworkString("LocalNWVar:RegisterType")
    util.AddNetworkString("LocalNWVar:Update")

    -- Set the value of a variable
    function PLAYER:SetLocalNWVar(sVarName, xValue)

        if not IsValid(self) then return end

        if not isstring(sVarName) then
            return false, Error(("[LocalNWVar] %s is not an valid LocalNWVar name"):format(sVarName))
        end

        local sType = type(xValue)
        if not tCallbacks[sType] or not isfunction(tCallbacks[sType].fcWrite) then
            return false, Error(("[LocalNWVar] %s is not an valid LocalNWVar type"):format(sType))
        end

        LocalNWVars.tTypes[self] = LocalNWVars.tTypes[self] or {}
        LocalNWVars.tValues[self] = LocalNWVars.tValues[self] or {}

        -- Tell to the client that the network callback has changed for this var
        if LocalNWVars.tTypes[self][sVarName] ~= sType then

            net.Start("LocalNWVar:RegisterType")
                net.WriteString(sVarName)
                net.WriteString(sType)
            net.Send(self)

        end

        -- Update the var with the good network callback
        net.Start("LocalNWVar:Update")
            net.WriteString(sVarName)
            tCallbacks[sType].fcWrite(xValue)
        net.Send(self)

        -- Register the type to avoid registering every time the value has changed
        LocalNWVars.tTypes[self][sVarName] = (sType ~= "nil" and sType or nil)
        LocalNWVars.tValues[self][sVarName] = xValue

        hook.Run("OnLocalNWVarChanged", self, sVarName, xValue)

    end

--[[ CLIENT-SIDE ]]--
else

    -- Update types cache when a var has changed its type
    net.Receive("LocalNWVar:RegisterType", function()
        LocalNWVars.tTypes[net.ReadString()] = net.ReadString()
    end)

    -- Receive the new value for a var and update it
    net.Receive("LocalNWVar:Update", function()

        local sVarName = net.ReadString()
        if not isstring(LocalNWVars.tTypes[sVarName]) then return end

        local sType = LocalNWVars.tTypes[sVarName]
        local tNetCallback = tCallbacks[sType]

        if not istable(tNetCallback) then
            return false, Error(("[LocalNWVar] %s is not an valid LocalNWVar type"):format(sType))
        end

        if not isfunction(tNetCallback.fcRead) then return end

        local xValue = tNetCallback.fcRead()
        LocalNWVars.tValues[sVarName] = xValue

        if xValue == nil then
            LocalNWVars.tTypes[sVarName] = nil
        end

        hook.Run("OnLocalNWVarChanged", sVarName, xValue)

    end)

end

--[[ SHARED-SIDE ]]--

-- Get the value from a variable name
function PLAYER:GetLocalNWVar(sVarName, xFallback)

    if not isstring(sVarName) then return xFallback end

    local tValues = LocalNWVars.tValues
    if SERVER then tValues = tValues[self] end

    if tValues and tValues[sVarName] ~= nil then
        return tValues[sVarName]
    end

    return xFallback

end]=])
A("addons/sunseteasy_livreur/lua/","sdeliverys/sh_config.lua",[=[
-- Admin Ranks who can configurate the deliverys points
SDeliverys.Config.AdminRanks = {

    ["superadmin"] = true,
    ["owner"] = true

}

-- Winning per mission
SDeliverys.Config.MissionWinning = 8000

-- Max missions a player can do
SDeliverys.Config.MaxMissions = 5

-- Distance MINIMALE (en unités source) entre le point courant et le prochain
-- point de livraison. Évite que le prochain point soit collé à l'ancien (le
-- joueur enchaînait deux livraisons à quelques mètres = trop rapide / abus).
-- Le prochain point est tiré en priorité parmi les points "assez loin" ET pas
-- encore faits ; si aucun point n'est assez loin (carte avec peu de points ou
-- tous proches), on retombe sur le comportement normal pour ne jamais bloquer.
-- ~1 unité = ~1,9 cm. À ajuster selon la taille de ta map (0 = désactivé).
SDeliverys.Config.MinNextPointDistance = 3000

-- Objects who can be delivered
SDeliverys.Config.DeliveryObjects = {
    "PS5",
    "Ordinateur",
    "Macbook",
    "iPad",
    "Téléphone",
    "Matelas",
    "Smartwatch",
    "Drone",
    "Écouteurs Bluetooth",
    "Tablette Graphique",
    "Caméra 4K",
    "Enceinte Connectée",
    "Télévision 4K",
    "PC Gaming",
    "Casque VR",
    "Console Xbox",
    "Clavier Mécanique",
    "Souris Gamer",
    "Router WiFi",
    "Moniteur Gaming",
    "Imprimante 3D",
    "Projecteur Vidéo",
    "Barre de Son",
    "Lecteur Blu-Ray",
    "Home Cinéma",
    "Appareil Photo Numérique",
    "Powerbank",
    "Chargeur Rapide",
    "Lampes LED Connectées",
    "Thermostat Intelligent",
    "Balance Connectée",
    "Aspirateur Robot",
    "Montre Luxe",
    "Coffret Cadeau",
    "Paire de Lunettes de Soleil",
    "Sac à Dos",
    "Chaussures de Sport",
    "Livre Collector",
    "Vinyle",
    "Clé USB",
    "Disque Dur Externe",
    "Carte Graphique",
    "Processeur",
    "Ram DDR5",
    "Casque Audio Hi-Fi",
    "Microphone Studio",
    "Mixeur Électrique",
    "Réfrigérateur Intelligent",
    "Machine à Café",
    "Cuisinière à Induction"
}


-- Jobs who can delivering
SDeliverys.Config.DeliveryJobs = {
    ["Livreur"] = true
}

-- Tablet Shop configuration
SDeliverys.Config.ShopConfig = {
    
    ["boost_resell"] = {
        bIsBoost = true,
        sName = "Meilleur rentabilité",
        sDesc = "Augmente votre prime de livraison après chaque livraison effectuée. Plus vous livrez, plus vous gagnez !",
        iCoinsPrice = 500,
        iMaxLevel = 3,
        iBoostPerLevel = 0.25
    },

}]=])
A("addons/sunseteasy_livreur/lua/","sdeliverys/sh_constants.lua",[=[
SDeliverys.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

SDeliverys.Constants["cColors"] = {

	["white"] = color_white,

	["black_bg1"] = Color(20, 20, 20),
	["black_bg2"] = Color(40, 40, 40),
	["black_bg3"] = Color(50, 50, 50),

	["gray_bg1"] = Color(187, 185, 185),

	["black_bg4"] = Color(27, 28, 37),
    ["black_bg5"] = Color(19, 21, 29),
    ["black_bg6"] = Color(11, 12, 19),
    ["black_bg7"] = Color(23, 25, 44),

	["red_bg1"] = Color(192, 57, 43),
	["red_bg2"] = Color(128, 23, 11),

	["blue_bg1"] = Color(21, 152, 240),
	["blue_bg2"] = Color(13, 102, 180),

	["green_bg1"] = Color(46, 179, 25),
	["green_bg2"] = Color(30, 110, 18),
	["green_bg3"] = Color(25, 105, 13),

	["yellow_bg1"] = Color(202, 163, 8),
	["yellow_bg2"] = Color(158, 128, 8),

    ["armory_blue"] = Color(0, 63, 255),
    ["armory_green"] = Color(19, 246, 0)

}

-- Query allowed types
SDeliverys.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}]=])
A("addons/sunseteasy_livreur/lua/","sdeliverys/shared/sh_functions.lua",[=[
-- Get a const from the table MKPoliceS.Constants
function SDeliverys:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not SDeliverys.Constants[sCategoryName] then
        return false, error("SDeliverys.Constants[sCategory] is not a valid category")
    end

    return SDeliverys.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table SDeliverys.Utils
function SDeliverys:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return SDeliverys:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table SDeliverys.Constants
function SDeliverys:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return SDeliverys.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table SDeliverys.Constants
function SDeliverys:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return SDeliverys.Constants["cColors"][sColorName]

end

-- Find the NPC of delivery
function SDeliverys:FindNPC()

    for _, eEnt in ipairs(ents.FindByClass("sdeliverys_npc")) do
        return eEnt
    end

    return false

end

-- Find a package by his unique id
function SDeliverys:GetPackageByID(sConfigId)

    if not isstring(sConfigId) then
        return false, error("sConfigId is not valid string")
    end

    local tConfig = SDeliverys.Config.ShopConfig
    for sId, t in pairs(tConfig) do
        if sId == sConfigId then return t end
    end

    return false

end]=])
A("addons/sunseteasy_livreur/lua/","sdeliverys/shared/sh_meta.lua",[=[
local PLAYER = FindMetaTable("Player")

-- Get the current statut of the delivery mission
function PLAYER:IsOnDelivery()
    return self:GetLocalNWVar("SDeliverys:IsDelivering", false)
end

-- Get the current stage of the delivery mission
function PLAYER:GetDeliveryStage()
    return self:GetLocalNWVar("SDeliverys:DeliveryStage", 0)
end

-- Get the current point name of the delivery mission
function PLAYER:GetDeliveryPointName()
    return self:GetLocalNWVar("SDeliverys:DeliveryPointName", "Concesionnaire")
end

-- Get the current point position of the delivery mission
-- La position est réseautée en string ("x y z") car le type Vector n'est pas
-- supporté par toutes les versions de la lib LocalNWVar (conflit entre addons).
-- On reconvertit ici en Vector. Reste compatible si jamais c'est déjà un Vector.
-- SUNSET PERF 22/12/2026 : texte -> Vector gardé (lu à chaque image et à chaque tick en livraison) ;
-- une entrée par point de livraison configuré. Ne jamais modifier le Vector rendu.
local tPointsLus = {}
function PLAYER:GetDeliveryPoint()

    local xValue = self:GetLocalNWVar("SDeliverys:DeliveryPoint", nil)

    if isvector(xValue) then return xValue end

    if isstring(xValue) then
        local vecLu = tPointsLus[xValue]
        if vecLu then return vecLu end
        local x, y, z = xValue:match("(-?[%d%.]+)%s+(-?[%d%.]+)%s+(-?[%d%.]+)")
        if x then
            vecLu = Vector(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0)
            tPointsLus[xValue] = vecLu
            return vecLu
        end
    end

    return Vector(0, 0, 0)

end

-- Get the current name of the package to deliver
function PLAYER:GetDeliveryPackage()
    return self:GetLocalNWVar("SDeliverys:DeliveryPackage", "Voiture")
end

-- Get the max missions a player can do
function PLAYER:GetMaxMissions()
    return self:GetLocalNWVar("SDeliverys:MaxMissions", 3)
end

-- Get the current amount of money the player win
function PLAYER:GetMissionWinning()
    return self:GetLocalNWVar("SDeliverys:MissionWinning", 0)
end

-- Get if the player can receive his money
function PLAYER:CanReceiveMoney()
    return self:GetLocalNWVar("SDeliverys:CanReceiveMoney", false)
end

if SERVER then
    
    -- Set the current statut of the delivery mission
    function PLAYER:SetOnDelivery(bValue)
        self:SetLocalNWVar("SDeliverys:IsDelivering", bValue)
    end

    -- Set the current stage of the delivery mission
    function PLAYER:SetDeliveryStage(iValue)
        self:SetLocalNWVar("SDeliverys:DeliveryStage", iValue)
    end

    -- Set the current point name of the delivery mission
    function PLAYER:SetDeliveryPointName(sValue)
        self:SetLocalNWVar("SDeliverys:DeliveryPointName", sValue)
    end

    function PLAYER:SetDeliveryPoint(vecValue)

        -- Les points sont stockés en JSON : une position peut revenir sous forme
        -- de string "[x y z]" ou de table. On la reconvertit en Vector si besoin.
        if isstring(vecValue) then
            local clean = vecValue:gsub("[%[%],]", " ")
            local x, y, z = clean:match("(-?[%d%.]+)%s+(-?[%d%.]+)%s+(-?[%d%.]+)")
            if x then
                vecValue = Vector(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0)
            else
                vecValue = Vector(0, 0, 0)
            end
        elseif istable(vecValue) then
            local x = tonumber(vecValue.x or vecValue[1] or 0) or 0
            local y = tonumber(vecValue.y or vecValue[2] or 0) or 0
            local z = tonumber(vecValue.z or vecValue[3] or 0) or 0
            vecValue = Vector(x, y, z)
        end

        if not isvector(vecValue) then
            vecValue = Vector(0, 0, 0)
        end

        -- On réseau la position en STRING via LocalNWVar : le type Vector n'est PAS
        -- garanti d'exister dans la version active de la lib (selon l'ordre de
        -- chargement des addons => erreur "Vector is not an valid LocalNWVar type").
        -- Le type string est toujours supporté ; le getter la reconvertit en Vector.
        self:SetLocalNWVar("SDeliverys:DeliveryPoint", ("%.3f %.3f %.3f"):format(vecValue.x, vecValue.y, vecValue.z))
    end



    -- Set the current name of the package to deliver
    function PLAYER:SetDeliveryPackage(sValue)
        self:SetLocalNWVar("SDeliverys:DeliveryPackage", sValue)
    end

    -- Set the max missions a player can do
    function PLAYER:SetMaxMissions(iValue)
        self:SetLocalNWVar("SDeliverys:MaxMissions", iValue)
    end

    -- Set the current amount of money the player win
    function PLAYER:SetMissionWinning(iValue)
        self:SetLocalNWVar("SDeliverys:MissionWinning", iValue)
    end

    -- Set if the player can receive his money
    function PLAYER:SetCanReceiveMoney(bValue)
        self:SetLocalNWVar("SDeliverys:CanReceiveMoney", bValue)
    end

end]=])
A("addons/sunseteasy_marketplace/lua/","sunseteasy_marketplace/cl_menu.lua",[=[
--[[
    SunsetEasyRP - Marketplace
    Menu DHTML (theme Sunset F4)

    Onglets : BOUTIQUE (catalogue + demandes par produit) / MES DEMANDES.
    Le demandeur propose un montant en $ contre un produit. Un preneur clique
    "Acheter" : transaction instantanee (ses sunCoins -> le produit au demandeur,
    le $ au preneur).

    Pattern F4 / Zone GF : HTML/CSS/JS en long-string, payload pousse en chunks
    via QueueJavascript, bridge JS->Lua "gmod.*".

    Clients 32 bits (ou "sunset_ui_lua 1") : meme menu en Lua pur avec le kit
    SunsetUI, dans cl_menu_lua.lua (choisi par Marketplace:OpenMenu).
]]--

Marketplace = Marketplace or {}

local tUISounds = {
    ["click"] = "garrysmod/ui_click.wav",
    ["hover"] = "garrysmod/ui_hover.wav",
}

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
  --bg0:#0a0d1c;--bg1:#0f1326;--bg2:#151a33;
  --card:rgba(255,255,255,.035);--card2:rgba(255,255,255,.07);
  --stroke:rgba(255,255,255,.08);--stroke2:rgba(255,255,255,.16);
  --txt:#eef0ff;--muted:#9aa0c3;--muted2:#6e7494;
  --acc1:#ffb155;--acc2:#ff7a48;--acc3:#ff4d6d;
  --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
  --green:#2ee6a8;--red:#ff5d6c;--gold:#ffc24b;--blue:#5b8cff;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 52, 100vw / 82))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:transparent;display:flex;align-items:center;justify-content:center}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit;cursor:pointer;border:none;background:none;color:inherit}
input{font-family:inherit}

#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at 50% 40%,rgba(10,13,28,.62),rgba(4,6,14,.88));opacity:0;animation:dimIn .3s ease forwards}
@keyframes dimIn{to{opacity:1}}
#win{position:relative;z-index:1;width:74rem;height:47rem;display:flex;border-radius:1.2rem;overflow:hidden;background:linear-gradient(160deg,#141a36 0%,#0d1024 55%,#120f22 100%);border:1px solid var(--stroke);box-shadow:0 2.5rem 6rem rgba(0,0,0,.65);animation:popIn .35s cubic-bezier(.2,.85,.3,1.1) forwards}
@keyframes popIn{0%{opacity:0;transform:scale(.94)}100%{opacity:1;transform:scale(1)}}
#win:before{content:'';position:absolute;width:30rem;height:30rem;left:-12rem;top:-14rem;background:radial-gradient(circle,rgba(255,122,72,.16),transparent 65%);pointer-events:none}
#win:after{content:'';position:absolute;width:34rem;height:34rem;right:-14rem;bottom:-16rem;background:radial-gradient(circle,rgba(120,80,255,.12),transparent 65%);pointer-events:none}
body.closing #dim{animation:dimOut .22s ease forwards}
body.closing #win{animation:popOut .22s ease forwards}
@keyframes dimOut{to{opacity:0}}
@keyframes popOut{to{opacity:0;transform:scale(.95)}}

/* ---------- Sidebar ---------- */
#side{width:16.5rem;flex-shrink:0;background:rgba(7,9,20,.55);border-right:1px solid var(--stroke);display:flex;flex-direction:column;padding:1.2rem;position:relative;z-index:2}
#brand{display:flex;flex-direction:column;align-items:center;gap:.45rem;padding:.2rem .2rem .9rem;border-bottom:1px solid var(--stroke)}
#brand .logo{width:12rem;height:3.8rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;overflow:hidden}
#brand .logo img{width:100%;height:100%;object-fit:cover}
#brand .logo #brandIco{display:none}
#brand .logo.noimg{width:3.2rem;height:3.2rem;border-radius:.9rem;background:var(--grad);box-shadow:0 .4rem 1.2rem rgba(255,99,79,.4)}
#brand .logo.noimg #brandIco{display:flex}
#brand .logo svg{width:1.7rem;height:1.7rem;color:#fff}
#brand b{display:block;font-size:1.05rem;font-weight:800;letter-spacing:.18em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
#tabs{margin-top:1.1rem;display:flex;flex-direction:column;gap:.35rem}
.tab{display:flex;align-items:center;gap:.8rem;padding:.8rem .9rem;border-radius:.7rem;color:var(--muted);font-weight:800;font-size:.8rem;letter-spacing:.08em;text-transform:uppercase;cursor:pointer;transition:all .15s ease}
.tab svg{width:1.05rem;height:1.05rem}
.tab span{white-space:nowrap;overflow:hidden;text-overflow:ellipsis;line-height:1.25}
.tab:hover{color:var(--txt);background:var(--card2)}
.tab.on{color:#fff;background:var(--grad);box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35)}
.tab .pill{margin-left:auto;background:rgba(255,255,255,.14);color:#fff;border-radius:1rem;font-size:.62rem;padding:.12rem .5rem;font-weight:800}
.tab.on .pill{background:rgba(0,0,0,.22)}
#bottom{margin-top:auto;display:flex;flex-direction:column;gap:.6rem;padding-top:1rem;border-top:1px solid var(--stroke)}
#wallet,#walletCoins{background:var(--card);border:1px solid var(--stroke);border-radius:.9rem;padding:.85rem .9rem}
#wallet .lab,#walletCoins .lab{font-size:.62rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2)}
#wallet .val,#walletCoins .val{font-size:1.25rem;font-weight:800;margin-top:.2rem}
#wallet .val{color:var(--green)}
#walletCoins .val{color:var(--gold)}
#closeBtn{width:100%;display:flex;align-items:center;justify-content:center;gap:.6rem;padding:.8rem;border-radius:.7rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:800;font-size:.8rem;letter-spacing:.12em;text-transform:uppercase;transition:all .15s ease}
#closeBtn:hover{background:rgba(255,93,108,.14);color:var(--red);border-color:rgba(255,93,108,.45)}
#closeBtn svg{width:.95rem;height:.95rem}

/* ---------- Main ---------- */
#main{flex:1;min-width:0;display:flex;flex-direction:column;position:relative;z-index:1}
#top{height:4.6rem;flex-shrink:0;display:flex;align-items:center;gap:1rem;padding:0 1.5rem;border-bottom:1px solid var(--stroke);background:rgba(255,255,255,.015)}
#backBtn{display:none;align-items:center;justify-content:center;width:2.3rem;height:2.3rem;border-radius:.6rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted)}
#backBtn.show{display:flex}
#backBtn:hover{color:var(--txt);border-color:var(--stroke2)}
#tabTitle{font-size:1.3rem;font-weight:800;letter-spacing:.04em;text-transform:uppercase;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#tabSub{margin-left:auto;font-size:.74rem;color:var(--muted2);font-weight:800;letter-spacing:.12em;text-transform:uppercase;white-space:nowrap}
#content{flex:1;min-height:0;overflow-y:auto;overflow-x:hidden;padding:1.2rem 1.5rem;position:relative}
::-webkit-scrollbar{width:.45rem;height:.45rem}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.12);border-radius:1rem}
::-webkit-scrollbar-thumb:hover{background:rgba(255,255,255,.25)}
.fadeIn{animation:fade .25s ease}
@keyframes fade{from{opacity:0;transform:translateY(.4rem)}to{opacity:1;transform:translateY(0)}}

/* ---------- Catalogue ---------- */
.grid{display:grid;grid-template-columns:repeat(3,1fr);gap:1rem;margin-bottom:1.1rem}
.prod{background:var(--card);border:1px solid var(--stroke);border-radius:1rem;padding:1.1rem;display:flex;flex-direction:column;cursor:pointer;transition:all .15s ease}
.prod:hover{border-color:transparent;box-shadow:0 0 0 2px var(--acc2),0 .6rem 1.6rem rgba(255,99,79,.25);transform:translateY(-.25rem)}
.prod .ico{width:3rem;height:3rem;border-radius:.8rem;background:var(--card2);border:1px solid var(--stroke);display:flex;align-items:center;justify-content:center;color:var(--acc2);margin-bottom:.8rem}
.prod .ico svg{width:1.5rem;height:1.5rem}
.prod b{font-size:1.02rem;font-weight:800}
.prod .pdesc{font-size:.76rem;color:var(--muted);font-weight:600;margin-top:.2rem;flex:1}
.prod .cost{margin-top:.7rem;font-size:.78rem;font-weight:800;color:var(--gold)}
.prod .cnt{margin-top:.5rem;display:flex;align-items:center;gap:.45rem;font-size:.72rem;font-weight:800;letter-spacing:.04em;color:var(--muted2)}
.prod .cnt em{font-style:normal;color:var(--acc2)}

/* ---------- Filtres categories ---------- */
#catbar{position:sticky;top:-1.2rem;z-index:5;display:flex;flex-wrap:wrap;gap:.5rem;padding:1.2rem 0 .9rem;margin:-1.2rem 0 .5rem;background:rgba(13,16,36,.97)}
.chip{display:inline-flex;align-items:center;gap:.45rem;padding:.5rem .9rem;border-radius:.6rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:800;font-size:.74rem;letter-spacing:.04em;text-transform:uppercase;cursor:pointer;transition:all .15s ease}
.chip svg{width:.95rem;height:.95rem}
.chip:hover{color:var(--txt);border-color:var(--stroke2)}
.chip.on{color:#fff;background:var(--grad);border-color:transparent;box-shadow:0 .3rem 1rem rgba(255,99,79,.3)}
.chip .cb{background:rgba(255,255,255,.16);color:#fff;border-radius:1rem;font-size:.62rem;padding:.08rem .42rem;font-weight:800;line-height:1.4}
.chip.on .cb{background:rgba(0,0,0,.22)}

/* ---------- Offres ---------- */
.bar{display:flex;align-items:center;gap:1rem;margin-bottom:1rem}
.bar .ttl{display:flex;align-items:center;gap:.7rem}
.bar .ttl .ico{width:2.4rem;height:2.4rem;border-radius:.7rem;background:var(--card2);border:1px solid var(--stroke);display:flex;align-items:center;justify-content:center;color:var(--acc2)}
.bar .ttl b{font-size:1.05rem;font-weight:800}
.bar .ttl span{display:block;font-size:.72rem;color:var(--muted);font-weight:600}
.btnNew{margin-left:auto;display:flex;align-items:center;gap:.5rem;padding:.7rem 1.3rem;border-radius:.7rem;font-weight:800;font-size:.78rem;letter-spacing:.06em;text-transform:uppercase;background:var(--grad);color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.3);transition:all .15s ease}
.btnNew:hover{filter:brightness(1.08);transform:translateY(-.1rem)}
.btnNew svg{width:1rem;height:1rem}

.offer{display:flex;align-items:center;gap:1rem;padding:.85rem 1.1rem;background:var(--card);border:1px solid var(--stroke);border-radius:.9rem;margin-bottom:.55rem}
.offer.mineRow{border-color:rgba(255,122,72,.35);background:rgba(255,122,72,.07)}
.offer.goneRow{opacity:.6}
.offer .av{width:2.3rem;height:2.3rem;border-radius:50%;background:var(--grad);display:flex;align-items:center;justify-content:center;font-weight:800;font-size:.82rem;color:#fff;flex-shrink:0}
.offer .who{flex:1;min-width:0}
.offer .who b{display:block;font-size:.92rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.offer .who span{display:block;font-size:.74rem;color:var(--muted);font-weight:600;margin-top:.05rem}
.offer .price{text-align:right;flex-shrink:0}
.offer .price b{display:block;font-size:1.05rem;font-weight:800;color:var(--green)}
.offer .price span{display:block;font-size:.66rem;color:var(--muted2);font-weight:800;letter-spacing:.1em;text-transform:uppercase}
.badge{display:inline-flex;align-items:center;gap:.4rem;padding:.4rem .75rem;border-radius:.5rem;font-size:.7rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase;flex-shrink:0;white-space:nowrap}
.badge.mine{background:rgba(255,122,72,.16);color:var(--acc2)}
.badge.staff{background:rgba(110,116,148,.18);color:var(--muted)}
.btnAct{padding:.6rem 1.2rem;border-radius:.6rem;font-weight:800;font-size:.76rem;letter-spacing:.04em;text-transform:uppercase;transition:all .15s ease;flex-shrink:0;border:1px solid transparent}
.btnBuy{background:transparent;border-color:rgba(46,230,168,.5);color:var(--green)}
.btnBuy:hover{background:rgba(46,230,168,.14)}
.btnCancel{background:transparent;border-color:rgba(255,93,108,.45);color:var(--red)}
.btnCancel:hover{background:rgba(255,93,108,.14)}

.emptyBox{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.7rem;color:var(--muted2);font-size:.88rem;font-weight:600;padding:3rem 0;text-align:center}
.emptyBox svg{width:2.4rem;height:2.4rem;opacity:.4}
.secTitle{font-size:.68rem;font-weight:800;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2);margin:.2rem .2rem .7rem}

/* ---------- Modale nouvelle demande ---------- */
#ov{position:absolute;left:0;top:0;right:0;bottom:0;z-index:10;display:none;align-items:center;justify-content:center;background:rgba(5,7,16,.82)}
#ov.show{display:flex;animation:fade .2s ease}
#box{width:34rem;background:linear-gradient(160deg,#161c3a,#0d1024);border:1px solid var(--stroke2);border-radius:1.2rem;padding:1.7rem;box-shadow:0 2rem 5rem rgba(0,0,0,.6)}
#box h3{text-align:center;font-size:1.3rem;font-weight:800;margin-bottom:.25rem}
#box .psub{text-align:center;font-size:.82rem;color:var(--muted);font-weight:600;margin-bottom:1.3rem}
.field{margin-bottom:1rem}
.field label{display:block;font-size:.68rem;font-weight:800;letter-spacing:.12em;text-transform:uppercase;color:var(--muted2);margin-bottom:.45rem}
.field input{width:100%;background:rgba(0,0,0,.28);border:1px solid var(--stroke);border-radius:.6rem;padding:.75rem .9rem;color:var(--txt);font-size:1rem;font-weight:700;outline:none;transition:border .15s ease}
.field input:focus{border-color:var(--acc2)}
.field .hint{font-size:.68rem;color:var(--muted2);font-weight:600;margin-top:.35rem}
#recap{background:var(--card);border:1px solid var(--stroke);border-radius:.7rem;padding:.8rem 1rem;margin-bottom:1.1rem;display:flex;justify-content:space-between;align-items:center;font-size:.85rem;font-weight:700}
#recap .r{color:var(--green);font-weight:800}
#err{color:var(--red);font-size:.78rem;font-weight:700;text-align:center;min-height:1rem;margin-bottom:.6rem}
.row2{display:flex;gap:.8rem}
.row2 button{flex:1;padding:.8rem;border-radius:.65rem;font-weight:800;font-size:.8rem;letter-spacing:.08em;text-transform:uppercase;transition:all .15s ease}
#btnSubmit,#cfSubmit{background:var(--grad);color:#fff;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35)}
#btnSubmit:hover,#cfSubmit:hover{filter:brightness(1.08)}
#btnClose,#cfClose{background:var(--card);border:1px solid var(--stroke);color:var(--muted)}
#btnClose:hover,#cfClose:hover{color:var(--red);border-color:rgba(255,93,108,.4)}

/* ---------- Pop-up de confirmation d'achat ---------- */
#cf{position:absolute;left:0;top:0;right:0;bottom:0;z-index:20;display:none;align-items:center;justify-content:center;background:rgba(5,7,16,.86)}
#cf.show{display:flex;animation:fade .2s ease}
#cfBox{width:32rem;background:linear-gradient(160deg,#161c3a,#0d1024);border:1px solid var(--stroke2);border-radius:1.2rem;padding:1.7rem;box-shadow:0 2rem 5rem rgba(0,0,0,.6)}
#cfBox h3{display:flex;align-items:center;justify-content:center;gap:.55rem;text-align:center;font-size:1.25rem;font-weight:800;margin-bottom:.25rem}
#cfBox h3 svg{width:1.3rem;height:1.3rem;color:var(--acc2)}
.cfRows{margin:1.2rem 0 .9rem}
.cfRow{display:flex;justify-content:space-between;align-items:center;padding:.85rem 1rem;background:var(--card);border:1px solid var(--stroke);border-radius:.7rem;margin-bottom:.6rem}
.cfRow .lab{display:flex;align-items:center;gap:.55rem;font-size:.84rem;font-weight:700;color:var(--muted)}
.cfRow .lab svg{width:1rem;height:1rem}
.cfRow b{font-size:1.1rem;font-weight:800}
.cfRow.spend b{color:var(--gold)}
.cfRow.gain b{color:var(--green)}
.cfWarn{text-align:center;font-size:.74rem;font-weight:700;color:var(--muted2);margin-bottom:1.1rem}

/* ---------- Pop-up d'aide (onboarding) ---------- */
#help{position:absolute;left:0;top:0;right:0;bottom:0;z-index:30;display:none;align-items:center;justify-content:center;background:rgba(5,7,16,.88)}
#help.show{display:flex;animation:fade .2s ease}
#helpBox{width:39rem;max-height:92vh;overflow:auto;background:linear-gradient(160deg,#161c3a,#0d1024);border:1px solid var(--stroke2);border-radius:1.2rem;padding:1.8rem;box-shadow:0 2rem 5rem rgba(0,0,0,.6)}
#helpBox h3{display:flex;align-items:center;justify-content:center;gap:.55rem;text-align:center;font-size:1.35rem;font-weight:800;margin-bottom:.3rem}
#helpBox h3 svg{width:1.4rem;height:1.4rem;color:var(--acc1)}
#helpBox .hsub{text-align:center;font-size:.82rem;color:var(--muted);font-weight:600;margin-bottom:1.4rem}
.hstep{display:flex;gap:.9rem;align-items:flex-start;background:var(--card);border:1px solid var(--stroke);border-radius:.8rem;padding:.9rem 1rem;margin-bottom:.7rem}
.hstep .hi{flex-shrink:0;width:2.3rem;height:2.3rem;border-radius:.6rem;display:flex;align-items:center;justify-content:center;background:rgba(255,122,72,.14);color:var(--acc1);font-weight:900;font-size:1rem}
.hstep .hi svg{width:1.25rem;height:1.25rem}
.hstep .ht{font-size:.85rem;line-height:1.5;color:var(--muted);font-weight:600}
.hstep .ht b{color:var(--txt);font-weight:800;display:block;margin-bottom:.2rem;font-size:.93rem}
.hstep .ht .c1{color:var(--green);font-weight:800}
.hstep .ht .c2{color:var(--gold);font-weight:800}
.hrow{display:flex;align-items:center;justify-content:space-between;margin-top:1.3rem;gap:1rem}
#helpAgain{display:flex;align-items:center;gap:.55rem;font-size:.78rem;font-weight:700;color:var(--muted2);cursor:pointer;transition:color .15s ease}
#helpAgain:hover{color:var(--txt)}
#helpAgain .ck{flex-shrink:0;width:1.15rem;height:1.15rem;border:1.5px solid var(--stroke2);border-radius:.32rem;display:flex;align-items:center;justify-content:center;transition:all .15s ease}
#helpAgain .ck svg{width:.82rem;height:.82rem;opacity:0;color:#fff;transition:opacity .15s ease}
#helpAgain.on .ck{border-color:var(--acc2);background:var(--acc2)}
#helpAgain.on .ck svg{opacity:1}
#helpClose{flex-shrink:0;background:var(--grad);color:#fff;padding:.8rem 1.7rem;border-radius:.65rem;font-weight:800;font-size:.8rem;letter-spacing:.08em;text-transform:uppercase;box-shadow:0 .4rem 1.4rem rgba(255,99,79,.35);transition:filter .15s ease}
#helpClose:hover{filter:brightness(1.08)}
/* bouton "?" dans la barre du haut */
#helpBtn{flex-shrink:0;width:2.2rem;height:2.2rem;border-radius:.55rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);display:flex;align-items:center;justify-content:center;transition:all .15s ease}
#helpBtn:hover{color:var(--acc1);border-color:rgba(255,122,72,.4)}
#helpBtn svg{width:1.2rem;height:1.2rem}
</style>
</head>
<body>
<div id="dim"></div>
<div id="win">
  <div id="side">
    <div id="brand">
      <div class="logo" id="logoBox">
        <img src="__LOGO__" onerror="document.getElementById('logoBox').className='logo noimg';this.style.display='none';">
        <div id="brandIco"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 9l1-5h16l1 5M4 9h16v10a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V9zM9 13h6"/></svg></div>
      </div>
      <b>MARKETPLACE</b>
    </div>
    <div id="tabs">
      <div class="tab on" data-tab="catalog" onclick="setTab('catalog')"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 9l1-5h16l1 5M4 9h16v10a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V9z"/></svg><span>Boutique</span></div>
      <div class="tab" data-tab="market" onclick="setTab('market')"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 6h18M3 12h12M3 18h6"/></svg><span>Marketplace</span><span class="pill" id="pillMarket">0</span></div>
    </div>
    <div id="bottom">
      <div id="wallet">
        <div class="lab">Mon argent</div>
        <div class="val" id="walletVal">0 $</div>
      </div>
      <div id="walletCoins">
        <div class="lab">Mes SunCoins</div>
        <div class="val" id="coinsVal">0</div>
      </div>
      <div class="tab" data-tab="mine" onclick="setTab('mine')"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 11l3 3L22 4M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg><span>Mes demandes</span><span class="pill" id="pillMine">0</span></div>
      <button id="closeBtn" onclick="closeMenu()"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="M6 6l12 12M18 6L6 18"/></svg>Fermer</button>
    </div>
  </div>

  <div id="main">
    <div id="top">
      <button id="backBtn" onclick="goBack()"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="M15 18l-6-6 6-6"/></svg></button>
      <div id="tabTitle">Boutique</div>
      <div id="tabSub"></div>
      <button id="helpBtn" onclick="openHelp()" title="Comment ca marche ?"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M9.1 9a3 3 0 0 1 5.8 1c0 2-3 2.5-3 4M12 17h.01"/></svg></button>
    </div>
    <div id="content"></div>
  </div>

  <div id="ov">
    <div id="box">
      <h3 id="ovTitle">Nouvelle demande</h3>
      <div class="psub" id="ovSub"></div>
      <div class="field">
        <label>Montant propose (argent DarkRP)</label>
        <input id="inPrice" type="text" inputmode="numeric" oninput="recalc()" placeholder="0">
        <div class="hint" id="priceHint"></div>
      </div>
      <div id="recap"><span>Sera debite immediatement</span><span class="r" id="recapVal">0 $</span></div>
      <div id="err"></div>
      <div class="row2">
        <button id="btnClose" onclick="closeOv()">Annuler</button>
        <button id="btnSubmit" onclick="submitOffer()">Deposer la demande</button>
      </div>
    </div>
  </div>

  <div id="cf">
    <div id="cfBox">
      <h3><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 9v4M12 17h.01M10.3 3.9 1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z"/></svg>Confirmer l'achat</h3>
      <div class="psub" id="cfSub"></div>
      <div class="cfRows">
        <div class="cfRow spend"><span class="lab"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M9 9.5A2.5 2.5 0 0 1 14.5 9M9 14.5a2.5 2.5 0 0 0 5 .5M12 6v12"/></svg>Vous depensez</span><b id="cfSpend"></b></div>
        <div class="cfRow gain"><span class="lab"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/></svg>Vous recevez</span><b id="cfGain"></b></div>
      </div>
      <div class="cfWarn">Transaction immediate et definitive.</div>
      <div class="row2">
        <button id="cfClose" onclick="closeCf()">Annuler</button>
        <button id="cfSubmit" onclick="confirmBuy()">Confirmer l'achat</button>
      </div>
    </div>
  </div>

  <div id="help">
    <div id="helpBox">
      <h3><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M9.1 9a3 3 0 0 1 5.8 1c0 2-3 2.5-3 4M12 17h.01"/></svg>Comment ca marche ?</h3>
      <div class="hsub">Echange ton argent DarkRP contre des produits de la boutique.</div>

      <div class="hstep">
        <div class="hi">1</div>
        <div class="ht"><b>Tu veux un produit boutique ?</b>Choisis le produit de ton choix et <b style="display:inline">pose une offre</b> en indiquant le montant en <span class="c1">argent DarkRP</span> que tu es pret a payer. Ton argent est mis de cote immediatement.</div>
      </div>

      <div class="hstep">
        <div class="hi">2</div>
        <div class="ht"><b>Un acheteur boutique l'honore</b>Un joueur qui possede des <span class="c2">Suncoins</span> voit ton offre, te livre le produit boutique, et recupere en echange l'<span class="c1">argent</span> que tu avais propose.</div>
      </div>

      <div class="hstep">
        <div class="hi">3</div>
        <div class="ht"><b>Toi, tu as des Suncoins ?</b>Va dans l'onglet <b style="display:inline">Marketplace</b>, clique sur <span class="c1">Acheter</span> : tes <span class="c2">Suncoins</span> livrent le produit au demandeur et tu encaisses son <span class="c1">argent</span> instantanement.</div>
      </div>

      <div class="hrow">
        <div id="helpAgain" onclick="toggleAgain()"><span class="ck"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><path d="M5 12l5 5L20 6"/></svg></span>Ne plus afficher ce message</div>
        <button id="helpClose" onclick="closeHelp()">J'ai compris</button>
      </div>
    </div>
  </div>
</div>

<script>
var DATA={products:[],categories:[],offers:[],you:{}};
var state={tab:'catalog',product:null,cat:'all'};
var ovProduct=null;
var SHOWHELP=__SHOWHELP__;
var helpAgain=false;

function snd(){try{gmod.PlaySound('click');}catch(e){}}
function esc(s){return String(s==null?'':s).replace(/[&<>"]/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c];});}
function initial(n){n=String(n||'?').trim();return esc((n.charAt(0)||'?').toUpperCase());}
function fmt(n){n=Math.round(n||0);return String(n).replace(/\B(?=(\d{3})+(?!\d))/g,' ');}
function money(n){return fmt(n)+' $';}
function digits(s){return String(s||'').replace(/[^0-9]/g,'');}

var ICONS={
 gem:'<path d="M6 3h12l4 6-10 12L2 9l4-6zM2 9h20M12 21L7 9l3-6M12 21l5-12-3-6"/>',
 coin:'<circle cx="12" cy="12" r="9"/><path d="M9 9.5A2.5 2.5 0 0 1 14.5 9M9 14.5a2.5 2.5 0 0 0 5 .5M12 6v12"/>',
 box:'<path d="M21 8l-9-5-9 5 9 5 9-5zM3 8v8l9 5 9-5V8M12 13v8"/>',
 gun:'<path d="M3 7h14l4 4h-3l-2 4h-4l-1-3H6a3 3 0 0 1-3-3V7zM7 16v3"/>',
 car:'<path d="M5 13l1.5-4.5A2 2 0 0 1 8.4 7h7.2a2 2 0 0 1 1.9 1.5L19 13M5 13h14v4H5v-4z"/><circle cx="8" cy="17" r="1.4"/><circle cx="16" cy="17" r="1.4"/>',
 crown:'<path d="M3 7l4 4 5-7 5 7 4-4v11H3V7zM3 18h18"/>',
 ticket:'<path d="M3 8a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2 2 2 0 0 0 0 4 2 2 0 0 1-2 2H5a2 2 0 0 1-2-2 2 2 0 0 0 0-4z"/>',
 star:'<path d="M12 3l2.9 6 6.6.9-4.8 4.6 1.2 6.5L12 18.8 6.1 21l1.2-6.5L2.5 9.9 9.1 9 12 3z"/>',
 all:'<rect x="3" y="3" width="7" height="7" rx="1.2"/><rect x="14" y="3" width="7" height="7" rx="1.2"/><rect x="3" y="14" width="7" height="7" rx="1.2"/><rect x="14" y="14" width="7" height="7" rx="1.2"/>'
};
function svg(k){return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">'+(ICONS[k]||ICONS.box)+'</svg>';}

function prodById(id){for(var i=0;i<DATA.products.length;i++){if(DATA.products[i].id===id)return DATA.products[i];}return null;}
function offersFor(id){var t=[];for(var i=0;i<DATA.offers.length;i++){if(DATA.offers[i].product===id)t.push(DATA.offers[i]);}return t;}
function openCount(id){var n=0;for(var i=0;i<DATA.offers.length;i++){if(DATA.offers[i].product===id)n++;}return n;}
function countMine(){var n=0;for(var i=0;i<DATA.offers.length;i++)if(DATA.offers[i].mine)n++;return n;}

var TITLES={catalog:['Boutique','Choisis un produit'],market:['Marketplace','Toutes les offres'],mine:['Mes demandes','']};

function setTab(t){
  if(state.tab===t&&!state.product)return;
  snd();state.tab=t;state.product=null;
  var tabs=document.querySelectorAll('.tab');
  for(var i=0;i<tabs.length;i++)tabs[i].className='tab'+(tabs[i].getAttribute('data-tab')===t?' on':'');
  render(true);
}
function openProduct(id){snd();state.product=id;render(true);}
function goBack(){snd();state.product=null;render(true);}
function setCat(c){if(state.cat===c)return;snd();state.cat=c;render(true);}

/* Filtres categories : "Tous" + categories (celles avec demandes en premier) */
function catCounts(){var m={};for(var i=0;i<(DATA.offers||[]).length;i++){var c=DATA.offers[i].category||'';m[c]=(m[c]||0)+1;}return m;}
function chip(id,name,icon,count,on){var cb=count>0?('<span class="cb">'+count+'</span>'):'';return '<button class="chip'+(on?' on':'')+'" onclick="setCat(\''+id+'\')">'+svg(icon)+esc(name)+cb+'</button>';}
function catBar(){
  var cats=(DATA.categories||[]).slice();var cnt=catCounts();var total=(DATA.offers||[]).length;
  cats.sort(function(a,b){return (cnt[b.id]||0)-(cnt[a.id]||0);});
  var h='<div id="catbar">'+chip('all','Tous','all',total,state.cat==='all');
  for(var i=0;i<cats.length;i++){var c=cats[i];h+=chip(c.id,c.name,c.icon,cnt[c.id]||0,state.cat===c.id);}
  return h+'</div>';
}

/* ---------- Catalogue ---------- */
function byPrice(a,b){return (a.coinCost||0)-(b.coinCost||0);} // moins cher -> plus cher
function gridHTML(list){
  var h='<div class="grid">';
  for(var i=0;i<list.length;i++){var p=list[i];var c=openCount(p.id);
    h+='<div class="prod" onclick="openProduct(\''+p.id+'\')">'
      +'<div class="ico">'+svg(p.icon)+'</div>'
      +'<b>'+esc(p.name)+'</b><div class="pdesc">'+esc(p.desc)+'</div>'
      +'<div class="cost">'+fmt(p.coinCost)+' sunCoins</div>'
      +'<div class="cnt">'+svg('ticket')+'<em>'+c+'</em> demande'+(c>1?'s':'')+' en cours</div>'
      +'</div>';
  }
  return h+'</div>';
}
function renderCatalog(){
  var bar=catBar();
  if(!DATA.products.length)return bar+'<div class="emptyBox">'+svg('box')+'Aucun produit configure</div>';

  // Categorie precise : liste triee du moins cher au plus cher.
  if(state.cat!=='all'){
    var list=DATA.products.filter(function(p){return p.category===state.cat;});
    list.sort(byPrice);
    if(!list.length)return bar+'<div class="emptyBox">'+svg('box')+'Aucun produit dans cette categorie</div>';
    return bar+gridHTML(list);
  }

  // Tous : groupe par categorie (lots), chaque lot trie du moins cher au plus cher.
  var cats=DATA.categories||[];
  var h=bar, used={};
  for(var i=0;i<cats.length;i++){
    var cat=cats[i];
    var list=DATA.products.filter(function(p){return p.category===cat.id;});
    if(!list.length)continue;
    list.sort(byPrice);
    used[cat.id]=true;
    h+='<div class="secTitle">'+esc(cat.name)+'</div>'+gridHTML(list);
  }
  var orphans=DATA.products.filter(function(p){return !used[p.category];});
  if(orphans.length){orphans.sort(byPrice);h+='<div class="secTitle">Autres</div>'+gridHTML(orphans);}
  return h;
}

/* Marketplace : toutes les offres, de la plus chere a la moins chere */
function renderMarket(){
  var bar=catBar();
  var list=(DATA.offers||[]).slice();
  if(state.cat!=='all')list=list.filter(function(o){return o.category===state.cat;});
  list.sort(function(a,b){return b.price-a.price;});
  if(!list.length)return bar+'<div class="emptyBox">'+svg('ticket')+'Aucune offre'+(state.cat!=='all'?' dans cette categorie':'')+' pour le moment.</div>';
  var h=bar+'<div class="secTitle">'+list.length+' offre'+(list.length>1?'s':'')+' (de la plus chere a la moins chere)</div>';
  for(var i=0;i<list.length;i++)h+=offerRow(list[i],prodById(list[i].product));
  return h;
}

/* ---------- Vue produit (offres) ---------- */
function offerRow(o,p){
  var av='<div class="av">'+initial(o.owner)+'</div>';
  var who='<div class="who"><b>'+esc(o.owner)+'</b><span>Demande : '+esc(o.productName||(p&&p.name)||o.product)+'</span></div>';
  var price='<div class="price"><b>'+money(o.price)+'</b><span>a gagner</span></div>';
  var act;
  if(o.mine){act='<span class="badge mine">Votre demande</span>';}
  else if(o.gone){act='<span class="badge mine">Indisponible</span>';}
  else if(DATA.you&&DATA.you.canBuy===false){act='<span class="badge staff" title="Le staff ne peut pas acheter avec des Suncoins.">Staff &middot; achat bloque</span>';}
  else{act='<button class="btnAct btnBuy" onclick="doBuy(\''+o.oid+'\')">Acheter &middot; '+fmt(o.coinPrice)+' sunCoins</button>';}
  return '<div class="offer'+(o.mine?' mineRow':'')+(o.gone?' goneRow':'')+'">'+av+who+price+act+'</div>';
}
function renderProduct(){
  var p=prodById(state.product);
  if(!p)return renderCatalog();
  var list=offersFor(p.id).slice().sort(function(a,b){return b.price-a.price;});
  var h='<div class="bar"><div class="ttl"><div class="ico">'+svg(p.icon)+'</div><div><b>'+esc(p.name)+'</b><span>Prix : '+fmt(p.coinCost)+' sunCoins pour le preneur</span></div></div>'
    +'<button class="btnNew" onclick="openOv(\''+p.id+'\')">'+svg('star')+'Faire une demande</button></div>';
  if(!list.length)return h+'<div class="emptyBox">'+svg('ticket')+'Aucune demande pour ce produit.<br>Sois le premier a en publier une !</div>';
  h+='<div class="secTitle">'+list.length+' demande'+(list.length>1?'s':'')+' (du plus offrant au moins offrant)</div>';
  for(var i=0;i<list.length;i++)h+=offerRow(list[i],p);
  return h;
}

/* ---------- Mes demandes ---------- */
function renderMine(){
  var t=[];for(var i=0;i<DATA.offers.length;i++){if(DATA.offers[i].mine)t.push(DATA.offers[i]);}
  if(!t.length)return '<div class="emptyBox">'+svg('box')+'Vous n\'avez aucune demande en cours.</div>';
  t.sort(function(a,b){return b.price-a.price;});
  var h='';
  for(var i=0;i<t.length;i++){var o=t[i];var p=prodById(o.product);
    h+='<div class="offer">'
      +'<div class="av">'+svg(p?p.icon:'box')+'</div>'
      +'<div class="who"><b>'+esc(o.productName||(p&&p.name)||o.product)+'</b><span>Prix preneur : '+fmt(o.coinPrice)+' sunCoins</span></div>'
      +'<div class="price"><b>'+money(o.price)+'</b><span>sequestre</span></div>'
      +'<button class="btnAct btnCancel" onclick="doCancel(\''+o.oid+'\')">Annuler</button></div>';
  }
  return h;
}

function render(anim){
  var bk=document.getElementById('backBtn');
  var t,sub;
  if(state.product){var p=prodById(state.product);t=p?p.name:'Produit';sub=openCount(state.product)+' demande(s)';bk.className='show';}
  else{var tt=TITLES[state.tab]||TITLES.catalog;t=tt[0];sub=tt[1];bk.className='';}
  document.getElementById('tabTitle').textContent=t;
  document.getElementById('tabSub').textContent=sub;
  document.getElementById('pillMine').textContent=countMine();
  document.getElementById('pillMarket').textContent=(DATA.offers||[]).length;
  /* Rien recu du serveur : "..." plutot qu'un faux solde a 0 */
  var you=DATA.you||{};
  document.getElementById('walletVal').textContent=you.money==null?'...':money(you.money);
  document.getElementById('coinsVal').textContent=you.coins==null?'...':fmt(you.coins)+' SunCoins';

  var h;
  if(state.product)h=renderProduct();
  else if(state.tab==='catalog')h=renderCatalog();
  else if(state.tab==='market')h=renderMarket();
  else h=renderMine();
  var c=document.getElementById('content');
  c.innerHTML=anim?('<div class="fadeIn">'+h+'</div>'):h;
}

/* ---------- Modale ---------- */
function openOv(id){
  snd();ovProduct=prodById(id);if(!ovProduct)return;
  document.getElementById('ovTitle').textContent='Demande : '+ovProduct.name;
  document.getElementById('ovSub').textContent=ovProduct.desc+' (le preneur depensera '+fmt(ovProduct.coinCost)+' sunCoins)';
  document.getElementById('inPrice').value='';
  document.getElementById('priceHint').textContent='Ton solde : '+money((DATA.you&&DATA.you.money)||0);
  document.getElementById('err').textContent='';
  recalc();
  document.getElementById('ov').classList.add('show');
  setTimeout(function(){try{document.getElementById('inPrice').focus();}catch(e){}},50);
}
function closeOv(){snd();document.getElementById('ov').classList.remove('show');}
function recalc(){
  var price=parseInt(digits(document.getElementById('inPrice').value),10)||0;
  document.getElementById('recapVal').textContent=money(price);
}
function submitOffer(){
  if(!ovProduct)return;
  var price=parseInt(digits(document.getElementById('inPrice').value),10)||0;
  var err=document.getElementById('err');
  if(price<=0){err.textContent='Entre un montant valide.';return;}
  if(price>((DATA.you&&DATA.you.money)||0)){err.textContent='Tu n\'as pas assez d\'argent.';return;}
  snd();
  try{gmod.Create(ovProduct.id,price);}catch(e){}
  closeOv();
}

var buyOid=null;
function doBuy(oid){
  snd();
  var o=null;for(var i=0;i<DATA.offers.length;i++){if(DATA.offers[i].oid===oid){o=DATA.offers[i];break;}}
  if(!o)return;
  var p=prodById(o.product);
  buyOid=oid;
  document.getElementById('cfSub').textContent=(p?p.name:(o.productName||o.product));
  document.getElementById('cfSpend').textContent='- '+fmt(o.coinPrice)+' sunCoins';
  document.getElementById('cfGain').textContent='+ '+money(o.price);
  document.getElementById('cf').classList.add('show');
}
function closeCf(){snd();document.getElementById('cf').classList.remove('show');buyOid=null;}
function confirmBuy(){if(!buyOid)return;snd();try{gmod.Buy(buyOid);}catch(e){}closeCf();}
function doCancel(oid){snd();try{gmod.Cancel(oid);}catch(e){}}

function openHelp(){snd();helpAgain=false;document.getElementById('helpAgain').classList.remove('on');document.getElementById('help').classList.add('show');}
function toggleAgain(){snd();helpAgain=!helpAgain;document.getElementById('helpAgain').classList.toggle('on',helpAgain);}
function closeHelp(){snd();document.getElementById('help').classList.remove('show');if(helpAgain){try{gmod.DismissHelp();}catch(e){}}}

function closeMenu(){
  if(document.body.classList.contains('closing'))return;
  snd();document.body.classList.add('closing');
  setTimeout(function(){try{gmod.Close();}catch(e){}},180);
}

window.MPUpdate=function(d){
  DATA=d;
  if(state.product&&!prodById(state.product))state.product=null;
  render(false);
};
window.MPClose=function(){document.body.classList.add('closing');};

render(true);
if(SHOWHELP){document.getElementById('help').classList.add('show');}
try{gmod.Ready();}catch(e){}
</script>
</body>
</html>]==]

-- Pousse le payload JSON au JS (chunke pour la limite de QueueJavascript)
function Marketplace:PushData(sJson)
    self.sDernierJson = sJson -- reaffiche a la prochaine ouverture (cf. "Ready")

    -- Menu Lua ouvert (clients 32 bits, cf. cl_menu_lua.lua) : il prend les donnees
    if self.PushDataLua and self:PushDataLua(sJson) then return end

    local vHTML = self.vHTML
    if not IsValid(vHTML) then return end

    vHTML:QueueJavascript("window.__mpbuf='';")
    local iChunk = 4096
    for i = 1, #sJson, iChunk do
        local sPart = sJson:sub(i, i + iChunk - 1):gsub("\\", "\\\\"):gsub("'", "\\'")
        vHTML:QueueJavascript("window.__mpbuf+='" .. sPart .. "';")
    end
    vHTML:QueueJavascript("window.MPUpdate && MPUpdate(JSON.parse(window.__mpbuf));")
end

local function reqData()
    net.Start("Marketplace:Action")
        net.WriteUInt(1, 8)
    net.SendToServer()
end

function Marketplace:OpenMenu()
    if IsValid(self.vFrame) then return end

    -- Client 32 bits : version Lua (le DHTML plein ecran epuise la memoire)
    if SunsetUI and SunsetUI.UseLua() and self.OpenMenuLua then
        return self:OpenMenuLua()
    end

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    function vFrame:Paint() end
    function vFrame:OnKeyCodePressed(iKey)
        if iKey == KEY_ESCAPE then Marketplace:CloseMenu() end
    end
    function vFrame:Think()
        if (self.nextReq or 0) > CurTime() then return end
        self.nextReq = CurTime() + (Marketplace.Config.PollInterval or 3)
        if IsValid(Marketplace.vHTML) then reqData() end
    end
    self.vFrame = vFrame

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vHTML:SetKeyBoardInputEnabled(true)
    self.vHTML = vHTML

    vHTML:AddFunction("gmod", "Close", function() Marketplace:CloseMenu() end)
    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        if tUISounds[sKey] then surface.PlaySound(tUISounds[sKey]) end
    end)
    vHTML:AddFunction("gmod", "Ready", function()
        if not IsValid(vHTML) then return end
        vHTML:RequestFocus()
        -- La page demarre vide, et le serveur ne renvoie rien si rien n'a change
        -- depuis son dernier envoi : sans ca, fermer puis rouvrir vite le menu
        -- laissait l'argent et les sunCoins a 0 et le catalogue vide.
        if Marketplace.vHTML == vHTML and Marketplace.sDernierJson then
            Marketplace:PushData(Marketplace.sDernierJson)
        end
        reqData()
    end)
    vHTML:AddFunction("gmod", "Create", function(sProductId, nPrice)
        net.Start("Marketplace:Action")
            net.WriteUInt(2, 8)
            net.WriteString(tostring(sProductId))
            net.WriteDouble(math.max(0, math.floor(tonumber(nPrice) or 0)))
        net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "Buy", function(sOid)
        net.Start("Marketplace:Action") net.WriteUInt(3, 8) net.WriteString(tostring(sOid)) net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "Cancel", function(sOid)
        net.Start("Marketplace:Action") net.WriteUInt(4, 8) net.WriteString(tostring(sOid)) net.SendToServer()
    end)
    vHTML:AddFunction("gmod", "DismissHelp", function()
        file.Write("sunset_marketplace_help.txt", "1")
    end)

    local sLogo = tostring(Marketplace.Config.LogoURL or ""):gsub("[\"<>]", "")
    local bShowHelp = (file.Read("sunset_marketplace_help.txt", "DATA") ~= "1")
    local sHtml = sMenuHTML:gsub("__LOGO__", function() return sLogo end, 1)
                           :gsub("__SHOWHELP__", function() return bShowHelp and "true" or "false" end, 1)
    vHTML:SetHTML(sHtml)
    vHTML:MakePopup()
end

function Marketplace:CloseMenu()
    -- Version Lua (cl_menu_lua.lua) : fondu de fermeture du kit SunsetUI
    if IsValid(self.vMenuLua) then self.vMenuLua:Close() end

    if IsValid(self.vHTML) then
        self.vHTML:QueueJavascript("window.MPClose && MPClose();")
    end
    local vFrame = self.vFrame
    self.vFrame = nil
    self.vHTML = nil
    timer.Simple(0.22, function() if IsValid(vFrame) then vFrame:Remove() end end)
end

net.Receive("Marketplace:Data", function()
    -- compresse par le serveur quand il est gros (sv_network.lua)
    if net.ReadBool() then
        local sJson = util.Decompress(net.ReadData(net.ReadUInt(16)))
        if sJson then Marketplace:PushData(sJson) end
        return
    end
    Marketplace:PushData(net.ReadString())
end)

net.Receive("Marketplace:Open", function()
    Marketplace:OpenMenu()
end)

concommand.Add(Marketplace.Config.OpenCommand or "marketplace", function()
    Marketplace:OpenMenu()
end)
]=])
A("addons/sunseteasy_marketplace/lua/","sunseteasy_marketplace/cl_menu_lua.lua",[=[
--[[
    SunsetEasyRP - Marketplace
    Menu en Lua pur (VGUI, clients 32 bits)

    Même menu que la version DHTML (cl_menu.lua), rendu avec le kit SunsetUI
    (opti_lib_sunsetlibrary). Choisi par Marketplace:OpenMenu quand
    SunsetUI.UseLua() : client 32 bits, ou "sunset_ui_lua 1" pour tester.

    Mêmes données (net "Marketplace:Data", JSON poussé par Marketplace:PushData),
    même polling (action 1 toutes les C.PollInterval s) et mêmes actions que le
    pont JS "gmod.*" : 2 = déposer une demande, 3 = acheter, 4 = annuler.
    Le rem de la page HTML vaut min(vh/52, vw/82) : identique au kit (K = 1).
]]--

Marketplace = Marketplace or {}

-- Kit résolu à l'ouverture (l'ordre de chargement des addons n'est pas garanti)
local SUI, C
local tEmpty = {}

-- Couleurs propres au marketplace (pré-mélangées sur leur fond, opaques)
local cTopBg      = Color(255, 255, 255, 4)   -- barre du haut : rgba(255,255,255,.015)
local cSideCard   = Color(20, 21, 38)         -- --card sur la barre latérale
local cSideLine   = Color(31, 32, 48)         -- --stroke sur la barre latérale
local cPill       = Color(45, 47, 62)         -- pastille d'onglet : rgba(255,255,255,.14)
local cPillOn     = Color(0, 0, 0, 56)        -- pastille sur le dégradé : rgba(0,0,0,.22)
local cChipCb     = Color(61, 64, 83)         -- compteur de filtre : rgba(255,255,255,.16)
local cMineBg     = Color(34, 28, 47)         -- ma demande : rgba(255,122,72,.07)
local cMineLine   = Color(100, 56, 54)        -- rgba(255,122,72,.35)
local cBadgeMine  = Color(64, 42, 53)         -- badge : rgba(255,122,72,.16)
local cBadgeStaff = Color(39, 43, 68)         -- badge staff : rgba(110,116,148,.18)
local cBuyLine    = Color(35, 128, 109)       -- bouton Acheter : rgba(46,230,168,.5)
local cBuyBgH     = Color(27, 55, 67)         -- survol : rgba(46,230,168,.14)
local cCancelLine = Color(128, 57, 76)        -- bouton Annuler : rgba(255,93,108,.45)
local cCancelBgH  = Color(56, 36, 58)         -- survol : rgba(255,93,108,.14)
local cModalCard  = Color(33, 38, 71)         -- --card sur un popup
local cModalLine  = Color(45, 50, 80)         -- --stroke sur un popup
local cInputBg    = Color(18, 22, 46)         -- champ : rgba(0,0,0,.28) sur un popup
local cStepNum    = Color(64, 49, 70)         -- numéro d'étape : rgba(255,122,72,.14)

-- Polices (peu de combinaisons : elles sont partagées avec le reste du kit)
local tFontDefs = {
    title  = { "Bold", 1.3 },       -- titres (barre du haut, popups)
    stat   = { "Bold", 1.25 },      -- soldes de la barre latérale
    h2     = { "Bold", 1.05 },      -- noms de produits, prix
    bodyb  = { "Bold", 0.9 },       -- noms des lignes, textes en gras
    body   = { "SemiBold", 0.84 },  -- textes courants
    btn    = { "Bold", 0.78 },      -- boutons, onglets
    smallb = { "Bold", 0.72 },      -- filtres, badges, compteurs
    small  = { "SemiBold", 0.74 },  -- sous-textes
    tiny   = { "Bold", 0.64 },      -- étiquettes, pastilles
}
local tFontCache = {}

local function F(sKey)
    local sFont = tFontCache[sKey]
    if sFont then return sFont end
    local t = tFontDefs[sKey] or tFontDefs.body
    sFont = SUI.Font(t[1], t[2])
    tFontCache[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "Marketplace:LuaFonts", function()
    tFontCache = {}
end)

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- 1234567 -> "1 234 567" (fmt du JS)
local function Fmt(n)
    n = math.Round(tonumber(n) or 0)
    local s = string.format("%.0f", math.abs(n))
    s = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
    s = s:gsub("^ ", "")
    return (n < 0 and "-" or "") .. s
end

local function Money(n)
    return Fmt(n) .. " $"
end

-- Chiffres seulement (digits du JS) -> nombre
local function Digits(s)
    return tonumber((string.gsub(tostring(s or ""), "%D", ""))) or 0
end

-- Initiale d'un pseudo (hors Latin-1 : "?" plutôt qu'un carré vide)
local function Initial(s)
    s = string.Trim(tostring(s or "?"))
    local c = s:match(utf8.charpattern) or "?"
    if #c > 1 and not c:match("^[\194\195]") then c = "?" end
    return SUI.Upper(c)
end

-- Icône SVG du HTML -> icône du kit (mêmes noms Feather), "box" sinon
local function ProdIcon(sIcon)
    if isstring(sIcon) and sIcon ~= "" and SUI.IconMat(sIcon) then return sIcon end
    return "box"
end

local function Hover(v)
    v.fHover = SUI.Approach(v.fHover or 0, v:IsHovered() and 1 or 0, 14)
    return v.fHover
end

-- Mise en page immédiate (de haut en bas) : la position de défilement peut
-- être restaurée sans attendre la frame suivante
local function LayoutNow(v)
    v:InvalidateLayout(true)
    for _, vChild in ipairs(v:GetChildren()) do LayoutNow(vChild) end
end

-- Texte riche : segments { texte, police, couleur } -> mots placés ligne par
-- ligne pour une largeur donnée (calculé une fois, hors Paint). Un segment qui
-- commence sans espace reste collé au mot précédent ("l'" + "argent").
local function RichLayout(tSegs, iMaxW, iLineH)
    local tWords = {}
    local bPrevSpace = true
    for _, tSeg in ipairs(tSegs) do
        local s, sFont, c = tSeg[1], tSeg[2], tSeg[3]
        local bFirst = true
        for sSpace, sWord in string.gmatch(s, "(%s*)(%S+)") do
            local bGlue = bFirst and sSpace == "" and not bPrevSpace and #tWords > 0
            tWords[#tWords + 1] = { s = sWord, f = sFont, c = c, bGlue = bGlue }
            bFirst = false
        end
        bPrevSpace = string.find(s, "%s$") ~= nil
    end

    local tOut, x, y = {}, 0, 0
    local i = 1
    while i <= #tWords do
        -- groupe insécable : le mot + ceux qui lui sont collés
        local j = i
        while tWords[j + 1] and tWords[j + 1].bGlue do j = j + 1 end
        local iGroupW = 0
        for k = i, j do
            surface.SetFont(tWords[k].f)
            tWords[k].w = surface.GetTextSize(tWords[k].s)
            iGroupW = iGroupW + tWords[k].w
        end
        surface.SetFont(tWords[i].f)
        local iSpace = (x > 0) and surface.GetTextSize(" ") or 0
        if x > 0 and x + iSpace + iGroupW > iMaxW then
            x, y, iSpace = 0, y + iLineH, 0
        end
        x = x + iSpace
        for k = i, j do
            tOut[#tOut + 1] = { x = x, y = y, s = tWords[k].s, f = tWords[k].f, c = tWords[k].c }
            x = x + tWords[k].w
        end
        i = j + 1
    end
    return tOut, (#tWords > 0) and (y + iLineH) or 0
end

local function DrawRich(tOut, x, y, iLineH)
    for _, e in ipairs(tOut) do
        draw.SimpleText(e.s, e.f, x + e.x, y + e.y + iLineH / 2, e.c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

-- ---------------------------------------------------------------------------
-- Actions (mêmes messages que le pont JS "gmod.*" de cl_menu.lua)
-- ---------------------------------------------------------------------------
local function ReqData()
    net.Start("Marketplace:Action")
        net.WriteUInt(1, 8)
    net.SendToServer()
end

local function ActCreate(sProductId, nPrice)
    net.Start("Marketplace:Action")
        net.WriteUInt(2, 8)
        net.WriteString(tostring(sProductId))
        net.WriteDouble(math.max(0, math.floor(tonumber(nPrice) or 0)))
    net.SendToServer()
end

local function ActBuy(sOid)
    net.Start("Marketplace:Action") net.WriteUInt(3, 8) net.WriteString(tostring(sOid)) net.SendToServer()
end

local function ActCancel(sOid)
    net.Start("Marketplace:Action") net.WriteUInt(4, 8) net.WriteString(tostring(sOid)) net.SendToServer()
end

-- ---------------------------------------------------------------------------
-- Petits éléments
-- ---------------------------------------------------------------------------

-- Onglet de la barre latérale (pastille neutre, affichée même à 0 comme le HTML)
local function SideTab(ctx, vParent, sKey, sLabel, sIcon, sPillKey)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.fHover = 0
    v.cTmp = Color(0, 0, 0)
    sLabel = SUI.Upper(sLabel)

    function v:Paint(w, h)
        local f = Hover(self)
        local r = SUI.R(0.7)
        local bOn = ctx.sTab == sKey
        if bOn then
            SUI.Accent(r, 0, 0, w, h)
        elseif f > 0 then
            draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.Card2O, 255 * f))
        end

        local cTxt = bOn and C.White or SUI.LerpColor(f, C.Muted, C.Txt, self.cTmp)
        local iI = SUI.R(1.05)
        local x = SUI.R(0.9)
        SUI.DrawIcon(sIcon, x, (h - iI) / 2, iI, cTxt)
        x = x + iI + SUI.R(0.8)

        local iRight = w - SUI.R(0.9)
        if sPillKey then
            local sCnt = ctx[sPillKey] or "0"
            local sF = F("tiny")
            local cw, ch = SUI.TextSize(sCnt, sF)
            local bw, bh = cw + SUI.R(1), ch + SUI.R(0.24)
            draw.RoundedBox(math.floor(bh / 2), iRight - bw, (h - bh) / 2, bw, bh, bOn and cPillOn or cPill)
            draw.SimpleText(sCnt, sF, iRight - bw / 2, h / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            iRight = iRight - bw - SUI.R(0.6)
        end
        draw.SimpleText(SUI.Ellipsis(sLabel, F("btn"), iRight - x), F("btn"), x, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end

    function v:DoClick()
        if ctx.sTab == sKey and not ctx.sProduct then return end
        SUI.Sound("click")
        ctx.SetTab(sKey)
    end
    return v
end

-- Carte de solde (Mon argent / Mes SunCoins)
local function WalletCard(ctx, vParent, sLabel, sKey, cVal)
    local v = vParent:Add("DPanel")
    v:SetMouseInputEnabled(false)
    sLabel = SUI.Upper(sLabel)
    v:SetTall(SUI.R(0.85) * 2 + draw.GetFontHeight(F("tiny")) + SUI.R(0.2) + draw.GetFontHeight(F("stat")))
    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.9), 0, 0, w, h, cSideCard, cSideLine)
        local x, y = SUI.R(0.9), SUI.R(0.85)
        draw.SimpleText(sLabel, F("tiny"), x, y, C.Muted2)
        y = y + draw.GetFontHeight(F("tiny")) + SUI.R(0.2)
        draw.SimpleText(SUI.Ellipsis(ctx[sKey] or "", F("stat"), w - x * 2), F("stat"), x, y, cVal)
    end
    return v
end

-- Pastille de filtre de catégorie (.chip : icône, nom, compteur)
local function Chip(ctx, vParent, sId, sName, sIcon, iCount)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.fHover = 0
    v.cTmp, v.cTmp2 = Color(0, 0, 0), Color(0, 0, 0)

    local sLabel = SUI.Upper(sName or "")
    local sCount = (tonumber(iCount) or 0) > 0 and tostring(iCount) or nil
    sIcon = ProdIcon(sIcon)

    local sF, sFC = F("smallb"), F("tiny")
    local iI, iGap = SUI.R(0.95), SUI.R(0.45)
    local tw = SUI.TextSize(sLabel, sF)
    local cw, ch = 0, 0
    if sCount then
        cw, ch = SUI.TextSize(sCount, sFC)
        cw = cw + SUI.R(0.84)
    end
    v:SetSize(SUI.R(0.9) * 2 + iI + iGap + tw + (sCount and (iGap + cw) or 0), SUI.R(2))

    function v:Paint(w, h)
        local f = Hover(self)
        local bOn = ctx.sCat == sId
        local r = SUI.R(0.6)
        local cTxt
        if bOn then
            SUI.Accent(r, 0, 0, w, h)
            cTxt = C.White
        else
            SUI.BoxStroke(r, 0, 0, w, h, C.CardO, SUI.LerpColor(f, C.StrokeO, C.Stroke2O, self.cTmp))
            cTxt = SUI.LerpColor(f, C.Muted, C.Txt, self.cTmp2)
        end
        local x = SUI.R(0.9)
        SUI.DrawIcon(sIcon, x, (h - iI) / 2, iI, cTxt)
        x = x + iI + iGap
        x = x + draw.SimpleText(sLabel, sF, x, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + iGap
        if sCount then
            local bh = ch + SUI.R(0.16)
            draw.RoundedBox(math.floor(bh / 2), x, (h - bh) / 2, cw, bh, bOn and cPillOn or cChipCb)
            draw.SimpleText(sCount, sFC, x + cw / 2, h / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return true
    end

    function v:DoClick()
        if ctx.sCat == sId then return end
        SUI.Sound("click")
        ctx.SetCat(sId)
    end
    return v
end

-- Barre des filtres : "Tous" + catégories (celles qui ont des demandes devant).
-- Hors du défilement : reste en haut comme le position:sticky du HTML.
local function CatBar(ctx, vParent)
    local vBar = vParent:Add("DIconLayout")
    vBar:Dock(TOP)
    vBar:SetSpaceX(SUI.R(0.5))
    vBar:SetSpaceY(SUI.R(0.5))
    vBar:SetStretchHeight(true)
    vBar:DockMargin(0, 0, 0, SUI.R(0.9) + SUI.R(0.5))

    local tCats = {}
    for i, c in ipairs(ctx.tData.categories) do tCats[#tCats + 1] = { c = c, i = i } end
    table.sort(tCats, function(a, b)
        local na, nb = ctx.tCatCount[a.c.id] or 0, ctx.tCatCount[b.c.id] or 0
        if na ~= nb then return na > nb end
        return a.i < b.i
    end)

    Chip(ctx, vBar, "all", "Tous", "all", #ctx.tData.offers)
    for _, t in ipairs(tCats) do
        Chip(ctx, vBar, t.c.id, t.c.name, t.c.icon, ctx.tCatCount[t.c.id] or 0)
    end
    return vBar
end

-- Titre de section (.secTitle)
local function SecTitle(vParent, sText)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(draw.GetFontHeight(F("tiny")))
    v:DockMargin(SUI.R(0.2), SUI.R(0.2), SUI.R(0.2), SUI.R(0.7))
    v:SetMouseInputEnabled(false)
    sText = SUI.Upper(sText)
    function v:Paint(w, h)
        draw.SimpleText(sText, F("tiny"), 0, 0, C.Muted2)
    end
    return v
end

-- État vide (.emptyBox : icône pâle + texte, "\n" = retour à la ligne)
local function EmptyBox(vParent, sIcon, sText)
    local tLines = string.Explode("\n", sText)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetMouseInputEnabled(false)
    local iI = SUI.R(2.4)
    local iLineH = draw.GetFontHeight(F("body"))
    v:SetTall(SUI.R(3) * 2 + iI + SUI.R(0.7) + #tLines * iLineH)
    function v:Paint(w, h)
        local y = SUI.R(3)
        SUI.DrawIcon(sIcon, (w - iI) / 2, y, iI, SUI.Alpha(C.Muted2, 102))
        y = y + iI + SUI.R(0.7)
        for i, s in ipairs(tLines) do
            draw.SimpleText(s, F("body"), w / 2, y + (i - 1) * iLineH, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end
    return v
end

-- Badge (Votre demande / Indisponible / Staff)
local function Badge(vParent, sText, cBg, cTxt)
    local v = vParent:Add("DPanel")
    sText = SUI.Upper(sText)
    local tw, th = SUI.TextSize(sText, F("smallb"))
    v:SetSize(tw + SUI.R(0.75) * 2, th + SUI.R(0.4) * 2)
    function v:Paint(w, h)
        draw.RoundedBox(SUI.R(0.5), 0, 0, w, h, cBg)
        draw.SimpleText(sText, F("smallb"), w / 2, h / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return v
end

-- Bouton de ligne à liseré (.btnBuy / .btnCancel)
local function ActButton(vParent, sText, cLine, cBgH, cTxt)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.fHover = 0
    v.cTmp = Color(0, 0, 0)
    sText = SUI.Upper(sText)
    local tw, th = SUI.TextSize(sText, F("btn"))
    v:SetSize(tw + SUI.R(1.2) * 2, th + SUI.R(0.6) * 2)
    function v:Paint(w, h)
        local f = Hover(self)
        SUI.BoxStroke(SUI.R(0.6), 0, 0, w, h, SUI.LerpColor(f, C.CardO, cBgH, self.cTmp), cLine)
        draw.SimpleText(sText, F("btn"), w / 2, h / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return true
    end
    return v
end

-- Ligne d'offre générique (.offer) : pastille ronde, titre/sous-titre, prix,
-- action à droite (badge ou bouton, ajoutée par l'appelant puis Finish())
--   t = { bMine, bGone, sIni | sAvIcon, sTitle, sSub, sPrice, sPriceSub }
local function OfferLine(vParent, t)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(SUI.R(4.05))
    v:DockMargin(0, 0, 0, SUI.R(0.55))
    v:DockPadding(SUI.R(1.1), 0, SUI.R(1.1), 0)
    if t.bGone then v:SetAlpha(153) end

    local sPriceSub = SUI.Upper(t.sPriceSub or "")
    local iPriceW = math.max(SUI.TextSize(t.sPrice, F("h2")), SUI.TextSize(sPriceSub, F("tiny")))

    function v:Finish(vAct)
        self.vAct = vAct
        local iM = math.floor((self:GetTall() - vAct:GetTall()) / 2)
        vAct:Dock(RIGHT)
        vAct:DockMargin(0, iM, 0, iM)
    end

    function v:Paint(w, h)
        local r = SUI.R(0.9)
        if t.bMine then
            SUI.BoxStroke(r, 0, 0, w, h, cMineBg, cMineLine)
        else
            SUI.BoxStroke(r, 0, 0, w, h, C.CardO, C.StrokeO)
        end

        -- pastille ronde (dégradé du HTML -> accent uni, pas de stencil par ligne)
        local x = SUI.R(1.1)
        local iAv = SUI.R(2.3)
        draw.RoundedBox(math.floor(iAv / 2), x, math.floor((h - iAv) / 2), iAv, iAv, C.Acc2)
        if t.sAvIcon then
            local iI = SUI.R(1.1)
            SUI.DrawIcon(t.sAvIcon, x + (iAv - iI) / 2, (h - iI) / 2, iI, C.White)
        else
            draw.SimpleText(t.sIni or "?", F("bodyb"), x + iAv / 2, h / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        x = x + iAv + SUI.R(1)

        -- prix aligné à droite, juste avant l'action
        local iRight = (IsValid(self.vAct) and self.vAct:GetX() or (w - SUI.R(1.1))) - SUI.R(1)
        draw.SimpleText(t.sPrice, F("h2"), iRight, h / 2 + SUI.R(0.05), C.Green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(sPriceSub, F("tiny"), iRight, h / 2 + SUI.R(0.1), C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        iRight = iRight - iPriceW - SUI.R(1)

        local iMax = math.max(0, iRight - x)
        draw.SimpleText(SUI.Ellipsis(t.sTitle, F("bodyb"), iMax), F("bodyb"), x, h / 2 + SUI.R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(t.sSub, F("small"), iMax), F("small"), x, h / 2 + SUI.R(0.1), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    return v
end

-- Offre (onglet Marketplace / vue produit) : bouton Acheter ou badge
local function OfferRow(ctx, vParent, o, p)
    local v = OfferLine(vParent, {
        bMine = o.mine == true,
        bGone = o.gone == true,
        sIni = Initial(o.owner),
        sTitle = tostring(o.owner or ""),
        sSub = "Demande : " .. tostring(o.productName or (p and p.name) or o.product or ""),
        sPrice = Money(o.price),
        sPriceSub = "à gagner",
    })

    local vAct
    if o.mine then
        vAct = Badge(v, "Votre demande", cBadgeMine, C.Acc2)
    elseif o.gone then
        vAct = Badge(v, "Indisponible", cBadgeMine, C.Acc2)
    elseif ctx.tData.you.canBuy == false then
        vAct = Badge(v, "Staff · achat bloqué", cBadgeStaff, C.Muted)
        vAct:SetTooltip("Le staff ne peut pas acheter avec des Suncoins.")
    else
        vAct = ActButton(v, "Acheter · " .. Fmt(o.coinPrice) .. " sunCoins", cBuyLine, cBuyBgH, C.Green)
        local sOid = o.oid
        function vAct:DoClick()
            SUI.Sound("click")
            ctx.OpenConfirm(sOid)
        end
    end
    v:Finish(vAct)
    return v
end

-- Ma demande (onglet Mes demandes) : bouton Annuler
local function MineRow(ctx, vParent, o, p)
    local v = OfferLine(vParent, {
        sAvIcon = ProdIcon(p and p.icon),
        sTitle = tostring(o.productName or (p and p.name) or o.product or ""),
        sSub = "Prix preneur : " .. Fmt(o.coinPrice) .. " sunCoins",
        sPrice = Money(o.price),
        sPriceSub = "séquestre",
    })
    local vAct = ActButton(v, "Annuler", cCancelLine, cCancelBgH, C.Red)
    local sOid = o.oid
    function vAct:DoClick()
        SUI.Sound("click")
        ActCancel(sOid)
    end
    v:Finish(vAct)
    return v
end

-- Carte produit du catalogue (.prod)
local function ProdCard(ctx, vParent, p)
    local v = vParent:Add("DButton")
    v:SetText("")
    v:SetCursor("hand")
    v.fHover = 0
    v.cTmpLine = Color(0, 0, 0)

    local sIcon = ProdIcon(p.icon)
    local sName = tostring(p.name or "")
    local sDesc = tostring(p.desc or "")
    local sCost = Fmt(p.coinCost) .. " sunCoins"
    local iCount = ctx.tCount[p.id] or 0
    local sCount = tostring(iCount)
    local sCountTxt = " demande" .. (iCount > 1 and "s" or "") .. " en cours"
    local iPad = SUI.R(1.1)
    local iLift = SUI.R(0.25)

    -- Hauteur voulue pour une largeur donnée (nom et description : 2 lignes max).
    -- Appelée par la grille dans son PerformLayout, jamais dans Paint.
    function v:NeededHeight(w)
        local iInner = w - iPad * 2
        self.tName = SUI.Wrap(sName, F("h2"), iInner, 2)
        self.tDesc = (sDesc ~= "") and SUI.Wrap(sDesc, F("small"), iInner, 2) or {}
        return iLift + iPad + SUI.R(3) + SUI.R(0.8)
            + #self.tName * draw.GetFontHeight(F("h2")) + SUI.R(0.2)
            + #self.tDesc * draw.GetFontHeight(F("small"))
            + SUI.R(0.7) + draw.GetFontHeight(F("btn")) + SUI.R(0.5) + SUI.R(1.1) + iPad
    end

    function v:Paint(w, h)
        local f = Hover(self)
        local y0 = math.Round(iLift * (1 - f))   -- la carte monte au survol
        local hh = h - iLift
        local r = SUI.R(1)
        SUI.BoxStroke(r, 0, y0, w, hh, C.CardO, SUI.LerpColor(f, C.StrokeO, C.Acc2, self.cTmpLine), f > 0.5 and 2 or 1)

        local x, y = iPad, y0 + iPad
        local iBox = SUI.R(3)
        SUI.BoxStroke(SUI.R(0.8), x, y, iBox, iBox, C.Card2O, C.StrokeO)
        local iI = SUI.R(1.5)
        SUI.DrawIcon(sIcon, x + (iBox - iI) / 2, y + (iBox - iI) / 2, iI, C.Acc2)
        y = y + iBox + SUI.R(0.8)

        local iNameH = draw.GetFontHeight(F("h2"))
        for _, s in ipairs(self.tName or tEmpty) do
            draw.SimpleText(s, F("h2"), x, y, C.Txt)
            y = y + iNameH
        end
        y = y + SUI.R(0.2)
        local iDescH = draw.GetFontHeight(F("small"))
        for _, s in ipairs(self.tDesc or tEmpty) do
            draw.SimpleText(s, F("small"), x, y, C.Muted)
            y = y + iDescH
        end

        -- bas de carte (le flex:1 de la description pousse prix + compteur en bas)
        local iTicket = SUI.R(1.1)
        local yCnt = y0 + hh - iPad - iTicket
        SUI.DrawIcon("ticket", x, yCnt, iTicket, C.Muted2)
        local tx = x + iTicket + SUI.R(0.45)
        tx = tx + draw.SimpleText(sCount, F("smallb"), tx, yCnt + iTicket / 2, C.Acc2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(sCountTxt, F("smallb"), tx, yCnt + iTicket / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(sCost, F("btn"), x, yCnt - SUI.R(0.5), C.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        return true
    end

    function v:DoClick()
        SUI.Sound("click")
        ctx.OpenProduct(p.id)
    end
    return v
end

-- Grille de 3 colonnes : chaque rangée prend la hauteur de sa plus grande carte
local function ProdGrid(ctx, vParent, tList)
    local vGrid = SUI.Container(vParent)
    vGrid:Dock(TOP)
    vGrid:DockMargin(0, 0, 0, SUI.R(1.1))
    for _, p in ipairs(tList) do ProdCard(ctx, vGrid, p) end

    function vGrid:PerformLayout(w, h)
        local iCols, iGap = 3, SUI.R(1)
        local iW = math.floor((w - iGap * (iCols - 1)) / iCols)
        local tKids = self:GetChildren()
        local y = 0
        for iRow = 0, math.ceil(#tKids / iCols) - 1 do
            local iH = 0
            for iCol = 1, iCols do
                local vCard = tKids[iRow * iCols + iCol]
                if vCard and vCard.NeededHeight then iH = math.max(iH, vCard:NeededHeight(iW)) end
            end
            for iCol = 1, iCols do
                local vCard = tKids[iRow * iCols + iCol]
                if vCard then
                    vCard:SetPos((iCol - 1) * (iW + iGap), y)
                    vCard:SetSize(iW, iH)
                end
            end
            y = y + iH + iGap
        end
        local iWant = math.max(0, y - iGap)
        if h ~= iWant then self:SetTall(iWant) end
    end
    return vGrid
end

-- En-tête de la vue produit (.bar) : icône, nom, prix, "Faire une demande"
local function ProductBar(ctx, vParent, p)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(SUI.R(2.4))
    v:DockMargin(0, 0, 0, SUI.R(1))

    local sIcon = ProdIcon(p.icon)
    local sName = tostring(p.name or "")
    local sSub = "Prix : " .. Fmt(p.coinCost) .. " sunCoins pour le preneur"

    local vNew = v:Add("SUI.Button")
    vNew:SetStyle("accent")
    vNew:SetIcon("star")
    vNew:SetLabel(SUI.Upper("Faire une demande"))
    vNew:SetFontSize(0.78)
    vNew:Dock(RIGHT)
    vNew:SetWide(vNew:GetContentWide() + SUI.R(0.4))
    local sId = p.id
    function vNew:DoClick() ctx.OpenOffer(sId) end

    function v:Paint(w, h)
        local iBox = SUI.R(2.4)
        SUI.BoxStroke(SUI.R(0.7), 0, 0, iBox, iBox, C.Card2O, C.StrokeO)
        local iI = SUI.R(1.1)
        SUI.DrawIcon(sIcon, (iBox - iI) / 2, (h - iI) / 2, iI, C.Acc2)
        local x = iBox + SUI.R(0.7)
        local iMax = vNew:GetX() - SUI.R(1) - x
        draw.SimpleText(SUI.Ellipsis(sName, F("h2"), iMax), F("h2"), x, h / 2 + SUI.R(0.05), C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(SUI.Ellipsis(sSub, F("small"), iMax), F("small"), x, h / 2 + SUI.R(0.05), C.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    return v
end

-- Deux boutons côte à côte (.row2) : Annuler (ghost) + action (accent)
local function ButtonRow(vParent, sCancel, sOk, fnCancel, fnOk)
    local vRow = SUI.Container(vParent)
    vRow:Dock(TOP)
    vRow:SetTall(SUI.R(2.6))
    local vCancel = vRow:Add("SUI.Button")
    vCancel:SetStyle("ghost")
    vCancel:SetLabel(SUI.Upper(sCancel))
    vCancel:SetFontSize(0.78)
    local vOk = vRow:Add("SUI.Button")
    vOk:SetStyle("accent")
    vOk:SetLabel(SUI.Upper(sOk))
    vOk:SetFontSize(0.78)
    function vRow:PerformLayout(w, h)
        local iGap = SUI.R(0.8)
        local iW = math.floor((w - iGap) / 2)
        vCancel:SetPos(0, 0) vCancel:SetSize(iW, h)
        vOk:SetPos(iW + iGap, 0) vOk:SetSize(w - iW - iGap, h)
    end
    function vCancel:DoClick() fnCancel() end
    function vOk:DoClick() fnOk() end
    return vRow, vOk
end

-- Boîte (.cfRow / #recap) : libellé à gauche, valeur à droite
local function ValueBox(vParent, sIcon, sLabel, sLabelFont, cLabel, sValueFont, cValue, iTall)
    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetTall(iTall)
    v:SetMouseInputEnabled(false)
    v.sValue = ""
    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, cModalCard, cModalLine)
        local x = SUI.R(1)
        if sIcon then
            local iI = SUI.R(1)
            SUI.DrawIcon(sIcon, x, (h - iI) / 2, iI, cLabel)
            x = x + iI + SUI.R(0.55)
        end
        draw.SimpleText(sLabel, sLabelFont, x, h / 2, cLabel, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(self.sValue, sValueFont, w - SUI.R(1), h / 2, cValue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    return v
end

-- En-tête centré des popups (icône optionnelle + titre, sous-titre sur n lignes)
local function ModalHead(vParent, sIcon, cIcon, sTitle, sSub, iInner, iGapAfter)
    local tTitle = SUI.Wrap(sTitle, F("title"), iInner - (sIcon and SUI.R(2) or 0), 2)
    local tSub = (sSub and sSub ~= "") and SUI.Wrap(sSub, F("body"), iInner, 3) or {}
    local iTitleLH, iBodyLH = draw.GetFontHeight(F("title")), draw.GetFontHeight(F("body"))

    local v = vParent:Add("DPanel")
    v:Dock(TOP)
    v:SetMouseInputEnabled(false)
    v:SetTall(#tTitle * iTitleLH + (#tSub > 0 and (SUI.R(0.25) + #tSub * iBodyLH) or 0) + iGapAfter)
    function v:Paint(w, h)
        local y = 0
        for i, s in ipairs(tTitle) do
            if sIcon and i == 1 then
                -- icône collée au titre, l'ensemble centré
                local iI = SUI.R(1.35)
                local tw = SUI.TextSize(s, F("title"))
                local x = (w - (iI + SUI.R(0.55) + tw)) / 2
                SUI.DrawIcon(sIcon, x, y + (iTitleLH - iI) / 2, iI, cIcon)
                draw.SimpleText(s, F("title"), x + iI + SUI.R(0.55), y, C.Txt)
            else
                draw.SimpleText(s, F("title"), w / 2, y, C.Txt, TEXT_ALIGN_CENTER)
            end
            y = y + iTitleLH
        end
        if #tSub > 0 then
            y = y + SUI.R(0.25)
            for _, s in ipairs(tSub) do
                draw.SimpleText(s, F("body"), w / 2, y, C.Muted, TEXT_ALIGN_CENTER)
                y = y + iBodyLH
            end
        end
    end
    return v
end

-- ---------------------------------------------------------------------------
-- Pages (reconstruites à chaque changement ; renvoient leur défilement)
-- ---------------------------------------------------------------------------
local Pages = {}

local function NewScroll(vPage)
    local vScroll = vPage:Add("SUI.Scroll")
    vScroll:Dock(FILL)
    return vScroll
end

local function ByCoinCost(a, b)
    return (tonumber(a.coinCost) or 0) < (tonumber(b.coinCost) or 0)
end

local function ByPriceDesc(a, b)
    return (tonumber(a.price) or 0) > (tonumber(b.price) or 0)
end

-- Boutique : catalogue groupé par catégorie, du moins cher au plus cher
function Pages.catalog(ctx, vPage)
    local d = ctx.tData
    CatBar(ctx, vPage)
    local vScroll = NewScroll(vPage)

    if #d.products == 0 then
        EmptyBox(vScroll, "box", "Aucun produit configuré")
        return vScroll
    end

    -- Catégorie précise : liste triée du moins cher au plus cher
    if ctx.sCat ~= "all" then
        local tList = {}
        for _, p in ipairs(d.products) do
            if p.category == ctx.sCat then tList[#tList + 1] = p end
        end
        table.sort(tList, ByCoinCost)
        if #tList == 0 then
            EmptyBox(vScroll, "box", "Aucun produit dans cette catégorie")
        else
            ProdGrid(ctx, vScroll, tList)
        end
        return vScroll
    end

    -- Tous : groupé par catégorie (lots), chaque lot du moins cher au plus cher
    local tUsed = {}
    for _, c in ipairs(d.categories) do
        local tList = {}
        for _, p in ipairs(d.products) do
            if p.category == c.id then tList[#tList + 1] = p end
        end
        if #tList > 0 then
            table.sort(tList, ByCoinCost)
            tUsed[c.id] = true
            SecTitle(vScroll, tostring(c.name or ""))
            ProdGrid(ctx, vScroll, tList)
        end
    end
    local tOrphans = {}
    for _, p in ipairs(d.products) do
        if not tUsed[p.category] then tOrphans[#tOrphans + 1] = p end
    end
    if #tOrphans > 0 then
        table.sort(tOrphans, ByCoinCost)
        SecTitle(vScroll, "Autres")
        ProdGrid(ctx, vScroll, tOrphans)
    end
    return vScroll
end

-- Marketplace : toutes les offres, de la plus chère à la moins chère
function Pages.market(ctx, vPage)
    local d = ctx.tData
    CatBar(ctx, vPage)
    local vScroll = NewScroll(vPage)

    local tList = {}
    for _, o in ipairs(d.offers) do
        if ctx.sCat == "all" or o.category == ctx.sCat then tList[#tList + 1] = o end
    end
    table.sort(tList, ByPriceDesc)

    if #tList == 0 then
        EmptyBox(vScroll, "ticket", "Aucune offre" .. (ctx.sCat ~= "all" and " dans cette catégorie" or "") .. " pour le moment.")
        return vScroll
    end
    SecTitle(vScroll, #tList .. " offre" .. (#tList > 1 and "s" or "") .. " (de la plus chère à la moins chère)")
    for _, o in ipairs(tList) do OfferRow(ctx, vScroll, o, ctx.tById[o.product]) end
    return vScroll
end

-- Vue produit : "Faire une demande" + demandes du plus offrant au moins offrant
function Pages.product(ctx, vPage, p)
    local d = ctx.tData
    local vScroll = NewScroll(vPage)
    ProductBar(ctx, vScroll, p)

    local tList = {}
    for _, o in ipairs(d.offers) do
        if o.product == p.id then tList[#tList + 1] = o end
    end
    table.sort(tList, ByPriceDesc)

    if #tList == 0 then
        EmptyBox(vScroll, "ticket", "Aucune demande pour ce produit.\nSois le premier à en publier une !")
        return vScroll
    end
    SecTitle(vScroll, #tList .. " demande" .. (#tList > 1 and "s" or "") .. " (du plus offrant au moins offrant)")
    for _, o in ipairs(tList) do OfferRow(ctx, vScroll, o, p) end
    return vScroll
end

-- Mes demandes : bouton Annuler
function Pages.mine(ctx, vPage)
    local d = ctx.tData
    local vScroll = NewScroll(vPage)

    local tList = {}
    for _, o in ipairs(d.offers) do
        if o.mine then tList[#tList + 1] = o end
    end
    if #tList == 0 then
        EmptyBox(vScroll, "box", "Vous n'avez aucune demande en cours.")
        return vScroll
    end
    table.sort(tList, ByPriceDesc)
    for _, o in ipairs(tList) do MineRow(ctx, vScroll, o, ctx.tById[o.product]) end
    return vScroll
end

local tTitles = {
    catalog = { "Boutique", "Choisis un produit" },
    market  = { "Marketplace", "Toutes les offres" },
    mine    = { "Mes demandes", "" },
}

-- ---------------------------------------------------------------------------
-- Popups (nouvelle demande, confirmation d'achat, aide)
-- ---------------------------------------------------------------------------
local function OpenOfferModal(ctx, p)
    local iW, iPad = SUI.R(34), SUI.R(1.7)
    local iInner = iW - iPad * 2
    local sSub = string.Trim(tostring(p.desc or "") .. " (le preneur dépensera " .. Fmt(p.coinCost) .. " sunCoins)")

    -- Hauteur exacte (le titre et le sous-titre peuvent passer sur 2 lignes)
    local tFixed = { -- hauteurs fixes des blocs
        label = draw.GetFontHeight(F("tiny")) + SUI.R(0.45),
        input = SUI.R(2.7),
        hint  = SUI.R(0.35) + draw.GetFontHeight(F("small")) + SUI.R(1),
        recap = SUI.R(2.7) + SUI.R(1.1),
        err   = SUI.R(1.1) + SUI.R(0.6),
        btns  = SUI.R(2.6),
    }
    local tTitle = SUI.Wrap("Demande : " .. tostring(p.name or ""), F("title"), iInner, 2)
    local tSub = SUI.Wrap(sSub, F("body"), iInner, 3)
    local iHeadH = #tTitle * draw.GetFontHeight(F("title")) + SUI.R(0.25) + #tSub * draw.GetFontHeight(F("body")) + SUI.R(1.3)
    local iH = iPad * 2 + iHeadH
    for _, iBloc in pairs(tFixed) do iH = iH + iBloc end

    local vCard, vOv = SUI.Modal(ctx.vWin, iW, iH, { bLocked = true })
    vCard:DockPadding(iPad, iPad, iPad, iPad)

    ModalHead(vCard, nil, nil, "Demande : " .. tostring(p.name or ""), sSub, iInner, SUI.R(1.3))

    local vLabel = vCard:Add("DPanel")
    vLabel:Dock(TOP)
    vLabel:SetTall(tFixed.label)
    vLabel:SetMouseInputEnabled(false)
    local sLabel = SUI.Upper("Montant proposé (argent DarkRP)")
    function vLabel:Paint(w, h)
        draw.SimpleText(sLabel, F("tiny"), 0, 0, C.Muted2)
    end

    local vEntry = vCard:Add("SUI.Entry")
    vEntry:Dock(TOP)
    vEntry:SetTall(tFixed.input)
    vEntry:SetFontSize(0.84)
    vEntry:SetPlaceholder("0")
    vEntry:SetMaxLength(15)
    vEntry:SetFilter(function(sChar) return string.find(sChar, "^%d$") ~= nil end)
    function vEntry:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.6), 0, 0, w, h, cInputBg, self.vEntry:HasFocus() and C.Acc2 or cModalLine)
    end

    local vHint = vCard:Add("DPanel")
    vHint:Dock(TOP)
    vHint:SetTall(tFixed.hint)
    vHint:SetMouseInputEnabled(false)
    local sHint = "Ton solde : " .. Money(tonumber(ctx.tData.you.money) or 0)
    function vHint:Paint(w, h)
        draw.SimpleText(sHint, F("small"), 0, SUI.R(0.35), C.Muted2)
    end

    local vRecap = ValueBox(vCard, nil, "Sera débité immédiatement", F("bodyb"), C.Txt, F("bodyb"), C.Green, SUI.R(2.7))
    vRecap:DockMargin(0, 0, 0, SUI.R(1.1))
    vRecap.sValue = Money(0)

    local vErr = vCard:Add("DPanel")
    vErr:Dock(TOP)
    vErr:SetTall(SUI.R(1.1))
    vErr:DockMargin(0, 0, 0, SUI.R(0.6))
    vErr:SetMouseInputEnabled(false)
    vErr.sText = ""
    function vErr:Paint(w, h)
        if self.sText ~= "" then
            draw.SimpleText(self.sText, F("btn"), w / 2, h / 2, C.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- recalc() du JS
    function vEntry:OnChange(sValue)
        vRecap.sValue = Money(Digits(sValue))
    end

    -- submitOffer() du JS : mêmes vérifications
    local function Submit()
        local iPrice = Digits(vEntry:GetValue())
        if iPrice <= 0 then vErr.sText = "Entre un montant valide." return end
        if iPrice > (tonumber(ctx.tData.you.money) or 0) then vErr.sText = "Tu n'as pas assez d'argent." return end
        ActCreate(p.id, iPrice)
        vOv:Close()
    end
    function vEntry:OnEnter() Submit() end

    ButtonRow(vCard, "Annuler", "Déposer la demande", function() vOv:Close() end, Submit)

    timer.Simple(0.06, function()
        if IsValid(vEntry) then vEntry:RequestFocus() end
    end)
end

local function OpenConfirmModal(ctx, o)
    local p = ctx.tById[o.product]
    local sName = tostring((p and p.name) or o.productName or o.product or "")
    local iW, iPad = SUI.R(32), SUI.R(1.7)
    local iInner = iW - iPad * 2
    local iRowH = SUI.R(3.05)

    local tSub = SUI.Wrap(sName, F("body"), iInner, 3)
    local iH = iPad * 2 + draw.GetFontHeight(F("title")) + SUI.R(0.25) + #tSub * draw.GetFontHeight(F("body")) + SUI.R(1.3)
        + iRowH * 2 + SUI.R(0.6) + SUI.R(0.9)
        + draw.GetFontHeight(F("smallb")) + SUI.R(1.1) + SUI.R(2.6)

    local vCard, vOv = SUI.Modal(ctx.vWin, iW, iH, { bLocked = true })
    vCard:DockPadding(iPad, iPad, iPad, iPad)

    ModalHead(vCard, "alert", C.Acc2, "Confirmer l'achat", sName, iInner, SUI.R(1.3))

    local vSpend = ValueBox(vCard, "coin", "Vous dépensez", F("bodyb"), C.Muted, F("h2"), C.Gold, iRowH)
    vSpend:DockMargin(0, 0, 0, SUI.R(0.6))
    vSpend.sValue = "- " .. Fmt(o.coinPrice) .. " sunCoins"

    local vGain = ValueBox(vCard, "wallet", "Vous recevez", F("bodyb"), C.Muted, F("h2"), C.Green, iRowH)
    vGain:DockMargin(0, 0, 0, SUI.R(0.9))
    vGain.sValue = "+ " .. Money(o.price)

    local vWarn = vCard:Add("DPanel")
    vWarn:Dock(TOP)
    vWarn:SetTall(draw.GetFontHeight(F("smallb")))
    vWarn:DockMargin(0, 0, 0, SUI.R(1.1))
    vWarn:SetMouseInputEnabled(false)
    function vWarn:Paint(w, h)
        draw.SimpleText("Transaction immédiate et définitive.", F("smallb"), w / 2, 0, C.Muted2, TEXT_ALIGN_CENTER)
    end

    local sOid = o.oid
    ButtonRow(vCard, "Annuler", "Confirmer l'achat", function() vOv:Close() end, function()
        ActBuy(sOid)
        vOv:Close()
    end)
end

-- Étapes du "Comment ça marche ?" (mêmes textes que le HTML)
local function HelpSteps()
    local sB, sG = F("body"), F("bodyb")   -- normal / gras
    local cM, cT, cG, cO = C.Muted, C.Txt, C.Green, C.Gold
    return {
        {
            "Tu veux un produit boutique ?",
            {
                { "Choisis le produit de ton choix et ", sB, cM }, { "pose une offre", sG, cT },
                { " en indiquant le montant en ", sB, cM }, { "argent DarkRP", sG, cG },
                { " que tu es prêt à payer. Ton argent est mis de côté immédiatement.", sB, cM },
            },
        },
        {
            "Un acheteur boutique l'honore",
            {
                { "Un joueur qui possède des ", sB, cM }, { "Suncoins", sG, cO },
                { " voit ton offre, te livre le produit boutique, et récupère en échange l'", sB, cM },
                { "argent", sG, cG }, { " que tu avais proposé.", sB, cM },
            },
        },
        {
            "Toi, tu as des Suncoins ?",
            {
                { "Va dans l'onglet ", sB, cM }, { "Marketplace", sG, cT }, { ", clique sur ", sB, cM },
                { "Acheter", sG, cG }, { " : tes ", sB, cM }, { "Suncoins", sG, cO },
                { " livrent le produit au demandeur et tu encaisses son ", sB, cM },
                { "argent", sG, cG }, { " instantanément.", sB, cM },
            },
        },
    }
end

local function OpenHelpModal(ctx)
    local iW, iPad = SUI.R(39), SUI.R(1.8)
    local iInner = iW - iPad * 2
    local iStepPad = SUI.R(1)
    local iNum = SUI.R(2.3)
    local iTextW = iInner - iStepPad * 2 - iNum - SUI.R(0.9)
    local iLineH = math.Round(SUI.R(0.85) * 1.5)
    local iStepTitleH = draw.GetFontHeight(F("bodyb"))

    -- Mise en page des étapes (une fois)
    local tSteps = HelpSteps()
    local iStepsH = 0
    for _, t in ipairs(tSteps) do
        t.tRich, t.iRichH = RichLayout(t[2], iTextW, iLineH)
        t.iH = SUI.R(0.9) * 2 + iStepTitleH + SUI.R(0.2) + t.iRichH
        iStepsH = iStepsH + t.iH + SUI.R(0.7)
    end

    local sSub = "Échange ton argent DarkRP contre des produits de la boutique."
    local tSub = SUI.Wrap(sSub, F("body"), iInner, 3)
    local iHeadH = draw.GetFontHeight(F("title")) + SUI.R(0.25) + #tSub * draw.GetFontHeight(F("body")) + SUI.R(1.4)
    local iFootH = SUI.R(1.3) + SUI.R(2.6)
    local iH = iPad * 2 + iHeadH + iStepsH + iFootH

    local vCard, vOv = SUI.Modal(ctx.vWin, iW, iH, { bLocked = true })
    vCard:DockPadding(iPad, iPad, iPad, iPad)

    ModalHead(vCard, "help", C.Acc1, "Comment ça marche ?", sSub, iInner, SUI.R(1.4))

    -- Bas : "Ne plus afficher" + "J'ai compris"
    local bAgain = false
    local vFoot = SUI.Container(vCard)
    vFoot:Dock(BOTTOM)
    vFoot:SetTall(SUI.R(2.6))
    vFoot:DockMargin(0, SUI.R(1.3), 0, 0)

    local vClose = vFoot:Add("SUI.Button")
    vClose:SetStyle("accent")
    vClose:SetLabel(SUI.Upper("J'ai compris"))
    vClose:SetFontSize(0.78)
    vClose:Dock(RIGHT)
    vClose:SetWide(vClose:GetContentWide() + SUI.R(1.2))
    function vClose:DoClick()
        -- closeHelp() du JS : DismissHelp si la case est cochée
        if bAgain then file.Write("sunset_marketplace_help.txt", "1") end
        vOv:Close()
    end

    local sAgain = "Ne plus afficher ce message"
    local vAgain = vFoot:Add("DButton")
    vAgain:SetText("")
    vAgain:SetCursor("hand")
    vAgain:Dock(LEFT)
    vAgain:SetWide(SUI.R(1.15) + SUI.R(0.55) + SUI.TextSize(sAgain, F("btn")))
    vAgain.fHover = 0
    vAgain.cTmp = Color(0, 0, 0)
    function vAgain:Paint(w, h)
        local f = Hover(self)
        local iB = SUI.R(1.15)
        local y = math.floor((h - iB) / 2)
        if bAgain then
            draw.RoundedBox(SUI.R(0.32), 0, y, iB, iB, C.Acc2)
            local iI = SUI.R(0.82)
            SUI.DrawIcon("check", (iB - iI) / 2, y + (iB - iI) / 2, iI, C.White)
        else
            SUI.BoxStroke(SUI.R(0.32), 0, y, iB, iB, C.ModalB, C.Stroke2O, math.max(1, SUI.S(1.5)))
        end
        draw.SimpleText(sAgain, F("btn"), iB + SUI.R(0.55), h / 2, SUI.LerpColor(f, C.Muted2, C.Txt, self.cTmp), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        return true
    end
    function vAgain:DoClick()
        SUI.Sound("click")
        bAgain = not bAgain
    end

    -- Étapes (défilement si la fenêtre est trop petite)
    local vSteps = vCard:Add("SUI.Scroll")
    vSteps:Dock(FILL)
    for i, t in ipairs(tSteps) do
        local v = vSteps:Add("DPanel")
        v:Dock(TOP)
        v:SetTall(t.iH)
        v:DockMargin(0, 0, 0, (i < #tSteps) and SUI.R(0.7) or 0)
        v:SetMouseInputEnabled(false)
        local sNum, sTitle = tostring(i), t[1]
        function v:Paint(w, h)
            SUI.BoxStroke(SUI.R(0.8), 0, 0, w, h, cModalCard, cModalLine)
            local x, y = iStepPad, SUI.R(0.9)
            draw.RoundedBox(SUI.R(0.6), x, y, iNum, iNum, cStepNum)
            draw.SimpleText(sNum, F("h2"), x + iNum / 2, y + iNum / 2, C.Acc1, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            x = x + iNum + SUI.R(0.9)
            draw.SimpleText(sTitle, F("bodyb"), x, y, C.Txt)
            y = y + iStepTitleH + SUI.R(0.2)
            DrawRich(t.tRich, x, y, iLineH)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Menu principal
-- ---------------------------------------------------------------------------

-- Index des données reçues (compteurs, textes formatés une fois)
local function IndexData(ctx)
    local d = ctx.tData
    d.products = istable(d.products) and d.products or {}
    d.categories = istable(d.categories) and d.categories or {}
    d.offers = istable(d.offers) and d.offers or {}
    d.you = istable(d.you) and d.you or {}

    local tById, tCount, tCatCount, iMine = {}, {}, {}, 0
    for _, p in ipairs(d.products) do tById[p.id] = p end
    for _, o in ipairs(d.offers) do
        tCount[o.product] = (tCount[o.product] or 0) + 1
        local sCat = o.category or ""
        tCatCount[sCat] = (tCatCount[sCat] or 0) + 1
        if o.mine then iMine = iMine + 1 end
    end
    ctx.tById, ctx.tCount, ctx.tCatCount = tById, tCount, tCatCount
    ctx.sPillMine = tostring(iMine)
    ctx.sPillMarket = tostring(#d.offers)
    ctx.sMoney = Money(tonumber(d.you.money) or 0)
    ctx.sCoins = Fmt(tonumber(d.you.coins) or 0) .. " SunCoins"
end

function Marketplace:OpenMenuLua()
    SUI = SunsetUI
    C = SUI and SUI.Col
    if not SUI then return end
    if IsValid(self.vMenuLua) then
        if not self.vMenuLua.bClosing then return end
        self.vMenuLua:Remove()
    end

    -- Pas de clic sur le fond pour fermer (le #dim du HTML n'en a pas)
    local vMenu, vWin = SUI.CreateMenu({ w = 74, h = 47, bCloseOnDim = false })
    vMenu.bSUI = true
    self.vMenuLua = vMenu

    local ctx = {
        vMenu = vMenu,
        vWin = vWin,
        tData = {},
        sTab = "catalog",
        sProduct = nil,
        sCat = "all",
        sTitle = "",
        sSub = "",
    }
    vMenu.ctx = ctx
    IndexData(ctx)

    -- ----- Barre latérale -----
    local iR = vWin.iRadius or SUI.R(1.2)
    local vSide = vWin:Add("DPanel")
    vSide:Dock(LEFT)
    vSide:SetWide(SUI.R(16.5))
    vSide:DockPadding(SUI.R(1.2), SUI.R(1.2), SUI.R(1.2), SUI.R(1.2))
    function vSide:Paint(w, h)
        draw.RoundedBoxEx(iR, 1, 1, w - 1, h - 2, C.Side, true, false, true, false)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(w - 1, 1, 1, h - 2)
    end

    -- Logo (config) ou repli : tuile dégradée + icône boutique
    local iLogoH = SUI.R(3.8)
    local vBrand = vSide:Add("DPanel")
    vBrand:Dock(TOP)
    vBrand:SetTall(SUI.R(0.2) + iLogoH + SUI.R(0.45) + draw.GetFontHeight(F("h2")) + SUI.R(0.9))
    local vLogo = vBrand:Add("SUI.Image")
    vLogo:SetURL(tostring(Marketplace.Config.LogoURL or ""), "cover")
    function vBrand:PerformLayout(w, h)
        vLogo:SetSize(math.min(SUI.R(12), w), iLogoH)
        vLogo:SetPos(math.floor((w - vLogo:GetWide()) / 2), SUI.R(0.2))
    end
    function vBrand:Paint(w, h)
        if not vLogo:HasImage() then
            local iT = SUI.R(3.2)
            local y = SUI.R(0.2) + math.floor((iLogoH - iT) / 2)
            SUI.Accent(SUI.R(0.9), math.floor((w - iT) / 2), y, iT, iT)
            local iI = SUI.R(1.7)
            SUI.DrawIcon("cart", (w - iI) / 2, y + (iT - iI) / 2, iI, C.White)
        end
        -- texte en dégradé du HTML -> accent uni
        draw.SimpleText("MARKETPLACE", F("h2"), w / 2, SUI.R(0.2) + iLogoH + SUI.R(0.45), C.Acc2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        surface.SetDrawColor(cSideLine)
        surface.DrawRect(0, h - 1, w, 1)
    end

    local iTabH = SUI.R(2.6)
    local vTabs = SUI.Container(vSide)
    vTabs:Dock(TOP)
    vTabs:DockMargin(0, SUI.R(1.1), 0, 0)
    vTabs:SetTall(iTabH * 2 + SUI.R(0.35))
    local vTabCat = SideTab(ctx, vTabs, "catalog", "Boutique", "cart")
    vTabCat:Dock(TOP)
    vTabCat:SetTall(iTabH)
    vTabCat:DockMargin(0, 0, 0, SUI.R(0.35))
    local vTabMarket = SideTab(ctx, vTabs, "market", "Marketplace", "list", "sPillMarket")
    vTabMarket:Dock(TOP)
    vTabMarket:SetTall(iTabH)

    -- Bas : soldes, "Mes demandes", Fermer
    local iGap = SUI.R(0.6)
    local vBottom = SUI.Container(vSide)
    vBottom:Dock(BOTTOM)
    vBottom:DockPadding(0, SUI.R(1), 0, 0)
    function vBottom:Paint(w, h)
        surface.SetDrawColor(cSideLine)
        surface.DrawRect(0, 0, w, 1)
    end

    local vWallet = WalletCard(ctx, vBottom, "Mon argent", "sMoney", C.Green)
    vWallet:Dock(TOP)
    vWallet:DockMargin(0, 0, 0, iGap)
    local vCoins = WalletCard(ctx, vBottom, "Mes SunCoins", "sCoins", C.Gold)
    vCoins:Dock(TOP)
    vCoins:DockMargin(0, 0, 0, iGap)
    local vTabMine = SideTab(ctx, vBottom, "mine", "Mes demandes", "check", "sPillMine")
    vTabMine:Dock(TOP)
    vTabMine:SetTall(iTabH)
    vTabMine:DockMargin(0, 0, 0, iGap)

    local vClose = vBottom:Add("SUI.Button")
    vClose:Dock(TOP)
    vClose:SetTall(SUI.R(2.6))
    vClose:SetStyle("close")
    vClose:SetIcon("x")
    vClose:SetLabel(SUI.Upper("Fermer"))
    vClose:SetFontSize(0.78)
    function vClose:DoClick() Marketplace:CloseMenu() end

    vBottom:SetTall(SUI.R(1) + vWallet:GetTall() + vCoins:GetTall() + iTabH + SUI.R(2.6) + iGap * 3)

    -- ----- Zone principale -----
    local vMain = SUI.Container(vWin)
    vMain:Dock(FILL)

    local iTopH = SUI.R(4.6)
    local iPadX = SUI.R(1.5)
    local vTop = vMain:Add("DPanel")
    vTop:Dock(TOP)
    vTop:SetTall(iTopH)
    vTop:DockPadding(iPadX, math.floor((iTopH - SUI.R(2.3)) / 2), iPadX, math.ceil((iTopH - SUI.R(2.3)) / 2))

    local vBack = vTop:Add("SUI.Button")
    vBack:SetStyle("icon")
    vBack:SetIcon("chevl")
    vBack:Dock(LEFT)
    vBack:SetWide(SUI.R(2.3))
    vBack:DockMargin(0, 0, SUI.R(1), 0)
    vBack:SetVisible(false)
    function vBack:DoClick() ctx.GoBack() end

    local vHelp = vTop:Add("SUI.Button")
    vHelp:SetStyle("icon")
    vHelp:SetIcon("help")
    vHelp:Dock(RIGHT)
    vHelp:SetWide(SUI.R(2.2))
    vHelp:DockMargin(SUI.R(1), SUI.R(0.05), 0, SUI.R(0.05))
    vHelp:SetTooltip("Comment ça marche ?")
    function vHelp:DoClick() OpenHelpModal(ctx) end

    function vTop:Paint(w, h)
        surface.SetDrawColor(cTopBg)
        surface.DrawRect(0, 0, w - 1, h)
        surface.SetDrawColor(C.StrokeO)
        surface.DrawRect(0, h - 1, w - 1, 1)

        local x = vBack:IsVisible() and (vBack:GetX() + vBack:GetWide() + SUI.R(1)) or iPadX
        local iRight = vHelp:GetX() - SUI.R(1)
        local sw = 0
        if ctx.sSub ~= "" then
            sw = draw.SimpleText(ctx.sSub, F("smallb"), iRight, h / 2, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) + SUI.R(1)
        end
        draw.SimpleText(SUI.Ellipsis(ctx.sTitle, F("title"), math.max(0, iRight - sw - x)), F("title"), x, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local vContent = SUI.Container(vMain)
    vContent:Dock(FILL)
    vContent:DockPadding(iPadX, SUI.R(1.2), iPadX, SUI.R(1.2))

    -- ----- Rendu (render() du JS) -----
    -- bAnim = changement de vue (fondu, défilement en haut) ; sinon nouvelles
    -- données : on garde l'onglet, le filtre, la position et les popups ouverts
    function ctx.Render(bAnim)
        local fScroll = 0
        if not bAnim and IsValid(ctx.vScroll) then fScroll = ctx.vScroll:GetVBar():GetScroll() end

        local p = ctx.sProduct and ctx.tById[ctx.sProduct]
        if p then
            ctx.sTitle = SUI.Upper(tostring(p.name or "Produit"))
            ctx.sSub = SUI.Upper((ctx.tCount[p.id] or 0) .. " demande(s)")
        else
            ctx.sProduct = nil
            local tT = tTitles[ctx.sTab] or tTitles.catalog
            ctx.sTitle, ctx.sSub = SUI.Upper(tT[1]), SUI.Upper(tT[2])
        end
        vBack:SetVisible(p ~= nil)
        vTop:InvalidateLayout()

        vContent:Clear()
        local vPage = SUI.Container(vContent)
        vPage:Dock(FILL)
        if bAnim then
            vPage:SetAlpha(0)
            vPage:AlphaTo(255, 0.2)
        end

        local fnPage = p and Pages.product or Pages[ctx.sTab] or Pages.catalog
        local vScroll = fnPage(ctx, vPage, p)
        ctx.vScroll = vScroll

        if fScroll > 0 and IsValid(vScroll) then
            vContent:InvalidateLayout(true)
            LayoutNow(vPage)
            LayoutNow(vPage)
            vScroll:GetVBar():SetScroll(fScroll)
            -- filet : si la hauteur n'était pas encore connue, on réessaie après la frame
            timer.Simple(0, function()
                if IsValid(vScroll) and vScroll:GetVBar():GetScroll() < fScroll then
                    vScroll:GetVBar():SetScroll(fScroll)
                end
            end)
        end
    end

    function ctx.SetTab(sKey)
        ctx.sTab, ctx.sProduct = sKey, nil
        ctx.Render(true)
    end
    function ctx.SetCat(sId)
        ctx.sCat = sId
        ctx.Render(true)
    end
    function ctx.OpenProduct(sId)
        ctx.sProduct = sId
        ctx.Render(true)
    end
    function ctx.GoBack()
        ctx.sProduct = nil
        ctx.Render(true)
    end
    function ctx.OpenOffer(sId)
        local p = ctx.tById[sId]
        if p then OpenOfferModal(ctx, p) end
    end
    function ctx.OpenConfirm(sOid)
        for _, o in ipairs(ctx.tData.offers) do
            if o.oid == sOid then return OpenConfirmModal(ctx, o) end
        end
    end

    -- MPUpdate() du JS : nouvelles données, la vue courante est conservée
    function ctx.Update(tData)
        ctx.tData = tData
        IndexData(ctx)
        if ctx.sProduct and not ctx.tById[ctx.sProduct] then ctx.sProduct = nil end
        ctx.Render(false)
    end

    -- Polling (même cadence que le Think du cadre HTML) ; la 1re demande part
    -- tout de suite (gmod.Ready du HTML)
    function vMenu:OnThink()
        if self.bClosing then return end
        if (self.fNextReq or 0) > CurTime() then return end
        self.fNextReq = CurTime() + (Marketplace.Config.PollInterval or 3)
        ReqData()
    end

    function vMenu:OnClose()
        if Marketplace.vMenuLua == self then Marketplace.vMenuLua = nil end
    end
    function vMenu:OnRemoved()
        if Marketplace.vMenuLua == self then Marketplace.vMenuLua = nil end
    end

    -- Dernières données connues : le serveur ne renvoie rien si rien n'a changé
    -- depuis son dernier envoi (réouverture rapide), le menu ne reste pas vide
    local tLast = isstring(self.sDernierJsonLua) and util.JSONToTable(self.sDernierJsonLua)
    if istable(tLast) then
        ctx.sJson = self.sDernierJsonLua
        ctx.tData = tLast
        IndexData(ctx)
    end
    ctx.Render(true)

    -- Aide au premier lancement (SHOWHELP du HTML)
    if file.Read("sunset_marketplace_help.txt", "DATA") ~= "1" then
        OpenHelpModal(ctx)
    end
end

-- Données reçues (net "Marketplace:Data") : appelé par Marketplace:PushData.
-- Renvoie true si le menu Lua les a prises (la version HTML n'est alors pas ouverte).
function Marketplace:PushDataLua(sJson)
    if not isstring(sJson) then return false end
    self.sDernierJsonLua = sJson

    local vMenu = self.vMenuLua
    if not IsValid(vMenu) or vMenu.bClosing or not vMenu.ctx then return false end
    local ctx = vMenu.ctx
    if ctx.sJson == sJson then return true end   -- rien de neuf : pas de reconstruction

    local tData = util.JSONToTable(sJson)
    if not istable(tData) then return true end
    ctx.sJson = sJson
    ctx.Update(tData)
    return true
end
]=])

