-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_78f626bfb296.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_sunseteasy_doorram/lua/","sunset_doorram/sh_config.lua",[=[
--[[
    Sunset Door Ram
    Mini-jeu de belier sur les fading doors (Billy's Keypads).

    Le policier vise une fading door avec le belier (clic droit pour epauler),
    une barre horizontale apparait avec un curseur qui fait des allers-retours :
        - vert (centre)  : la porte cede en 1 coup
        - orange         : 2 coups
        - rouge (bords)  : 3 coups

    Quand la porte cede, elle s'ouvre EN CONTINU comme un keypad cracke : seul un
    keypad colle au prop peut ensuite la refermer (voir gms_bkeypads/sh_fading_doors.lua).
]]

SDR = SDR or {}
SDR.Config = SDR.Config or {}

-- Zones du curseur
SDR.ZONE_GREEN  = 1
SDR.ZONE_ORANGE = 2
SDR.ZONE_RED    = 3

-- Etat d'une porte pour le joueur qui la vise (calcule par le serveur, le client le demande
-- avant d'afficher quoi que ce soit : le mandat n'est pas une information client)
SDR.STATUS_OK          = 1 -- la porte peut etre enfoncee : mini-jeu affiche
SDR.STATUS_NO_WARRANT  = 2 -- le proprietaire n'est ni recherche, ni mandate, ni arrete
SDR.STATUS_ALREADY     = 3 -- la porte est deja enfoncee et maintenue ouverte

-- Duree (secondes) d'un aller simple du curseur (gauche -> droite).
-- Plus c'est court, plus le mini-jeu est difficile.
SDR.Config.SweepTime = 1.1

-- Demi-largeur des zones, en fraction de la barre, de part et d'autre du centre.
-- 0.07 = zone verte de 14% de la barre au total.
SDR.Config.GreenSize = .07
SDR.Config.OrangeSize = .22

-- Progression apportee par un coup selon la zone touchee.
-- Avec un total de 3 a atteindre : vert = 1 coup, orange = 2 coups, rouge = 3 coups.
SDR.Config.ProgressNeeded = 3
SDR.Config.Progress = {
    [SDR.ZONE_GREEN]  = 3,
    [SDR.ZONE_ORANGE] = 1.5,
    [SDR.ZONE_RED]    = 1
}

-- Temps (secondes) sans coup au bout duquel la porte "recupere" (progression remise a zero)
SDR.Config.ProgressTimeout = 45

-- Delai (secondes) entre deux coups de belier. Tant qu'il n'est pas ecoule, le clic ne
-- fait rien du tout : ni animation, ni paquet reseau, ni progression sur la porte.
-- Le belier de DarkRP impose lui aussi 2.5 s apres un coup reussi.
SDR.Config.HitCooldown = 2.5

-- Distance maximale (unites source) entre le joueur et le point touche.
-- DarkRP utilise 100 unites pour le belier sur les fading doors.
SDR.Config.MaxDistance = 100

-- Exiger, comme DarkRP, que le proprietaire du prop soit recherche, mandate ou arrete ?
-- false = la police peut enfoncer n'importe quelle fading door.
SDR.Config.RequireWarrant = true

-- Sons joues au joueur qui tape
SDR.Config.Sounds = {
    [SDR.ZONE_GREEN]  = "buttons/button17.wav",
    [SDR.ZONE_ORANGE] = "buttons/lightswitch2.wav",
    [SDR.ZONE_RED]    = "buttons/combine_button_locked.wav",
    ["open"]          = "physics/metal/metal_box_break1.wav"
}
]=])
A("addons/opti_sunseteasy_doorram/lua/","sunset_doorram/sh_doorram.lua",[=[
-- Logique partagee du mini-jeu de belier (le client dessine, le serveur tranche)

SDR = SDR or {}

-- La porte est-elle une fading door geree par Billy's Keypads ?
function SDR:IsFadingDoor(eEntity)
    if not IsValid(eEntity) then return false end
    if not bKeypads or not bKeypads.FadingDoors then return false end

    return bKeypads.FadingDoors:IsFadingDoor(eEntity)
end

-- Position du curseur (0 = extreme gauche, 1 = extreme droite) a un instant donne.
-- Aller-retour continu : les deux realms utilisent la meme formule et la meme horloge,
-- c'est ce qui permet au serveur de verifier ce que le client annonce.
function SDR:GetCursorPos(fTime)
    local fPeriod = SDR.Config.SweepTime * 2
    local fPhase = (fTime % fPeriod) / fPeriod

    -- Le Clamp rattrape les arrondis flottants en bout de balayage
    return math.Clamp(fPhase < .5 and fPhase * 2 or 2 - fPhase * 2, 0, 1)
end

-- Zone touchee pour une position de curseur donnee
function SDR:GetZone(fPos)
    local fDistance = math.abs(fPos - .5)

    if fDistance <= SDR.Config.GreenSize then return SDR.ZONE_GREEN end
    if fDistance <= SDR.Config.OrangeSize then return SDR.ZONE_ORANGE end

    return SDR.ZONE_RED
end

-- Progression deja infligee a une porte (0 si elle a eu le temps de "recuperer")
function SDR:GetProgress(eEntity)
    if not IsValid(eEntity) then return 0 end

    local fLastHit = eEntity:GetNWFloat("SDR_LastHit", 0)
    if fLastHit <= 0 or CurTime() - fLastHit > SDR.Config.ProgressTimeout then return 0 end

    return eEntity:GetNWFloat("SDR_Progress", 0)
end

-- Reprise de la regle de DarkRP : on n'enfonce la porte d'un joueur que s'il est
-- recherche, mandate ou arrete (cf. door_ram/shared.lua)
function SDR:CanRamOwner(pOwner)
    if not SDR.Config.RequireWarrant then return true end
    if not IsValid(pOwner) or not pOwner:IsPlayer() then return false end

    return pOwner.warranted == true or pOwner:isWanted() or pOwner:isArrested()
end

-- Le joueur peut-il enfoncer cette porte ?
function SDR:CanRam(pPlayer, eEntity)
    if not IsValid(pPlayer) or not SDR:IsFadingDoor(eEntity) then return false end

    local pOwner = eEntity.CPPIGetOwner and eEntity:CPPIGetOwner() or nil

    return SDR:CanRamOwner(pOwner)
end
]=])
A("addons/opti_sunseteasy_drogue_cocainesystem/lua/","itemstore/items/mkcocaine_resellbox.lua",[=[
ITEM.Name = "Boîte de Cocaine"
ITEM.Description = "Quelques kilos par ici."
ITEM.Model = "models/props_junk/cardboard_box003a.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false

// We save the uniqueid to be save should the ingredients config order or item count change
function ITEM:SaveData(ent)
	self:SetData("CocaineAmount", ent:GetCocaineAmount())
end

// Get the list id using the uniqueid and set it in the entity
function ITEM:LoadData(ent)
	local m_amount = self:GetData("CocaineAmount")
	if m_amount then
		ent:SetCocaineAmount(m_amount)
	else
		SafeRemoveEntity(ent)
	end
end

function ITEM:Drop(ply,con,slot,ent)
	if not IsValid(ent) then return end
    ent:CPPISetOwner(ply)
end]=])
A("addons/opti_sunseteasy_drogue_cocainesystem/lua/","mkcocaine/client/cl_functions.lua",[=[
MKCocaine.ScrW = MKCocaine.ScrW or ScrW()
MKCocaine.ScrH = MKCocaine.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKCocaine.ScrW end
RY = RY or function(y) return y / 1080 * MKCocaine.ScrH end

function MKCocaine:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKCocaine:GetConst("sFonts", sFont) then return end

    -- Memoize the font name so we don't rebuild the string every frame for every text
    MKCocaine.tFontNameCache = MKCocaine.tFontNameCache or { [true] = {}, [false] = {} }
    local tByFont = MKCocaine.tFontNameCache[b3D2D][sFont]
    if not tByFont then tByFont = {} MKCocaine.tFontNameCache[b3D2D][sFont] = tByFont end

    local sFontName = tByFont[iSize]
    if not sFontName then
        sFontName = ((b3D2D and "MKCocaine:Font:3D2D:%s:%i" or "MKCocaine:Font:%s:%i")):format(sFont, iSize)
        tByFont[iSize] = sFontName
    end

    if not MKCocaine.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKCocaine.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKCocaine:Font3D2D(sFont, iSize)
    return MKCocaine:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
MKCocaine.tWrapCache = MKCocaine.tWrapCache or {}
function MKCocaine:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	-- The wrapped result only changes with its inputs (text is static), so cache it
	-- instead of re-measuring every word every frame. Cleared on resolution change.
	local sCacheKey = ("%s|%s|%s|%s"):format(sText, iSizeMax, sFont, iMaxLines)
	local sCached = MKCocaine.tWrapCache[sCacheKey]
	if sCached then return sCached end

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local size = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if size then
			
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

	MKCocaine.tWrapCache[sCacheKey] = sShouldDraw
	return sShouldDraw

end

-- Load particles
game.AddParticles("particles/zclib_vfx.pcf")
PrecacheParticleSystem("zclib_sell")

-- Play the money particle
function MKCocaine:MoneyParticle(vecPos, angPos, eEntity)

    vecPos = vecPos or Vector()
    angPos = angPos or Angle()
    eEntity = eEntity or NULL

    ParticleEffect("zclib_sell", vecPos, angPos, eEntity)

end]=])
A("addons/opti_sunseteasy_drogue_cocainesystem/lua/","mkcocaine/client/cl_hooks.lua",[=[
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKCocaine:OnScreenSizeChanged", function()

    MKCocaine.ScrW = ScrW()
    MKCocaine.ScrH = ScrH()

    MKCocaine.tRegistedFonts = {}

    -- The wrapped-text result depends on the rendered font size (resolution-dependent)
    MKCocaine.tWrapCache = {}

end)]=])
A("addons/opti_sunseteasy_drogue_cocainesystem/lua/","mkcocaine/client/cl_interfaces.lua",[=[
-- Show the start menu
function MKCocaine:ShowStartMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkcocaine_panel" then return end
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKCocaine:GetColor("blue_bg1"))

    WasiedImgur:GetMaterial(MKCocaine.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(1782, 580, 1500, 580, 0)

    end)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonStartPanel", 300, 1150, 2965, 420, function() 

        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(1, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Revendiquer cette tente", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

end

-- Show the main menu
function MKCocaine:ShowMainMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkcocaine_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKCocaine:GetColor("blue_bg1"))

    draw.RoundedBox(0, 100, 100, 850, 420, MKCocaine:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKCocaine:Font3D2D("Bold", 150), 525, 295, MKCocaine:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKCocaine:GetColor("blue_bg2"))
    draw.SimpleText("Tablette de production", MKCocaine:Font3D2D("Bold", 150), 1830, 295, MKCocaine:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKCocaine.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    draw.RoundedBox(0, 100, 900, 3365, 380, MKCocaine:GetColor("blue_bg2"))
    draw.SimpleText(("Cocaine Produite: %s kg"):format(iCocaineAmount), MKCocaine:Font3D2D("Bold", 160), 3565/2, 1080, MKCocaine:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonProduc", 100, 1850, 1645, 420, function()
    
        if eEntity.iMenuId == 9 then return end
        eEntity.iMenuId = 9

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Voir la production", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonResell", 1825, 1850, 1645, 420, function()
    
        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(6, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Revendre la production", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonShop", 100, 1350, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Accèdez a la boutique", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonLevel", 100, 560, 850, 300, function()
    
        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(5, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Acheter un niveau", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 100), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Shop menu
function MKCocaine:ShowShopMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkcocaine_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKCocaine:GetColor("blue_bg1"))

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonBoostProduc", 100, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 3 then return end
        eEntity.iMenuId = 3
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de production", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonBoostResell", 100, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 4 then return end
        eEntity.iMenuId = 4
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de revente", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonBoostSpeed", 100, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 5 then return end
        eEntity.iMenuId = 5
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de vitesses", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonSilent", 3365/2 + 120, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 6 then return end
        eEntity.iMenuId = 6
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Machine silencieuse", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonAuto", 3365/2 + 120, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 7 then return end
        eEntity.iMenuId = 7
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Production automatique", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonStock", 3365/2 + 120, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 8 then return end
        eEntity.iMenuId = 8
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Stockage", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    draw.SimpleText("Les achats de boosts sont permanant", MKCocaine:Font3D2D("Bold", 180), 3565/2, 1530, MKCocaine:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Produc menu
function MKCocaine:ShowBoostProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkcocaine_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iProducBoost = eEntity:GetBoostProducLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKCocaine:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKCocaine:GetColor("blue_bg2"))

    local tConfig = MKCocaine.Config.ShopConfig["boost_produc"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKCocaine:GetColor((iProducBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKCocaine:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonBoostBuyProduc", 100, 530, 3365, 420, function() 

        if iProducBoost == tConfig.iMaxLevel then return end
        
        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_produc")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iProducBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iProducBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKCocaine:AutoWrapText(tConfig.sDesc, 2900, MKCocaine:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKCocaine:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKCocaine:Font3D2D("Bold", 130), 160, 1080, MKCocaine:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Resell menu
function MKCocaine:ShowBoostResellMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkcocaine_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iResellBoost = eEntity:GetBoostResellLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKCocaine:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKCocaine:GetColor("blue_bg2"))

    local tConfig = MKCocaine.Config.ShopConfig["boost_resell"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKCocaine:GetColor((iResellBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKCocaine:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonBoostBuyResell", 100, 530, 3365, 420, function() 

        if iResellBoost == tConfig.iMaxLevel then return end

        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_resell")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iResellBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iResellBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKCocaine:AutoWrapText(tConfig.sDesc, 2900, MKCocaine:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKCocaine:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKCocaine:Font3D2D("Bold", 130), 160, 1080, MKCocaine:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Speed menu
function MKCocaine:ShowBoostSpeedMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkcocaine_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKCocaine:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKCocaine:GetColor("blue_bg2"))

    local tConfig = MKCocaine.Config.ShopConfig["boost_speed"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKCocaine:GetColor((iSpeedBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKCocaine:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonBoostBuySpeed", 100, 530, 3365, 420, function() 

        if iSpeedBoost == tConfig.iMaxLevel then return end

        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_speed")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSpeedBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iSpeedBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKCocaine:AutoWrapText(tConfig.sDesc, 2900, MKCocaine:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKCocaine:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKCocaine:Font3D2D("Bold", 130), 160, 1080, MKCocaine:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Silent menu
function MKCocaine:ShowBoostSilentMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkcocaine_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iSilentBoost = eEntity:GetBoostSilentLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKCocaine:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKCocaine:GetColor("blue_bg2"))

    local tConfig = MKCocaine.Config.ShopConfig["boost_silent"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKCocaine:GetColor((iSilentBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("%s%%"):format((1 - i * tConfig.iBoostPerLevel) * 100), MKCocaine:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonBoostBuySilent", 100, 530, 3365, 420, function() 

        if iSilentBoost == tConfig.iMaxLevel then return end

        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_silent")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSilentBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (%s%%) - %i SunCoins"):format((1 - (iSilentBoost+1) * tConfig.iBoostPerLevel) * 100, tConfig.iCoinsPrice)), MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKCocaine:AutoWrapText(tConfig.sDesc, 2900, MKCocaine:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKCocaine:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKCocaine:Font3D2D("Bold", 130), 160, 1080, MKCocaine:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost AutoProduc menu
function MKCocaine:ShowBoostAutoMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkcocaine_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local bAutoProduc = eEntity:GetAutoProduc()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKCocaine:GetColor("blue_bg1"))

    local tConfig = MKCocaine.Config.ShopConfig["produc_auto"]
    w3d.Create("DButton", "MKCocaine:Tablet:ButtonBoostBuyAutoProduc", 100, 100, 3365, 420, function() 

        if bAutoProduc then return end

        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("produc_auto")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((bAutoProduc and "Boost achetée" or ("Acheter la production automatique - %i SunCoins"):format(tConfig.iCoinsPrice)), MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKCocaine:AutoWrapText(tConfig.sDesc, 2900, MKCocaine:Font3D2D("Bold", 130), 8)
    
    draw.RoundedBox(0, 100, 600, 3365, 1180, MKCocaine:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKCocaine:Font3D2D("Bold", 130), 160, 660, MKCocaine:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Stock menu
function MKCocaine:ShowBoostStockMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkcocaine_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local iStockBoost = eEntity:GetBoostStockLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKCocaine:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKCocaine:GetColor("blue_bg2"))

    local tConfig = MKCocaine.Config.ShopConfig["boost_stock"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKCocaine:GetColor((iStockBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKCocaine:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonBoostBuyStock", 100, 530, 3365, 420, function() 

        if iStockBoost == tConfig.iMaxLevel then return end

        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_stock")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iStockBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iStockBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKCocaine:AutoWrapText(tConfig.sDesc, 2900, MKCocaine:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKCocaine:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKCocaine:Font3D2D("Bold", 130), 160, 1080, MKCocaine:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

end

-- Show the produc menu
local iLerpTime = 0
function MKCocaine:ShowProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkcocaine_panel" then return end

    local iLevel, iCocaineAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetCocaineAmount(), 2)
    local bProducStart = eEntity:GetProducStarted()

    local iMaxStock = MKCocaine:CalculateMaxStock(eEntity)

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKCocaine:GetColor("blue_bg1"))
    draw.RoundedBox(0, 1747, 600, 40, 1150, color_black)

    draw.RoundedBox(0, 100, 100, 850, 420, MKCocaine:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKCocaine:Font3D2D("Bold", 150), 525, 295, MKCocaine:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKCocaine:GetColor("blue_bg2"))
    draw.SimpleText("Tablette de production", MKCocaine:Font3D2D("Bold", 150), 1830, 295, MKCocaine:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKCocaine.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    local iStockSeed, iStockSoil, iStockWater, iStockFertilizer = eEntity:GetSeedStock(), eEntity:GetSoilStock(), eEntity:GetWaterStock(), eEntity:GetFertilizerStock()

    draw.RoundedBox(0, 100, 600, 1550, 260, MKCocaine:GetColor("blue_bg2"))
    draw.SimpleText(("Feuilles de coca: %i/%i"):format(iStockSeed, iMaxStock), MKCocaine:Font3D2D("Bold", 140), 180, 730, MKCocaine:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonSeed", 1430, 640, 180, 180, function()

        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(1, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKCocaine.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 895, 1550, 260, MKCocaine:GetColor("blue_bg2"))
    draw.SimpleText(("Éther: %i/%i"):format(iStockSoil, iMaxStock), MKCocaine:Font3D2D("Bold", 140), 180, 1020, MKCocaine:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonSoil", 1430, 935, 180, 180, function()

        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(2, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKCocaine.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1185, 1550, 260, MKCocaine:GetColor("blue_bg2"))
    draw.SimpleText(("Acide: %i/%i"):format(iStockWater, iMaxStock), MKCocaine:Font3D2D("Bold", 140), 180, 1310, MKCocaine:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonWater", 1430, 1225, 180, 180, function()

        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(3, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKCocaine.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1475, 1550, 260, MKCocaine:GetColor("blue_bg2"))
    draw.SimpleText(("Bicarbonate: %i/%i"):format(iStockFertilizer, iMaxStock), MKCocaine:Font3D2D("Bold", 140), 180, 1600, MKCocaine:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonFertilizer", 1430, 1515, 180, 180, function()

        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(4, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKCocaine.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 1885, 600, 1550, 340, MKCocaine:GetColor("blue_bg2"))
    draw.SimpleText(("Cocaine Produite: %s kg"):format(iCocaineAmount), MKCocaine:Font3D2D("Bold", 150), 2650, 760, MKCocaine:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1000, 1550, 340, MKCocaine:GetColor("blue_bg2"))
    draw.SimpleText(("Valeur: %s"):format(DarkRP.formatMoney(MKCocaine:CalculateValuesCocaine(eEntity))), MKCocaine:Font3D2D("Bold", 150), 2650, 1160, MKCocaine:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1400, 1550, 340, MKCocaine:GetColor("blue_bg2"))

    local iCalcProduc = MKCocaine:CalculatuteProducTime(eEntity)
    local iStartTime = eEntity:GetProducStartTime()
    local iTimeProduc = (eEntity:GetProducStarted() and iStartTime > 0) and (CurTime() - iStartTime) or 0

    local iPercentage = math.Clamp((iTimeProduc / iCalcProduc) * 100, 0, 100)
    iLerpTime = Lerp(FrameTime() * 2, iLerpTime, math.Clamp((iTimeProduc / iCalcProduc), 0, 1) * 1550)

    draw.RoundedBox(0, 1885, 1400, iLerpTime, 340, MKCocaine:GetColor("green_bg2"))

    if eEntity:GetProducStarted() then
        draw.SimpleText(("%i%%"):format(iPercentage), MKCocaine:Font3D2D("Bold", 150), 2650, 1560, MKCocaine:GetColor("white"), 1, 1)
    end

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonStartStop", 100, 1850, 1632, 420, function()

        net.Start("MKCocaine:ActionsEntity")
            net.WriteUInt(4, 8)
            net.WriteEntity(eEntity)
            net.WriteBool(not bProducStart)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText((bProducStart and "Arrêter la production" or "Lancer la production"), MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKCocaine:Tablet:ButtonReturn", 1807, 1850, 1632, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKCocaine:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKCocaine:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKCocaine:GetColor("white"), 1, 1)
    end, false)

end

local tMenuTable = {

    [0] = function(eEntity) MKCocaine:ShowStartMenu(eEntity) end,
    [1] = function(eEntity) MKCocaine:ShowMainMenu(eEntity) end,
    [2] = function(eEntity) MKCocaine:ShowShopMenu(eEntity) end,
    [3] = function(eEntity) MKCocaine:ShowBoostProducMenu(eEntity) end,
    [4] = function(eEntity) MKCocaine:ShowBoostResellMenu(eEntity) end,
    [5] = function(eEntity) MKCocaine:ShowBoostSpeedMenu(eEntity) end,
    [6] = function(eEntity) MKCocaine:ShowBoostSilentMenu(eEntity) end,
    [7] = function(eEntity) MKCocaine:ShowBoostAutoMenu(eEntity) end,
    [8] = function(eEntity) MKCocaine:ShowBoostStockMenu(eEntity) end,
    [9] = function(eEntity) MKCocaine:ShowProducMenu(eEntity) end

}

function MKCocaine:Show3D2DMenu(iMenuId, eEntity)

    if not isnumber(iMenuId) then return end

    if tMenuTable[iMenuId] then
        tMenuTable[iMenuId](eEntity)
    end

end]=])
A("addons/opti_sunseteasy_drogue_cocainesystem/lua/","mkcocaine/client/cl_network.lua",[=[
-- When a player do a action with a menu and receive a response
net.Receive("MKCocaine:ActionsMenu", function()

    local iAction = net.ReadUInt(8)
    if iAction == 1 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkcocaine_panel" then return end

        ePanel.iMenuId = 1

    elseif iAction == 2 then

        local ePanel = net.ReadEntity()
        if not IsValid(ePanel) or ePanel:GetClass() ~= "mkcocaine_panel" then return end

        MKCocaine:MoneyParticle(ePanel:GetPos(), Angle(), ePanel)
        surface.PlaySound("buttons/lightswitch2.wav")

    elseif iAction == 3 then

        MKCocaine:MoneyParticle(LocalPlayer():GetPos(), Angle(), LocalPlayer())
        surface.PlaySound("buttons/lightswitch2.wav")

    end

end)]=])
A("addons/opti_sunseteasy_drogue_cocainesystem/lua/","mkcocaine/libraries/cl_w3d_vgui.lua",[=[
-- This library has been created by Wasied on may2022
-- You are allowed to use it anywhere but you must credit the author (Wasied)
-- I do not provide any support to this library. You can still try opening an issue on GitHub to get help.
-- Have fun, Wasied.

w3d = {}
w3d.tCache = w3d.tCache or { tButtons = {} }

--[[-------------------------------------------------]]--
--[[                   LOCAL CACHE                   ]]--
--[[     As we need to optimize the best we can,     ]]--
--[[   I'm trying to CPU-optimize everything I can   ]]--
--[[-------------------------------------------------]]--

local tVGUIList = {}
local pLocal

--[[-----------------]]--
--[[ LOCAL FUNCTIONS ]]--
--[[-----------------]]--

-- Clear buttons from the cache when they are not existing anymore
local function ClearButtonsCache()

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        if SysTime() - RealFrameTime() > tInfos.iLastTime then
            w3d.tCache.tButtons[sId] = nil
        end
    end

end

--[[------------------]]--
--[[ PUBLIC FUNCTIONS ]]--
--[[------------------]]--

-- Start 3D2D context
function w3d.Start3D2D(vecTarget, angTarget, iScale, iUseDistance)

    if not IsValid(pLocal) then
        pLocal = LocalPlayer()
    end

    cam.Start3D2D(vecTarget, angTarget, iScale)

    local tTrace = pLocal:GetEyeTrace()
    local vecHitPos = util.IntersectRayWithPlane(tTrace.StartPos, tTrace.Normal, vecTarget, angTarget:Up())

    if iUseDistance and tTrace.StartPos:DistToSqr(vecTarget) > iUseDistance then
    
        w3d.tCache.iMouseX = nil
        w3d.tCache.iMouseY = nil
    
    elseif vecHitPos then
        
        local vecDelta = vecTarget - vecHitPos

        w3d.tCache.iMouseX = vecDelta:Dot(-angTarget:Forward()) / iScale
        w3d.tCache.iMouseY = vecDelta:Dot(-angTarget:Right()) / iScale
    
    end

    return true

end

-- End 3D2D context
function w3d.End3D2D()

    cam.End3D2D()
    return true

end

-- Get the mouse position relative to the screen
function w3d.GetMousePos()
    return w3d.tCache.iMouseX or 0, w3d.tCache.iMouseY or 0
end

-- Check if the mouse is hovering something on the screen
function w3d.IsHovered(x, y, w, h)

    local iMouseX, iMouseY = w3d.GetMousePos()

    if iMouseX and iMouseY then
        return iMouseX >= x and iMouseX <= x + w and iMouseY >= y and iMouseY <= y + h
    end

end

-- Create a new vgui element
function w3d.Create(sType, sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    if not isfunction(tVGUIList[sType]) then return false, "Invalid vgui type (#1)" end
    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end

    tVGUIList[sType](sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

end

-- Remove a vgui element
function w3d.Remove(sId)

    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end
    w3d.tCache.tButtons[sId] = nil 

end

-- Recreate the table of the buttons
function w3d.ReworkButtonsTable()

    local tButtons = {}

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        tInfos.sId = sId
        table.insert(tButtons, tInfos)
    end

    return tButtons

end

--[[-----------]]--
--[[ OUR HOOKS ]]--
--[[-----------]]--

-- Called when the player press the primary attack button
hook.Add("KeyPress", "w3d:KeyPress", function(pPlayer, iKey)

    if not IsFirstTimePredicted() then return end
    if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return end
    if iKey ~= IN_USE then return end

    ClearButtonsCache()

    for i, tInfos in ipairs(w3d.ReworkButtonsTable() or {}) do

        if tInfos.bHovered and not tInfos.bNoButton and tInfos.iCooldown <= os.time() then
            tInfos.iCooldown = os.time() + 2
            tInfos.fcCallback(tInfos.sId)
            hook.Run("w3d:ButtonPressed", tInfos.sId)
        end

    end

end)

--[[----------------------------------------------------]]--
--[[             CUSTOM 3D2D VGUI ELEMENTS              ]]--
--[[  In order to make the usage easy, I created some   ]]--
--[[  predefined elements that you can easily create.   ]]--
--[[----------------------------------------------------]]--

-- Button creation callback
local function CreateButton(sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    local bHovered = w3d.IsHovered(x, y, w, h)
    bNoButton = bNoButton or false

    -- Paint the button (custom or by default)
    if isfunction(fcPaint) then
        fcPaint(x, y, w, h, bHovered)
    else
        
        surface.SetDrawColor(bHovered and Color(87, 75, 144, 220) or Color(48, 57, 82, 200))
        surface.DrawRect(x, y, w, h)

        draw.SimpleText("Wasied", "Trebuchet24", x + w / 2, y + h / 2, color_white, 1, 1)

    end

    -- Make a default callback just to show it works
    if not isfunction(fcCallback) then
        fcCallback = function()
            chat.AddText(Color(0, 110, 255), "Such a great developer! This is the default callback function")
        end
    end

    -- Register the button in order to make it clickable
    w3d.tCache.tButtons[sId] = { x = x, y = y, w = w, h = h, bHovered = bHovered, fcCallback = fcCallback, iLastTime = SysTime(), iCooldown = os.time(), bNoButton = bNoButton }

end
tVGUIList["DButton"] = CreateButton]=])
A("addons/opti_sunseteasy_drogue_cocainesystem/lua/","mkcocaine/libraries/cl_wasiedimgur.lua",[=[
-- just because joeyyfrench is so fucking stupid, we need to rework it entirely just for mkprod...
-- and make it 2000% easier because why tf is it that hard?

WasiedImgur = WasiedImgur or {}
WasiedImgur.Cache = {}
WasiedImgur.CacheExpire = {}
WasiedImgur.Downloading = {}
WasiedImgur.DownloadQueue = {}

-- Some configurations
local iCacheDuration = 10 * 60 -- How long the image will be memory-stored before being automatically deleted

-- Get the filename based on a imgur link
function WasiedImgur:GetFilenameFromLink(sLink)
    return string.match(sLink, "i%.imgur%.com/(.+)$")
end

-- Download an imgur image and return the material containing the image
-- Warning: This must be a link with this format: i.imgur.com/XXX.XXX
function WasiedImgur:DownloadFromImgur(sImageLink, fcSuccess, fcError)

    if not string.match(sImageLink, "^https?://i%.imgur%.com/[%w%p]+%.%a%a%a%a?$") then
        return fcError(("Invalid imgur link format: '%s'"):format(sImageLink))
    end

    http.Fetch(sImageLink, function(sData)

        if not file.IsDir("wasied_imgur", "DATA") then
            file.CreateDir("wasied_imgur")
        end

        local sFilename = "wasied_imgur/"..self:GetFilenameFromLink(sImageLink)
        file.Write(sFilename, sData)

        if isfunction(fcSuccess) then
        
            local mMaterial = Material(("../data/%s"):format(sFilename))
            fcSuccess(mMaterial)
        
        end

        -- SUNSET 16/12/2026 : le fichier reste sur le disque. Quand le jeu recharge ses textures
        -- (alt-tab en plein écran, 2e jeu lancé...), il relit l'image depuis ce fichier. Il était effacé
        -- ici : le logo et l'étoile VIP devenaient des carrés de couleur jusqu'au redémarrage du jeu.

    end, function(sError)

        if isfunction(fcError) then
            fcError(("Unable to download image '%s' from HTTP. Error: %s"):format(sImageLink, sError))
        end

    end)

end

-- Get a material or download it if it's not already existing
function WasiedImgur:GetMaterial(sLink, fcHasCallback)

    -- If the cache exists, call the draw function
    if WasiedImgur.Cache[sLink] then

        WasiedImgur.CacheExpire[sLink] = CurTime() + iCacheDuration
        if isfunction(fcHasCallback) then fcHasCallback(WasiedImgur.Cache[sLink]) end

        return WasiedImgur.Cache[sLink]

    end

    -- If not, then download it and do not draw
    if WasiedImgur.Downloading[sLink] then return end
    WasiedImgur.Downloading[sLink] = true

    -- Insert it to the download queue
    local iIdx = table.insert(WasiedImgur.DownloadQueue, {
        sLink = sLink,
        fcDo = function()
            WasiedImgur:DownloadFromImgur(sLink, function(mMaterial)
                
                WasiedImgur.Cache[sLink] = mMaterial
                WasiedImgur.CacheExpire[sLink] = CurTime() + iCacheDuration

                WasiedImgur.Downloading[sLink] = nil

                -- Remmove it from the download queue
                for i, tData in ipairs(WasiedImgur.DownloadQueue) do
                    if tData.sLink == sLink then
                        table.remove(WasiedImgur.DownloadQueue, i)
                        break
                    end
                end

                fcHasCallback(mMaterial)

                -- Trigger the next download if there's any
                if WasiedImgur.DownloadQueue[1] then
                    WasiedImgur.DownloadQueue[1].fcDo()
                end

            end, function(sError)

                WasiedImgur.Downloading[sLink] = nil

                -- Remmove it from the download queue
                for i, tData in ipairs(WasiedImgur.DownloadQueue) do
                    if tData.sLink == sLink then
                        table.remove(WasiedImgur.DownloadQueue, i)
                        break
                    end
                end

                print("WasiedImgur Error: ", sError)

            end)
        end
    })

    if iIdx == 1 then
        WasiedImgur.DownloadQueue[1].fcDo()
    end

end

-- Create the timer that will clear the cache
timer.Create("WasiedImgur:ClearCache", 5, 0, function()
    ProtectedCall(function()
    
        local iCur = CurTime()

        for sLink, iExpireAt in pairs(WasiedImgur.CacheExpire) do
            
            if iExpireAt < iCur then
                WasiedImgur.Cache[sLink] = nil
                WasiedImgur.CacheExpire[sLink] = nil
            end
        
        end
    
    end)
end)]=])
A("addons/opti_sunseteasy_drogue_cocainesystem/lua/","mkcocaine/sh_config.lua",[=[
-- Distance to see the cocaine tablet
MKCocaine.Config.DistanceCocaineTablet = 500 ^ 2

-- Distance to take action on the tablet
MKCocaine.Config.DistanceActionTablet = 150 ^ 2

-- Logo of the cocaine system
MKCocaine.Config.LogoImgur = "https://i.imgur.com/XffiGVO.png"

-- Default sound level
MKCocaine.Config.DefaultSoundLevel = 100

-- Jobs who can use the tablet and sell
MKCocaine.Config.JobsTablet = {
    ["Cocaine"] = true,
}

-- Icon of basket
MKCocaine.Config.IconBasket = "https://i.imgur.com/O1uTxwx.png"

-- Price of a kg of cocaine
MKCocaine.Config.PriceCocaine = 17000

-- Time to produce a cocaine
MKCocaine.Config.TimeToProduce = 60

-- Percent of produce per level
MKCocaine.Config.PercentProducePerLevel = 0.02

-- Default amount of cocaine produced
MKCocaine.Config.DefaultAmountProduce = 0.1

-- Default amount max of a stock
MKCocaine.Config.DefaultMaxStock = 5

-- Price of a stock
MKCocaine.Config.StockPrice = 10

-- Max level on a tablet
MKCocaine.Config.MaxLevelTablet = 10

-- Price of a level of tablet
MKCocaine.Config.TabletPrice = 2500

-- Tablet Shop configuration
MKCocaine.Config.ShopConfig = {

    ["boost_produc"] = {
        bIsBoost = true,
        sName = "Boost de production",
        sDesc = "Augmente la production globale de Cocaine, permettant de générer plus de récoltes à chaque cycle. Idéal pour maximiser vos profits rapidement !",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_resell"] = {
        bIsBoost = true,
        sName = "Boost de revente",
        sDesc = "Augmente le prix de revente de votre production. Obtenez des marges plus élevées et maximisez vos revenus à chaque transaction.",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_speed"] = {
        bIsBoost = true,
        sName = "Boost de vitesse",
        sDesc = "Accélère le processus de croissance de vos plants, réduisant le temps d'attente pour une récolte prête. Plus rapide, plus rentable !",
        iCoinsPrice = 200,
        iMaxLevel = 4,
        iBoostPerLevel = 0.125
    },
    
    ["boost_silent"] = {
        bIsBoost = true,
        sName = "Machine silencieuse",
        sDesc = "Réduit la bruit de votre production, diminuant les risques d'attirer l'attention. Restez discret tout en produisant à pleine capacité.",
        iCoinsPrice = 200,
        iMaxLevel = 3,
        iBoostPerLevel = 0.25
    },
    
    ["produc_auto"] = {
        bIsBoost = false,
        sName = "Production automatique",
        sDesc = "Automatise la récolte de votre production. Détendez-vous pendant que vos machines travaillent pour vous !",
        iCoinsPrice = 500,
        iMaxLevel = 1,
        iBoostPerLevel = 3600
    },
    
    ["boost_stock"] = {
        bIsBoost = true,
        sName = "Stockage amélioré",
        sDesc = "Augmente la capacité de stockage de vos ingrédients essentiels à la production. Ne laissez plus une pénurie freiner vos activités lucratives !",
        iCoinsPrice = 200,
        iMaxLevel = 3,
        iBoostPerLevel = 1
    },
    
    

}]=])
A("addons/opti_sunseteasy_drogue_cocainesystem/lua/","mkcocaine/sh_constants.lua",[=[
MKCocaine.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKCocaine.Constants["cColors"] = {

	["white"] = color_white,

    ["blue_bg1"] = Color(27, 28, 37),
    ["blue_bg2"] = Color(19, 21, 29),
    ["blue_bg3"] = Color(11, 12, 19),
    ["blue_bg4"] = Color(23, 25, 44),
	["blue_bg5"] = Color(10, 167, 214),

	["gray_bg1"] = Color(114, 110, 110),

	["red_bg1"] = Color(192, 57, 43),
	["red_bg2"] = Color(128, 23, 11),

	["green_bg1"] = Color(46, 179, 25),
	["green_bg2"] = Color(30, 110, 18),
	["green_bg3"] = Color(25, 105, 13),
    ["green_bg4"] = Color(39, 174, 96),
    ["green_bg5"] = Color(76, 209, 55),

	["yellow_bg1"] = Color(253, 138, 7),
	["yellow_bg2"] = Color(221, 112, 10)

}

-- Query allowed types
MKCocaine.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}]=])
A("addons/opti_sunseteasy_drogue_cocainesystem/lua/","mkcocaine/shared/sh_functions.lua",[=[
-- Get a const from the table MKCocaine.Constants
function MKCocaine:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKCocaine.Constants[sCategoryName] then
        return false, error("MKCocaine.Constants[sCategory] is not a valid category")
    end

    return MKCocaine.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKCocaine.Utils
function MKCocaine:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKCocaine:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKCocaine.Constants
function MKCocaine:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKCocaine.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKCocaine.Constants
function MKCocaine:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKCocaine.Constants["cColors"][sColorName]

end

-- Get a time played formatted
function MKCocaine:GetFormattedTime(iTime, iType)

    iTime = iTime or 60
    iType = iType or 4

    local iHours = math.floor(iTime / 3600)
    local iMinutes = math.floor((iTime % 3600) / 60)
    local iRemainSeconds = iTime % 60

    local tTypes = {
        [1] = iHours,
        [2] = iMinutes,
        [3] = iRemainSeconds,
        [4] = iTime
    }

    return tTypes[iType]

end

-- Find a package by his unique id
function MKCocaine:GetPackageByID(sConfigId)

    if not isstring(sConfigId) then
        return false, error("sConfigId is not valid string")
    end

    local tConfig = MKCocaine.Config.ShopConfig
    for sId, t in pairs(tConfig) do
        if sId == sConfigId then return t end
    end

    return false

end

function MKCocaine:CalculateMaxStock(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKCocaine.Config.ShopConfig["boost_stock"]
    local iStockBoost = eEntity:GetBoostStockLevel()

    local iBoost = (tConfig.iBoostPerLevel * iStockBoost) + 1
    return (MKCocaine.Config.DefaultMaxStock * iBoost)

end

function MKCocaine:CalculatuteProducTime(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKCocaine.Config.ShopConfig["boost_speed"]
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    local iTime = ((tConfig.iBoostPerLevel) * iSpeedBoost) + 1
    return math.Round(MKCocaine.Config.TimeToProduce / iTime)

end

function MKCocaine:CalculateValuesCocaine(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKCocaine.Config.ShopConfig["boost_resell"]
    local iResellBoost = eEntity:GetBoostResellLevel()

    local iCocaineAmount = math.Round(eEntity:GetCocaineAmount(), 2)
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1

    return ((MKCocaine.Config.PriceCocaine * iCocaineAmount) * iBoost)

end

function MKCocaine:CalculateValuesCocainePlayer(iResellBoost, iCocaineAmount)

    iResellBoost = iResellBoost or 0
    iCocaineAmount = iCocaineAmount or 0

    local tConfig = MKCocaine.Config.ShopConfig["boost_resell"]
    local iBoost = (tConfig.iBoostPerLevel * iResellBoost) + 1

    return ((MKCocaine.Config.PriceCocaine * iCocaineAmount) * iBoost)

end

-- Calculate the sound level of the entity
function MKCocaine:CalculateSoundLevel(iBoostLevel)

    iBoostLevel = iBoostLevel or 0
    local tBoosts = {
        [0] = 70,
        [1] = 52.5,
        [2] = 35,
        [3] = 17.5,
        [4] = 0
    }

    return tBoosts[iBoostLevel]

end

function MKCocaine:CalculateAmountCocaine(eEntity)

    if not IsValid(eEntity) then return end

    local tConfig = MKCocaine.Config.ShopConfig["boost_produc"]

    local iEntityLevel = eEntity:GetTabletLevel()
    local iProducBoost = eEntity:GetBoostProducLevel()

    local iAmountPerLevel = (MKCocaine.Config.PercentProducePerLevel * iEntityLevel)
    local iBoost = (tConfig.iBoostPerLevel * iProducBoost) + 1

    return ((MKCocaine.Config.DefaultAmountProduce * iBoost) + (MKCocaine.Config.DefaultAmountProduce * iAmountPerLevel))

end]=])
A("addons/opti_sunseteasy_drogue_methsystem/lua/","itemstore/items/mkmeth_resellbox.lua",[=[
ITEM.Name = "Boîte de Meth"
ITEM.Description = "Quelques kilos par ici."
ITEM.Model = "models/zerochain/zmlab/zmlab_transportcrate_full.mdl"
ITEM.Base = "base_darkrp"
ITEM.Stackable = false
ITEM.DropStack = false

// We save the uniqueid to be save should the ingredients config order or item count change
function ITEM:SaveData(ent)
	self:SetData("MethAmount", ent:GetMethAmount())
end

// Get the list id using the uniqueid and set it in the entity
function ITEM:LoadData(ent)
	local m_amount = self:GetData("MethAmount")
	if m_amount then
		ent:SetMethAmount(m_amount)
	else
		SafeRemoveEntity(ent)
	end
end

function ITEM:Drop(ply,con,slot,ent)
	if not IsValid(ent) then return end
    ent:CPPISetOwner(ply)
end]=])
A("addons/opti_sunseteasy_drogue_methsystem/lua/","mkmeth/client/cl_functions.lua",[=[
MKMeth.ScrW = MKMeth.ScrW or ScrW()
MKMeth.ScrH = MKMeth.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKMeth.ScrW end
RY = RY or function(y) return y / 1080 * MKMeth.ScrH end

function MKMeth:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKMeth:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKMeth:Font:3D2D:%s:%i" or "MKMeth:Font:%s:%i")):format(sFont, iSize)

    if not MKMeth.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKMeth.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKMeth:Font3D2D(sFont, iSize)
    return MKMeth:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
function MKMeth:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local size = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if size then
			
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

-- Load particles
game.AddParticles("particles/zclib_vfx.pcf")
PrecacheParticleSystem("zclib_sell")

-- Play the money particle
function MKMeth:MoneyParticle(vecPos, angPos, eEntity)

    vecPos = vecPos or Vector()
    angPos = angPos or Angle()
    eEntity = eEntity or NULL

    ParticleEffect("zclib_sell", vecPos, angPos, eEntity)

end]=])
A("addons/opti_sunseteasy_drogue_methsystem/lua/","mkmeth/client/cl_hooks.lua",[=[
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKMeth:OnScreenSizeChanged", function()

    MKMeth.ScrW = ScrW()
    MKMeth.ScrH = ScrH()

    MKMeth.tRegistedFonts = {}

end)]=])
A("addons/opti_sunseteasy_drogue_methsystem/lua/","mkmeth/client/cl_interfaces.lua",[=[
-- Show the start menu
function MKMeth:ShowStartMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))

    WasiedImgur:GetMaterial(MKMeth.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(1782, 580, 1500, 580, 0)

    end)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonStartPanel", 300, 1150, 2965, 420, function() 

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(1, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Revendiquer cette tente", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the main menu
function MKMeth:ShowMainMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))

    draw.RoundedBox(0, 100, 100, 850, 420, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKMeth:Font3D2D("Bold", 150), 525, 295, MKMeth:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText("Tablette de production", MKMeth:Font3D2D("Bold", 150), 1830, 295, MKMeth:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKMeth.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    draw.RoundedBox(0, 100, 900, 3365, 380, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Meth Produite: %s kg"):format(iMethAmount), MKMeth:Font3D2D("Bold", 160), 3565/2, 1080, MKMeth:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonProduc", 100, 1850, 1645, 420, function()
    
        if eEntity.iMenuId == 9 then return end
        eEntity.iMenuId = 9

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Voir la production", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonResell", 1825, 1850, 1645, 420, function()
    
        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(6, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Revendre la production", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonShop", 100, 1350, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Accèdez a la boutique", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonLevel", 100, 560, 850, 300, function()
    
        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(5, 8)
            net.WriteEntity(eEntity)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Acheter un niveau", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 100), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Shop menu
function MKMeth:ShowShopMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostProduc", 100, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 3 then return end
        eEntity.iMenuId = 3
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de production", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostResell", 100, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 4 then return end
        eEntity.iMenuId = 4
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de revente", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostSpeed", 100, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 5 then return end
        eEntity.iMenuId = 5
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Boost de vitesses", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonSilent", 3365/2 + 120, 100, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 6 then return end
        eEntity.iMenuId = 6
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Machine silencieuse", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonAuto", 3365/2 + 120, 500, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 7 then return end
        eEntity.iMenuId = 7
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Production automatique", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonStock", 3365/2 + 120, 900, 3365/2 - 20, 360, function() 
    
        if eEntity.iMenuId == 8 then return end
        eEntity.iMenuId = 8
    
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText("Stockage", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    draw.SimpleText("Les achats de boosts sont permanant", MKMeth:Font3D2D("Bold", 180), 3565/2, 1530, MKMeth:GetColor("white"), 1, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Produc menu
function MKMeth:ShowBoostProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local iProducBoost = eEntity:GetBoostProducLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKMeth:GetColor("blue_bg2"))

    local tConfig = MKMeth.Config.ShopConfig["boost_produc"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKMeth:GetColor((iProducBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKMeth:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostBuyProduc", 100, 530, 3365, 420, function() 

        if iProducBoost == tConfig.iMaxLevel then return end
        
        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_produc")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iProducBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iProducBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKMeth:AutoWrapText(tConfig.sDesc, 2900, MKMeth:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKMeth:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKMeth:Font3D2D("Bold", 130), 160, 1080, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Resell menu
function MKMeth:ShowBoostResellMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local iResellBoost = eEntity:GetBoostResellLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKMeth:GetColor("blue_bg2"))

    local tConfig = MKMeth.Config.ShopConfig["boost_resell"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKMeth:GetColor((iResellBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKMeth:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostBuyResell", 100, 530, 3365, 420, function() 

        if iResellBoost == tConfig.iMaxLevel then return end

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_resell")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iResellBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format((1 + (iResellBoost + 1) * tConfig.iBoostPerLevel), tConfig.iCoinsPrice)), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKMeth:AutoWrapText(tConfig.sDesc, 2900, MKMeth:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKMeth:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKMeth:Font3D2D("Bold", 130), 160, 1080, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Speed menu
function MKMeth:ShowBoostSpeedMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local iSpeedBoost = eEntity:GetBoostSpeedLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKMeth:GetColor("blue_bg2"))

    local tConfig = MKMeth.Config.ShopConfig["boost_speed"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKMeth:GetColor((iSpeedBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKMeth:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostBuySpeed", 100, 530, 3365, 420, function() 

        if iSpeedBoost == tConfig.iMaxLevel then return end

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_speed")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSpeedBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iSpeedBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKMeth:AutoWrapText(tConfig.sDesc, 2900, MKMeth:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKMeth:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKMeth:Font3D2D("Bold", 130), 160, 1080, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Silent menu
function MKMeth:ShowBoostSilentMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local iSilentBoost = eEntity:GetBoostSilentLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKMeth:GetColor("blue_bg2"))

    local tConfig = MKMeth.Config.ShopConfig["boost_silent"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKMeth:GetColor((iSilentBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("%s%%"):format((1 - i * tConfig.iBoostPerLevel) * 100), MKMeth:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostBuySilent", 100, 530, 3365, 420, function() 

        if iSilentBoost == tConfig.iMaxLevel then return end

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_silent")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iSilentBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (%s%%) - %i SunCoins"):format((1 - (iSilentBoost+1) * tConfig.iBoostPerLevel) * 100, tConfig.iCoinsPrice)), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKMeth:AutoWrapText(tConfig.sDesc, 2900, MKMeth:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKMeth:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKMeth:Font3D2D("Bold", 130), 160, 1080, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost AutoProduc menu
function MKMeth:ShowBoostAutoMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local bAutoProduc = eEntity:GetAutoProduc()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))

    local tConfig = MKMeth.Config.ShopConfig["produc_auto"]
    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostBuyAutoProduc", 100, 100, 3365, 420, function() 

        if bAutoProduc then return end

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("produc_auto")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((bAutoProduc and "Boost achetée" or ("Acheter la production automatique - %i SunCoins"):format(tConfig.iCoinsPrice)), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKMeth:AutoWrapText(tConfig.sDesc, 2900, MKMeth:Font3D2D("Bold", 130), 8)
    
    draw.RoundedBox(0, 100, 600, 3365, 1180, MKMeth:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKMeth:Font3D2D("Bold", 130), 160, 660, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the Boost Stock menu
function MKMeth:ShowBoostStockMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local iStockBoost = eEntity:GetBoostStockLevel()

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))
    draw.RoundedBox(0, 100, 100, 3365, 380, MKMeth:GetColor("blue_bg2"))

    local tConfig = MKMeth.Config.ShopConfig["boost_stock"]
    local iBarW = 3365 / tConfig.iMaxLevel - 50

    for i = 1, tConfig.iMaxLevel do
        draw.RoundedBox(0, 140 + (i - 1) * (iBarW + 40), 140, iBarW, 300, MKMeth:GetColor((iStockBoost >= i and "green_bg1" or "gray_bg1")))
        draw.SimpleText(("x%s"):format(1 + i * tConfig.iBoostPerLevel), MKMeth:Font3D2D("Bold", 130), 140 + (i - 1) * (iBarW + 40) + iBarW / 2, 290, color_black, 1, 1)
    end

    w3d.Create("DButton", "MKMeth:Tablet:ButtonBoostBuyStock", 100, 530, 3365, 420, function() 

        if iStockBoost == tConfig.iMaxLevel then return end

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(2, 8)
            net.WriteEntity(eEntity)
            net.WriteString("boost_stock")
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "green_bg1" or "green_bg3")))
        draw.SimpleText((iStockBoost == tConfig.iMaxLevel and "Niveau max atteint" or ("Acheter un boost (x%s) - %i SunCoins"):format(1 + (iStockBoost + 1) * tConfig.iBoostPerLevel, tConfig.iCoinsPrice)), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    local sDescription = MKMeth:AutoWrapText(tConfig.sDesc, 2900, MKMeth:Font3D2D("Bold", 130), 5)
    
    draw.RoundedBox(0, 100, 1015, 3365, 780, MKMeth:GetColor("blue_bg2"))
    draw.DrawText(sDescription, MKMeth:Font3D2D("Bold", 130), 160, 1080, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 100, 1850, 3365, 420, function() 
    
        if eEntity.iMenuId == 2 then return end
        eEntity.iMenuId = 2
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

-- Show the produc menu
local iLerpTime = 0
function MKMeth:ShowProducMenu(eEntity)

    if not IsValid(eEntity) or eEntity:GetClass() ~= "mkmeth_panel" then return end

    local iLevel, iMethAmount = eEntity:GetTabletLevel(), math.Round(eEntity:GetMethAmount(), 2)
    local bProducStart = eEntity:GetProducStarted()

    local iMaxStock = MKMeth:CalculateMaxStock(eEntity)

    draw.RoundedBox(0, 0, 0, 3565, 2370, MKMeth:GetColor("blue_bg1"))
    draw.RoundedBox(0, 1747, 600, 40, 1150, color_black)

    draw.RoundedBox(0, 100, 100, 850, 420, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Niveau: %i"):format(iLevel), MKMeth:Font3D2D("Bold", 150), 525, 295, MKMeth:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1030, 100, 1620, 420, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText("Tablette de production", MKMeth:Font3D2D("Bold", 150), 1830, 295, MKMeth:GetColor("white"), 1, 1)

    WasiedImgur:GetMaterial(MKMeth.Config.LogoImgur, function(mIcon)
        
        surface.SetDrawColor(color_white)
        surface.SetMaterial(mIcon)
        surface.DrawTexturedRectRotated(3070, 300, 700, 280, 0)

    end)

    local iStockSeed, iStockSoil, iStockWater, iStockFertilizer = eEntity:GetSeedStock(), eEntity:GetSoilStock(), eEntity:GetWaterStock(), eEntity:GetFertilizerStock()

    draw.RoundedBox(0, 100, 600, 1550, 260, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Ammoniac: %i/%i"):format(iStockSeed, iMaxStock), MKMeth:Font3D2D("Bold", 140), 180, 730, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonSeed", 1430, 640, 180, 180, function()

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(1, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKMeth.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 895, 1550, 260, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Éphédrine: %i/%i"):format(iStockSoil, iMaxStock), MKMeth:Font3D2D("Bold", 140), 180, 1020, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonSoil", 1430, 935, 180, 180, function()

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(2, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKMeth.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1185, 1550, 260, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Acide: %i/%i"):format(iStockWater, iMaxStock), MKMeth:Font3D2D("Bold", 140), 180, 1310, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonWater", 1430, 1225, 180, 180, function()

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(3, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKMeth.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 100, 1475, 1550, 260, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Aluminium: %i/%i"):format(iStockFertilizer, iMaxStock), MKMeth:Font3D2D("Bold", 140), 180, 1600, MKMeth:GetColor("white"), 0, 1)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonFertilizer", 1430, 1515, 180, 180, function()

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(3, 8)
            net.WriteEntity(eEntity)
            net.WriteUInt(4, 8)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)

        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "yellow_bg2" or "yellow_bg1")))

        WasiedImgur:GetMaterial(MKMeth.Config.IconBasket, function(mIcon)
        
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(x + w/2, y + h/2, w - RX(60), h - RY(60), 0)
    
        end)

    end, false)

    draw.RoundedBox(0, 1885, 600, 1550, 340, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Meth Produite: %s kg"):format(iMethAmount), MKMeth:Font3D2D("Bold", 150), 2650, 760, MKMeth:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1000, 1550, 340, MKMeth:GetColor("blue_bg2"))
    draw.SimpleText(("Valeur: %s"):format(DarkRP.formatMoney(MKMeth:CalculateValuesMeth(eEntity))), MKMeth:Font3D2D("Bold", 150), 2650, 1160, MKMeth:GetColor("white"), 1, 1)

    draw.RoundedBox(0, 1885, 1400, 1550, 340, MKMeth:GetColor("blue_bg2"))

    local iTimeProduc = eEntity:GetTimeProduc()
    local iCalcProduc = MKMeth:CalculatuteProducTime(eEntity)

    local iPercentage = math.Clamp((iTimeProduc / iCalcProduc) * 100, 0, 100)
    iLerpTime = Lerp(FrameTime() * 2, iLerpTime, (iTimeProduc / iCalcProduc) * 1550)

    draw.RoundedBox(0, 1885, 1400, iLerpTime, 340, MKMeth:GetColor("green_bg2"))

    if eEntity:GetProducStarted() then
        draw.SimpleText(("%i%%"):format(iPercentage), MKMeth:Font3D2D("Bold", 150), 2650, 1560, MKMeth:GetColor("white"), 1, 1)
    end

    w3d.Create("DButton", "MKMeth:Tablet:ButtonStartStop", 100, 1850, 1632, 420, function()

        net.Start("MKMeth:ActionsEntity")
            net.WriteUInt(4, 8)
            net.WriteEntity(eEntity)
            net.WriteBool(not bProducStart)
        net.SendToServer()

    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "blue_bg3" or "blue_bg2")))
        draw.SimpleText((bProducStart and "Arrêter la production" or "Lancer la production"), MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 170), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

    w3d.Create("DButton", "MKMeth:Tablet:ButtonReturn", 1807, 1850, 1632, 420, function() 
    
        if eEntity.iMenuId == 1 then return end
        eEntity.iMenuId = 1
        
    end, function(x, y, w, h, bHovered)
        draw.RoundedBox(0, x, y, w, h, MKMeth:GetColor((bHovered and "red_bg1" or "red_bg2")))
        draw.SimpleText("Retourner en arrière", MKMeth:Font3D2D((bHovered and "Bold" or "Medium"), 150), x + w / 2, y + h / 2, MKMeth:GetColor("white"), 1, 1)
    end, false)

end

local tMenuTable = {

    [0] = function(eEntity) MKMeth:ShowStartMenu(eEntity) end,
    [1] = function(eEntity) MKMeth:ShowMainMenu(eEntity) end,
    [2] = function(eEntity) MKMeth:ShowShopMenu(eEntity) end,
    [3] = function(eEntity) MKMeth:ShowBoostProducMenu(eEntity) end,
    [4] = function(eEntity) MKMeth:ShowBoostResellMenu(eEntity) end,
    [5] = function(eEntity) MKMeth:ShowBoostSpeedMenu(eEntity) end,
    [6] = function(eEntity) MKMeth:ShowBoostSilentMenu(eEntity) end,
    [7] = function(eEntity) MKMeth:ShowBoostAutoMenu(eEntity) end,
    [8] = function(eEntity) MKMeth:ShowBoostStockMenu(eEntity) end,
    [9] = function(eEntity) MKMeth:ShowProducMenu(eEntity) end

}

function MKMeth:Show3D2DMenu(iMenuId, eEntity)

    if not isnumber(iMenuId) then return end

    if tMenuTable[iMenuId] then
        tMenuTable[iMenuId](eEntity)
    end

end]=])

