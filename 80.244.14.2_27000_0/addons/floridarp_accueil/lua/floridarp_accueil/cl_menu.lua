-- oink.industries
-- lua source: addons/floridarp_accueil/lua/floridarp_accueil/cl_menu.lua
-- Interface de bienvenue Florida RP (client).
-- Le contenu se modifie dans sh_reglement.lua, pas ici.
local fond = Material("floridarp_accueil/fond.png", "smooth")
local logo = Material("floridarp_accueil/logo.png", "smooth")
local ouvert

local blanc = Color(247, 249, 253)
local texte = Color(224, 232, 241)
local discret = Color(164, 183, 205)
local bleu = Color(29, 94, 210)
local rouge = Color(226, 49, 70)
local sombre = Color(13, 23, 39, 248)

local function couperTexte(contenu, police, largeur)
    surface.SetFont(police)
    local lignes = {}
    local function ajouteParagraphe(paragraphe)
        local ligne = ""
        for mot in paragraphe:gmatch("%S+") do
            local essai = ligne == "" and mot or (ligne .. " " .. mot)
            if ligne ~= "" and surface.GetTextSize(essai) > largeur then
                lignes[#lignes + 1] = ligne
                ligne = mot
            else
                ligne = essai
            end
        end
        lignes[#lignes + 1] = ligne
    end
    for paragraphe in (contenu .. "\n"):gmatch("(.-)\n") do
        ajouteParagraphe(paragraphe)
    end
    return lignes
end

local function dessinerImage(mat, x, y, w, h)
    if mat:IsError() then return false end
    surface.SetDrawColor(255, 255, 255)
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(x, y, w, h)
    return true
end

local function ouvrirAccueil()
    if IsValid(ouvert) then return end
    local config = FloridaRPReglement
    if not config then return end

    local sw, sh = ScrW(), ScrH()
    local scale = math.Clamp(sh / 1080, 0.75, 1.4)
    local function px(n) return math.floor(n * scale + 0.5) end

    surface.CreateFont("FloridaRPAccueil_Titre", {font = "Roboto", size = px(29), weight = 750, extended = true})
    surface.CreateFont("FloridaRPAccueil_Section", {font = "Roboto", size = px(23), weight = 750, extended = true})
    surface.CreateFont("FloridaRPAccueil_Regle", {font = "Roboto", size = px(19), weight = 700, extended = true})
    surface.CreateFont("FloridaRPAccueil_Texte", {font = "Roboto", size = px(18), weight = 400, extended = true})
    surface.CreateFont("FloridaRPAccueil_Bouton", {font = "Roboto", size = px(20), weight = 700, extended = true})
    surface.CreateFont("FloridaRPAccueil_Aide", {font = "Roboto", size = px(15), weight = 400, extended = true})

    local cadre = vgui.Create("DFrame")
    ouvert = cadre
    cadre:SetSize(sw, sh)
    cadre:SetPos(0, 0)
    cadre:SetTitle("")
    cadre:ShowCloseButton(false)
    cadre:SetDraggable(false)
    cadre:SetSizable(false)
    cadre:SetDeleteOnClose(true)
    cadre:MakePopup()

    cadre.Paint = function(_, w, h)
        surface.SetDrawColor(10, 15, 23)
        surface.DrawRect(0, 0, w, h)
        -- Image complète, sans déformation ni recadrage du titre.
        local ratio = math.min(w / 1672, h / 941)
        local iw, ih = 1672 * ratio, 941 * ratio
        local y = (h - ih) / 2
        if not dessinerImage(fond, (w - iw) / 2, y, iw, ih) then
            draw.SimpleText("Bienvenue sur Florida RP", "FloridaRPAccueil_Titre", w / 2, px(44), blanc, TEXT_ALIGN_CENTER)
        end
        surface.SetDrawColor(6, 12, 22, 38)
        surface.DrawRect(0, 0, w, h)
    end

    -- Le panneau se place à gauche, laissant la scène de police visible à droite.
    local marge = px(28)
    local panelW = math.min(sw - marge * 2, math.max(px(610), math.floor(sw * 0.47)))
    local panelX = marge
    local panelY = math.min(math.floor(sh * 0.27), sh - px(420))
    panelY = math.max(marge, panelY)
    local panelH = sh - panelY - marge
    local pad = px(20)
    local box = vgui.Create("DPanel", cadre)
    box:SetPos(panelX, panelY)
    box:SetSize(panelW, panelH)
    box.Paint = function(_, w, h)
        draw.RoundedBox(px(16), 0, 0, w, h, sombre)
        local inner = w - pad * 2
        local tier = math.floor(inner / 3)
        surface.SetDrawColor(bleu)
        surface.DrawRect(pad, px(8), tier, px(3))
        surface.SetDrawColor(blanc)
        surface.DrawRect(pad + tier, px(8), tier, px(3))
        surface.SetDrawColor(rouge)
        surface.DrawRect(pad + tier * 2, px(8), inner - tier * 2, px(3))
    end

    local header = vgui.Create("DPanel", box)
    header:SetPos(pad, px(17))
    header:SetSize(panelW - pad * 2, px(67))
    header.Paint = function(_, w, h)
        local lw = math.min(px(180), math.floor(w * 0.35))
        if not dessinerImage(logo, 0, (h - lw / 3) / 2, lw, lw / 3) then
            draw.SimpleText("Florida RP", "FloridaRPAccueil_Section", 0, h / 2, blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        draw.SimpleText("Règlement du serveur", "FloridaRPAccueil_Section", lw + px(12), h / 2, blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local footerH = px(82)
    local scrollY = px(90)
    local scroll = vgui.Create("DScrollPanel", box)
    scroll:SetPos(pad, scrollY)
    scroll:SetSize(panelW - pad * 2, math.max(px(60), panelH - scrollY - footerH))
    local barre = scroll:GetVBar()
    barre:SetWide(px(10))
    barre.Paint = function(_, w, h)
        draw.RoundedBox(px(5), 0, 0, w, h, Color(32, 45, 64))
    end
    barre.btnUp.Paint = function() end
    barre.btnDown.Paint = function() end
    barre.btnGrip.Paint = function(_, w, h)
        draw.RoundedBox(px(5), 1, 0, w - 2, h, Color(104, 134, 173))
    end

    local largeurTexte = scroll:GetWide() - px(10) - px(28)
    surface.SetFont("FloridaRPAccueil_Texte")
    local _, lh = surface.GetTextSize("Ag")
    local lineHeight = lh + px(5)
    surface.SetFont("FloridaRPAccueil_Regle")
    local _, th = surface.GetTextSize("Ag")
    local titleHeight = th + px(4)

    local function nouveauBloc(hauteur, paint)
        local item = vgui.Create("DPanel", scroll:GetCanvas())
        item:Dock(TOP)
        item:DockMargin(0, 0, px(6), px(7))
        item:SetTall(hauteur)
        item.Paint = paint
        return item
    end

    local function section(titre)
        nouveauBloc(px(42), function(_, w, h)
            surface.SetDrawColor(bleu)
            surface.DrawRect(0, px(9), px(3), h - px(18))
            draw.SimpleText(titre, "FloridaRPAccueil_Section", px(12), h / 2, blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end)
    end

    local function bloc(titre, contenu, carte)
        local lignes = couperTexte(contenu, "FloridaRPAccueil_Texte", largeurTexte)
        local titres = titre and couperTexte(titre, "FloridaRPAccueil_Regle", largeurTexte) or {}
        local inset = px(10)
        local espaceTitre = #titres > 0 and (#titres * titleHeight + px(4)) or 0
        local hauteur = inset * 2 + espaceTitre + #lignes * lineHeight
        nouveauBloc(hauteur, function(_, w, h)
            if carte then
                draw.RoundedBox(px(8), 0, 0, w, h, Color(255, 255, 255, 11))
            end
            local y = inset
            for _, ligne in ipairs(titres) do
                draw.SimpleText(ligne, "FloridaRPAccueil_Regle", inset, y, blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                y = y + titleHeight
            end
            if #titres > 0 then y = y + px(4) end
            for _, ligne in ipairs(lignes) do
                draw.SimpleText(ligne, "FloridaRPAccueil_Texte", inset, y, texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                y = y + lineHeight
            end
        end)
    end

    section("Introduction")
    bloc(nil, table.concat(config.introduction, "\n\n"), false)
    section("Un système d'assurance pour tous")
    bloc(nil, table.concat(config.assurance, "\n\n"), true)
    section("Les fondamentaux du Roleplay")
    bloc(nil, "Ces règles de base s'appliquent à tous les joueurs, quel que soit leur métier ou leur statut.", false)
    for _, regle in ipairs(config.bases) do
        bloc(regle.titre, regle.texte, true)
    end
    bloc(nil, config.noteBases, false)
    section("Règlement général du serveur")
    for _, regle in ipairs(config.regles) do
        bloc(regle.titre, regle.texte, true)
    end

    local bouton = vgui.Create("DButton", box)
    bouton:SetText("")
    bouton:SetPos(pad, panelH - footerH + px(12))
    bouton:SetSize(panelW - pad * 2, px(42))
    bouton:SetCursor("hand")
    bouton.Paint = function(self, w, h)
        local couleur = self:IsHovered() and Color(42, 114, 235) or bleu
        draw.RoundedBox(px(8), 0, 0, w, h, couleur)
        draw.SimpleText("J'accepte le règlement", "FloridaRPAccueil_Bouton", w / 2, h / 2, blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    bouton.DoClick = function()
        if IsValid(cadre) then cadre:Close() end
    end

    local aide = vgui.Create("DLabel", box)
    aide:SetPos(pad, panelH - px(26))
    aide:SetSize(panelW - pad * 2, px(20))
    aide:SetFont("FloridaRPAccueil_Aide")
    aide:SetTextColor(discret)
    aide:SetContentAlignment(5)
    aide:SetText("Pour revoir le règlement : !regles")
end

net.Receive("FloridaRPAccueil_Ouvrir", ouvrirAccueil)
concommand.Add("floridarp_regles", ouvrirAccueil)

hook.Add("InitPostEntity", "FloridaRPAccueil_PremiereConnexion", function()
    timer.Simple(2, function()
        if IsValid(LocalPlayer()) then ouvrirAccueil() end
    end)
end)

hook.Add("OnScreenSizeChanged", "FloridaRPAccueil_AdapterResolution", function()
    if not IsValid(ouvert) then return end
    ouvert:Remove()
    timer.Simple(0, ouvrirAccueil)
end)

