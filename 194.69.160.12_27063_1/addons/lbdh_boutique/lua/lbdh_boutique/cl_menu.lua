-- oink.industries
-- lua source: addons/lbdh_boutique/lua/lbdh_boutique/cl_menu.lua
--[[ LBDH Boutique — la page de la boutique (client), sur LimuleLib v3 seulement.

     Le catalogue arrive par StreamNet (répliqué par le serveur, late-join géré) : aucune requête HTTP vers Tebex
     depuis le client. « Acheter » ouvre la fenêtre d'achat (cl_fenetres.lua) ; le paiement se fait chez Tebex.

     Disposition « vitrine » (sa pioche du 08/11), gardée : pleine page, le pack du moment en haut (photo de fond,
     nom, début de la description, prix, Acheter, Voir les avantages), les catégories en une rangée de boutons,
     Caisses à droite, puis les packs en cartes (3 par rangée).

     Refaite le 10/11 avec les composants de la lib (sa demande : « il faut les refaire avec la lib v3 ») :
       - boutons et catégories : LimuleUIButton (la catégorie ouverte est le bouton plein) ; croix :
         LimuleUIIconButton ; page qui défile : LimuleUIScroll (UI.PageBody) ; cartes rangées par LimuleUIGrid ;
         descriptions : LimuleUIText ;
       - cadres, pastilles et textes : UI.RoundRect, UI.DrawIcon, UI.TextMid, UI.TextMidFit, couleurs lues dans
         UI.Colors au dessin, tailles en UI.S, polices en UI.Font aux tailles sûres (13, 14, 20, 24), sans capitales ;
       - Échap par le hook OnPauseMenuShow (cl_commun.lua), sons d'ouverture et de fermeture de la lib.
     Avant : choix segmenté LimuleUISeg, UI.Section, UI.Box / UI.Pill, polices de 12, 15 et 26, étiquette en
     capitales, Échap guetté dans un Think, repli de notification sur LimuleLib v2.
     Sans la lib v3, la commande répond dans le chat. ]]

LBDH_BOUTIQUE = LBDH_BOUTIQUE or {}

local B = LBDH_BOUTIQUE
local V = B.Vue
local CFG = B.Config
local CLE_CATALOGUE = "LBDH.Boutique.Catalog"

local RATIO_VISUEL = 1 / 2   -- visuel d'une carte : moitié de sa largeur
local LIGNES_DESC = 4
local FONDU_PHOTO = 1.4      -- secondes du fondu entre deux photos de la vitrine

--[[---------------------------------------------------------------------------
    Carte d'un pack
-----------------------------------------------------------------------------]]

local CARTE = {}

function CARTE:Init()
    self.limuleStretch = false   -- la grille ne nous étire pas : toutes les cartes ont déjà la même hauteur
    self.desc = vgui.Create("LimuleUIText", self)
    self.desc:SetFontSpec(13, 500)
    self.desc:SetMaxLines(LIGNES_DESC)
    self.buy = vgui.Create("LimuleUIButton", self)
    self.buy:SetVariant("primary")
    self.buy:SetLabel(V.T("Acheter"))
    self.buy.DoClick = function() B.OuvrirAchat(self.Package) end
    self.more = vgui.Create("LimuleUIButton", self)
    self.more:SetVariant("secondary")
    self.more:SetIcon("list-bullets")
    self.more:SetLabel(V.T("Avantages"))
    self.more.DoClick = function() B.OuvrirAvantages(self.Package) end
    self:SetCursor("hand")
end

function CARTE:SetPackage(pkg)
    self.Package = pkg
    self.desc:SetText(V.T(pkg.desc or ""))
    local url = pkg.image
    if not url and isstring(CFG.FallbackImageURL) and CFG.FallbackImageURL ~= "" then url = CFG.FallbackImageURL end
    if url then B.Images.Get(url, function(mat) if IsValid(self) then self.Material = mat end end) end
end

-- Un clic n'importe où sur la carte ouvre ses avantages.
function CARTE:OnMousePressed(code)
    if code == MOUSE_LEFT and self.Package then B.OuvrirAvantages(self.Package) end
end

function CARTE:PerformLayout(w)
    local UI = Limule.UI
    local S = UI.S
    local pad = S(16)
    local imgH = math.floor(w * RATIO_VISUEL)
    local y = imgH + S(40)   -- sous le nom (une ligne de 20 à 14 du visuel, puis 6)
    self.desc:SetPos(pad, y)
    self.desc:SetWide(w - pad * 2)
    -- toujours la place de quatre lignes : les boutons sont à la même hauteur sur toutes les cartes
    local descH = LIGNES_DESC * (UI.LineH(UI.Font(13, 500)) + S(3)) - S(3)
    local btnY, bh = y + descH + S(14), S(34)
    self.more:SetTall(bh)
    self.more:SetPos(w - pad - self.more:GetWide(), btnY)
    self.buy:SetTall(bh)
    self.buy:SetPos(pad, btnY)
    self.buy:SetWide(w - pad * 2 - self.more:GetWide() - S(8))
    self.imgH = imgH
    local h = btnY + bh + pad
    if self:GetTall() ~= h then
        self:SetTall(h)
        UI.Bubble(self)
    end
end

function CARTE:Paint(w, h)
    local UI = Limule.UI
    local S, C = UI.S, UI.Colors
    local pkg = self.Package
    if not pkg then return true end
    local hov = UI.Anim(self, "h", (self:IsHovered() or self:IsChildHovered()) and 1 or 0, 18)
    local r = S(10)
    UI.RoundRect(0, 0, w, h, r, UI.LerpColor(UI.PC(self, "bd"), hov, C.Line, C.Line2))
    UI.RoundRect(1, 1, w - 2, h - 2, r - 1, C.Surface1)

    -- visuel : fond sombre, emblème entier ; le masque déborde vers le bas pour n'arrondir que les coins du haut
    local imgH = self.imgH or math.floor(w * RATIO_VISUEL)
    UI.MaskBegin(1, 1, w - 2, imgH + r, r - 1)
    surface.SetDrawColor(C.Bg)
    surface.DrawRect(1, 1, w - 2, imgH - 1)
    if self.Material then
        V.Image(self.Material, S(8), S(8), w - S(16), imgH - S(16), 225 + 30 * hov)
        V.FonduV(1, imgH * 0.6, w - 2, imgH * 0.4, C.Bg, 0, 180)
    else
        local rr = S(22)
        UI.RoundRect(w / 2 - rr, imgH / 2 - rr, rr * 2, rr * 2, rr, C.Surface2)
        UI.DrawIcon("storefront", w / 2, imgH / 2, 18, C.Text3)
    end
    UI.MaskEnd()
    surface.SetDrawColor(C.Line)
    surface.DrawRect(1, imgH, w - 2, 1)

    -- prix, sur le visuel ; remise à gauche
    V.Pastille(UI, V.Prix(pkg.price, pkg.currency), w - S(16), imgH - S(24) - S(12), C.Accent, C.OnAccent, true)
    if (pkg.discount or 0) > 0 then
        V.Pastille(UI, "-" .. V.Prix(pkg.discount, pkg.currency), S(16), S(12), UI.Mix(C.Bg, C.Ok, 0.14), C.Ok)
    end

    UI.TextMidFit(self, pkg.name, UI.Font(14, 700), S(16), imgH + S(24), w - S(32), C.Text)
    return true
end

vgui.Register("LBDHBoutiqueCarte", CARTE, "Panel")

--[[---------------------------------------------------------------------------
    Vitrine
-----------------------------------------------------------------------------]]

-- Le pack mis en avant : celui dont le nom contient CFG.PackVedette ; à défaut, le plus cher du catalogue.
local function PackVedette(catalogue)
    local cle = string.lower(CFG.PackVedette or "")
    local meilleur, prix
    for _, cat in ipairs(catalogue.categories) do
        for _, pkg in ipairs(cat.packages) do
            if cle ~= "" and string.find(string.lower(pkg.name or ""), cle, 1, true) then return pkg end
            if not prix or (pkg.price or 0) > prix then meilleur, prix = pkg, pkg.price or 0 end
        end
    end
    return meilleur
end

local function Vitrine(UI, parent, pkg)
    local S = UI.S
    local hero = vgui.Create("Panel", parent)
    hero:Dock(TOP)
    hero:SetTall(S(240))
    hero:DockMargin(0, 0, 0, S(20))
    hero.Shots, hero.Index, hero.Fade = {}, 1, 0
    hero.NextSwitch = CurTime() + (CFG.BannerCycle or 9)
    if pkg and pkg.image then
        B.Images.Get(pkg.image, function(mat) if IsValid(hero) then hero.PackMat = mat end end)
    end
    for _, entree in ipairs(istable(CFG.Banners) and CFG.Banners or {}) do
        if istable(entree) and isstring(entree.url) and entree.url ~= "" then
            B.Images.Get(entree.url, function(mat)
                if IsValid(hero) then hero.Shots[#hero.Shots + 1] = { mat = mat, focusY = entree.focusY } end
            end)
        end
    end

    local pad = S(28)
    local basH = S(34)   -- la pastille du prix et les deux boutons, sur une ligne
    local prix = pkg and V.Prix(pkg.price, pkg.currency) or ""
    local acheter, avantages
    if pkg then
        acheter = vgui.Create("LimuleUIButton", hero)
        acheter:SetVariant("primary")
        acheter:SetIcon("shopping-cart")
        acheter:SetLabel(V.T("Acheter"))
        acheter.DoClick = function() B.OuvrirAchat(pkg) end
        avantages = vgui.Create("LimuleUIButton", hero)
        avantages:SetVariant("secondary")
        avantages:SetLabel(V.T("Voir les avantages"))
        avantages.DoClick = function() B.OuvrirAvantages(pkg) end
        hero.buy, hero.more = acheter, avantages
        hero.desc = vgui.Create("LimuleUIText", hero)
        hero.desc:SetFontSpec(13, 500)
        hero.desc:SetMaxLines(3)
        hero.desc:SetText(V.T(pkg.desc or ""))
    end

    function hero:PerformLayout(w, h)
        if not pkg then return end
        self.desc:SetPos(pad, S(96))
        self.desc:SetWide(math.floor(w * 0.5))
        local x = pad + UI.TextW(prix, UI.Font(14, 700)) + S(24) + S(12)
        acheter:SetTall(basH)
        acheter:SetPos(x, h - S(24) - basH)
        avantages:SetTall(basH)
        avantages:SetPos(x + acheter:GetWide() + S(8), h - S(24) - basH)
    end

    local function Photo(shot, w, h, alpha)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(shot.mat)
        surface.DrawTexturedRectUV(0, 0, w, h, V.Cadrage(shot.mat, w, h, shot.focusY))
    end

    function hero:Paint(w, h)
        local C = UI.Colors
        local r = S(10)
        UI.RoundRect(0, 0, w, h, r, C.Line)
        UI.RoundRect(1, 1, w - 2, h - 2, r - 1, C.Surface1)

        -- photos du serveur en fondu enchaîné, voilées vers la gauche et vers le bas : le texte reste lisible
        UI.MaskBegin(1, 1, w - 2, h - 2, r - 1)
        local n = #self.Shots
        if n > 0 then
            local index = math.min(self.Index, n)
            Photo(self.Shots[index], w, h, 255)
            if n > 1 then
                if CurTime() >= self.NextSwitch then
                    self.Fade = math.min(1, self.Fade + FrameTime() / FONDU_PHOTO)
                    if self.Fade >= 1 then
                        self.Index = index % n + 1
                        self.Fade = 0
                        self.NextSwitch = CurTime() + (CFG.BannerCycle or 9)
                    end
                end
                if self.Fade > 0 then Photo(self.Shots[index % n + 1], w, h, 255 * self.Fade) end
            end
            draw.NoTexture()
            V.FonduV(0, h * 0.25, w, h * 0.75, C.Bg, 0, 220)
            V.FonduH(0, 0, w * 0.7, h, C.Bg, 215, 0)
        end
        UI.MaskEnd()

        if pkg then
            -- étiquette, nom, prix ; visuel du pack à droite
            V.Pastille(UI, "Pack du moment", pad, S(24), UI.Mix(C.Surface1, C.Accent, 0.16), C.Accent)
            UI.TextMidFit(self, pkg.name, UI.Font(24, 700), pad, S(74), math.floor(w * 0.5), C.Text)
            V.Pastille(UI, prix, pad, h - S(24) - basH, C.Accent, C.OnAccent, false, true)
            if self.PackMat then
                local cote = h - S(40)
                V.Image(self.PackMat, w - pad - cote, S(20), cote, cote)
            end
        else
            UI.TextMid(CFG.BannerTitle or "", UI.Font(24, 700), pad, h - S(62), C.Text)
            UI.TextMid(CFG.BannerSubtitle or "", UI.Font(13, 500), pad, h - S(34), C.Text2)
        end
        return true
    end
    return hero
end

--[[---------------------------------------------------------------------------
    Page
-----------------------------------------------------------------------------]]

local function NombreDePacks(categories)
    local n = 0
    for _, cat in ipairs(categories) do n = n + #cat.packages end
    return n
end

-- Une section : le nom de la catégorie et son nombre de packs, puis les cartes, 3 par rangée.
local function Section(UI, liste, cat)
    local S = UI.S
    local sec = vgui.Create("Panel", liste)
    sec:Dock(TOP)
    sec:DockMargin(0, 0, 0, S(28))
    sec.PerformLayout = function(s)
        local h = UI.VisibleHeight(s)
        if s:GetTall() ~= h then s:SetTall(h) end
    end

    local tete = vgui.Create("Panel", sec)
    tete:Dock(TOP)
    tete:SetTall(S(28))
    tete:DockMargin(0, 0, 0, S(12))
    tete.Paint = function(_, _, h)
        local C = UI.Colors
        local tw = UI.TextMid(cat.name, UI.Font(14, 700), 0, h / 2, C.Text)
        UI.TextMid(tostring(#cat.packages), UI.Font(13, 600), tw + S(10), h / 2, C.Text3)
    end

    local grille = vgui.Create("LimuleUIGrid", sec)
    grille:Dock(TOP)
    grille:SetColumns(3)
    for _, pkg in ipairs(cat.packages) do
        vgui.Create("LBDHBoutiqueCarte", grille):SetPackage(pkg)
    end
end

local function Remplir(UI, liste, categories)
    liste:Clear()
    for _, cat in ipairs(categories) do Section(UI, liste, cat) end
    liste:InvalidateLayout(true)
end

--[[ Empreinte du contenu d'un catalogue. Le serveur le réplique toutes les 10 minutes même s'il n'a pas changé :
     la page ouverte ne se refait (et ne remonte en haut) que si un pack a vraiment bougé. Illisible : nil, et la
     page se refait, comme avant. ]]
local function Empreinte(catalogue)
    local ok, json = pcall(util.TableToJSON, catalogue.categories)
    if ok and isstring(json) then return util.CRC(json) end
end

--[[ Ouvre la boutique. o.categorie : la catégorie à montrer d'abord ("*" = tout) ; o.discret : sans fondu ni son
     (la page refaite sur place quand le catalogue, l'échelle ou la langue changent). ]]
function B.OpenMenu(o)
    o = istable(o) and o or {}
    if IsValid(B.Menu) then B.Menu:Fermer(true) end

    local UI = V.UIv3()
    if not UI then
        V.Notifier(V.T("La boutique a besoin de LimuleLib v3 : réessaie dans un instant."), "WARN", 5)
        return
    end

    local SN = ChrononLabsStreamNet
    local catalogue = SN and SN.GetReplicated and SN.GetReplicated(CLE_CATALOGUE)
    if not istable(catalogue) or not istable(catalogue.categories) or #catalogue.categories == 0 then
        V.Notifier(V.T("La boutique n'est pas encore chargée, réessaie dans un instant."), "WARN", 5)
        return
    end

    local S = UI.S
    local teteH = S(72)

    -- Pleine page : fond du thème, en-tête, croix ; Échap ferme (cl_commun.lua).
    local fr = V.Popup(UI, o.discret)
    B.Menu = fr
    fr.empreinte = Empreinte(catalogue)
    fr.ApresFermeture = function(s)
        if B.Menu == s then B.Menu = nil end
        -- la page partie pour de bon (pas remplacée par une autre) : ses fenêtres partent avec elle
        if not IsValid(B.Menu) and B.FermerLesFenetres then B.FermerLesFenetres() end
    end

    fr.Paint = function(_, w, h)
        local C = UI.Colors
        surface.SetDrawColor(UI.Alpha(C.Bg, 250))
        surface.DrawRect(0, 0, w, h)
        -- en-tête : icône dans un rond, titre, aide
        local r = S(18)
        UI.RoundRect(S(32), S(18), r * 2, r * 2, r, UI.Mix(C.Bg, C.Accent, 0.16))
        UI.DrawIcon("storefront", S(32) + r, S(18) + r, 18, C.Accent)
        local tx = S(32) + r * 2 + S(12)
        UI.TextMid(CFG.Title or "Boutique", UI.Font(20, 700), tx, S(26), C.Text)
        UI.TextMidFit(fr, "Soutiens le serveur · le paiement se fait sur la boutique officielle, dans ton navigateur",
            UI.Font(13, 500), tx, S(47), w - tx - S(96), C.Text2)
        surface.SetDrawColor(C.Line)
        surface.DrawRect(0, teteH, w, 1)
    end

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetTip(V.T("Fermer"))
    croix:SetPos(ScrW() - S(32) - croix:GetWide(), S(22))
    croix.DoClick = function() fr:Fermer() end

    -- Corps : vitrine, rangée des catégories, puis les sections.
    local page = vgui.Create("Panel", fr)
    page:SetPos(0, teteH + 1)
    page:SetSize(ScrW(), ScrH() - teteH - 1)
    local corps = UI.PageBody(page, 20)

    Vitrine(UI, corps, PackVedette(catalogue))

    local rangee = vgui.Create("Panel", corps)
    rangee:Dock(TOP)
    rangee:SetTall(S(34))
    rangee:DockMargin(0, 0, 0, S(24))

    if LBDH_Caisses then
        local caisses = vgui.Create("LimuleUIButton", rangee)
        caisses:SetVariant("secondary")
        caisses:SetIcon("package")
        caisses:SetLabel(V.T("Caisses"))
        caisses:Dock(RIGHT)
        caisses.LimuleTip = V.T("Les points achetés ici se dépensent aux caisses.")
        caisses.DoClick = function()
            fr:Fermer()
            RunConsoleCommand("lbdh_caisses")
        end
        fr.caisses = caisses
    end

    local liste = vgui.Create("Panel", corps)
    liste:Dock(TOP)
    liste.PerformLayout = function(l)
        local h = UI.VisibleHeight(l)
        if l:GetTall() ~= h then l:SetTall(h) end
    end

    -- Catégories : « Tout », puis chacune avec son nombre de packs. Libellés traduits ici (assemblés avec le compteur).
    local choix = { { valeur = "*", nom = "tout", label = V.T("Tout") .. "  ·  " .. NombreDePacks(catalogue.categories) } }
    for i, cat in ipairs(catalogue.categories) do
        choix[#choix + 1] = { valeur = i, nom = tostring(cat.name or ""),
            label = V.T(tostring(cat.name or "")) .. "  ·  " .. #cat.packages }
    end

    local function Choisir(valeur)
        if valeur ~= "*" and not catalogue.categories[valeur] then valeur = "*" end
        fr.categorie = valeur
        if valeur == "*" then
            Remplir(UI, liste, catalogue.categories)
        else
            Remplir(UI, liste, { catalogue.categories[valeur] })
        end
    end

    -- La catégorie ouverte est le bouton plein (accent), les autres sont gris.
    for _, c in ipairs(choix) do
        local b = vgui.Create("LimuleUIButton", rangee)
        b:SetLabel(c.label)
        b:Dock(LEFT)
        b:DockMargin(0, 0, S(6), 0)
        b.noClickSound = true
        local peindre = b.Paint
        b.Paint = function(s, w, h)
            s.variant = fr.categorie == c.valeur and "primary" or "secondary"
            return peindre(s, w, h)
        end
        b.DoClick = function()
            if fr.categorie == c.valeur then return end
            UI.Sound("tab")
            Choisir(c.valeur)
        end
    end

    -- Par un bout de son nom (commande lbdh_boutique_categorie) : vrai si elle existe.
    fr.ChoisirParNom = function(nom)
        nom = string.lower(tostring(nom or ""))
        for _, c in ipairs(choix) do
            if string.find(string.lower(c.label), nom, 1, true) or string.find(string.lower(c.nom), nom, 1, true) then
                Choisir(c.valeur)
                return true
            end
        end
        return false
    end

    Choisir(o.categorie or "*")
    return fr
end

--[[ Refait la page sur place (même catégorie, sans fondu ni son) : le catalogue, l'échelle de l'interface ou la
     langue ont changé. Une fenêtre ouverte par-dessus n'est pas dérangée : la page se refait à sa fermeture.
     Sans `force`, un catalogue répliqué à l'identique ne refait rien. ]]
function B.RefaireMenu(force)
    local fr = B.Menu
    if not IsValid(fr) or fr.ferme then return end
    if not force and not fr.aRefaire and fr.empreinte then
        local SN = ChrononLabsStreamNet
        local catalogue = SN and SN.GetReplicated and SN.GetReplicated(CLE_CATALOGUE)
        if istable(catalogue) and istable(catalogue.categories) and Empreinte(catalogue) == fr.empreinte then return end
    end
    local achat, avantages = B.FenetreAchat, B.FenetreAvantages
    if (IsValid(achat) and not achat.ferme) or (IsValid(avantages) and not avantages.ferme) then
        fr.aRefaire = true
        return
    end
    B.OpenMenu({ categorie = fr.categorie, discret = true })
end

function B.Categorie(nom)
    if IsValid(B.Menu) and B.Menu.ChoisirParNom then return B.Menu.ChoisirParNom(nom) end
end
concommand.Add("lbdh_boutique_categorie", function(_, _, args) B.Categorie(table.concat(args, " ")) end)

-- Le catalogue change pendant que la page est ouverte : elle se refait.
do
    local SN = ChrononLabsStreamNet
    if SN and SN.OnReplicated then
        SN.OnReplicated(CLE_CATALOGUE, function() B.RefaireMenu() end)
    end
end

-- L'échelle de l'interface ou la langue changent : tout se refait à la bonne taille et dans la bonne langue.
local function ToutRefaire()
    if not IsValid(B.Menu) then return end
    timer.Simple(0, function()
        if not IsValid(B.Menu) then return end
        if B.FermerLesFenetres then B.FermerLesFenetres() end
        B.RefaireMenu(true)
    end)
end
hook.Add("Limule.UI.ScaleChanged", "LBDH_Boutique_Menu", ToutRefaire)
hook.Add("LBDH_LangueChangee", "LBDH_Boutique_Menu", ToutRefaire)

net.Receive("LBDH_Boutique_Open", function()
    local auto = net.ReadBool()
    -- Ouverture automatique au spawn : on ne vole pas le curseur à un joueur déjà dans un autre menu.
    if auto and vgui.CursorVisible() then return end
    B.OpenMenu()
end)

concommand.Add("lbdh_boutique", function() B.OpenMenu() end, nil, "Ouvre la boutique du serveur.")

