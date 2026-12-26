-- oink.industries
-- lua source: addons/lbdh_boutique/lua/lbdh_boutique/cl_fenetres.lua
--[[ LBDH Boutique — les deux fenêtres ouvertes depuis la page (client), sur LimuleLib v3 seulement (10/11).

     « Avantages » : la description entière du pack (les cartes et la vitrine n'en montrent que le début), son
     visuel, son prix et le bouton Acheter.
     « Finaliser l'achat » : le lien de la page du pack, à ouvrir ou à copier. Le paiement se fait chez Tebex, dans
     le navigateur : gui.OpenURL passe par l'overlay Steam ; s'il est coupé chez le joueur, le lien copié et
     affiché reste atteignable.

     Avant : deux UI.OpenDialog. Ce sont maintenant des fenêtres de l'addon (V.Fenetre : voile, cadre en
     UI.RoundRect, icône dans un rond, titre, aide, croix), remplies de composants de la lib : LimuleUIButton,
     LimuleUIEntry, LimuleUIScroll, LimuleUIText. Elles s'ouvrent par-dessus la page et se ferment par leur croix
     ou par Échap, la page reste dessous. ]]

LBDH_BOUTIQUE = LBDH_BOUTIQUE or {}

local B = LBDH_BOUTIQUE
local V = B.Vue
local CFG = B.Config

local TEXTE_PAIEMENT = "Le paiement s'effectue sur la boutique officielle du serveur, dans ton navigateur. Ouvre la page, ou copie le lien et colle-le dans ta barre d'adresse."

-- Une seule fenêtre à la fois : celle qui s'ouvre remplace l'autre, sans son de fermeture.
local function FermerLesFenetres()
    if IsValid(B.FenetreAvantages) then B.FenetreAvantages:Fermer(true) end
    if IsValid(B.FenetreAchat) then B.FenetreAchat:Fermer(true) end
end
B.FermerLesFenetres = FermerLesFenetres

-- La page attendait la fermeture d'une fenêtre pour se refaire (catalogue mis à jour entre-temps).
local function PageEnAttente()
    timer.Simple(0, function()
        if B.RefaireMenu and IsValid(B.Menu) and B.Menu.aRefaire then B.RefaireMenu() end
    end)
end

--[[---------------------------------------------------------------------------
    Fenêtre d'achat
-----------------------------------------------------------------------------]]

function B.OuvrirAchat(pkg)
    local UI = V.UIv3()
    if not UI or not istable(pkg) then return end
    FermerLesFenetres()

    local S = UI.S
    local url = tostring(CFG.StoreURL or "") .. "/package/" .. tostring(pkg.id)
    local police, interligne = UI.Font(13, 500), S(19)
    local W = math.min(S(640), ScrW() - S(40))
    -- traduit avant d'être coupé en lignes
    local lignes = UI.Wrap(V.T(TEXTE_PAIEMENT), police, W - S(40))
    local H = S(80) + #lignes * interligne + S(12) + S(34) + S(16) + S(38) + S(20)

    local fr, bx, by, pad = V.Fenetre(UI, W, H, "shopping-cart", "Finaliser l'achat",
        tostring(pkg.name or "") .. "  ·  " .. V.Prix(pkg.price, pkg.currency))
    B.FenetreAchat = fr
    fr.ApresFermeture = function(s)
        if B.FenetreAchat == s then B.FenetreAchat = nil end
        PageEnAttente()
    end

    local texteY = by + S(80)
    fr.Dessiner = function(_, C)
        for i, ligne in ipairs(lignes) do
            UI.Text(ligne, police, bx + pad, texteY + (i - 1) * interligne, C.Text2)
        end
    end
    local y = texteY + #lignes * interligne + S(12)

    local lien = vgui.Create("LimuleUIEntry", fr)
    lien:SetMono(true)
    lien:SetValue(url)
    lien:SetPos(bx + pad, y)
    lien:SetSize(W - 2 * pad, S(34))
    lien.OnChange = function(s, v) if v ~= url then s:SetValue(url) end end   -- jamais modifié par erreur
    y = y + S(34) + S(16)

    local ouvrir = vgui.Create("LimuleUIButton", fr)
    ouvrir:SetVariant("primary")
    ouvrir:SetIcon("arrow-square-out")
    ouvrir:SetLabel(V.T("Ouvrir la page"))
    ouvrir:SetTall(S(38))
    ouvrir:SetPos(bx + pad, y)
    ouvrir.DoClick = function()
        SetClipboardText(url)
        gui.OpenURL(url)
        V.Notifier(V.T("Le lien a aussi été copié : si la page ne s'ouvre pas toute seule, colle-le dans ton navigateur."), "INFO", 8)
    end
    fr.ouvrir = ouvrir

    local copier = vgui.Create("LimuleUIButton", fr)
    copier:SetVariant("secondary")
    copier:SetIcon("copy")
    copier:SetLabel(V.T("Copier le lien"))
    copier:SetTall(S(38))
    copier:SetPos(bx + pad + ouvrir:GetWide() + S(8), y)
    copier.DoClick = function()
        SetClipboardText(url)
        V.Notifier(V.T("Lien copié ! Colle-le dans la barre d'adresse de ton navigateur."), "SUCCESS", 6)
    end
    fr.copier = copier

    return fr
end

--[[---------------------------------------------------------------------------
    Fenêtre « avantages »
-----------------------------------------------------------------------------]]

function B.OuvrirAvantages(pkg)
    local UI = V.UIv3()
    if not UI or not istable(pkg) then return end
    FermerLesFenetres()

    local S = UI.S
    local cote = S(300)   -- le visuel, carré ; la description défile à sa droite sur la même hauteur
    local W = math.min(S(860), ScrW() - S(40))
    local H = S(80) + cote + S(16) + S(38) + S(20)

    local fr, bx, by, pad = V.Fenetre(UI, W, H, "list-bullets", tostring(pkg.name or ""), "Ce que comprend l'offre")
    B.FenetreAvantages = fr
    fr.ApresFermeture = function(s)
        if B.FenetreAvantages == s then B.FenetreAvantages = nil end
        PageEnAttente()
    end

    local hautY = by + S(80)
    local piedY = hautY + cote + S(16)

    local visuel = vgui.Create("Panel", fr)
    visuel:SetPos(bx + pad, hautY)
    visuel:SetSize(cote, cote)
    visuel.Paint = function(s, w, h)
        local C = UI.Colors
        UI.RoundRect(0, 0, w, h, S(10), C.Line)
        UI.RoundRect(1, 1, w - 2, h - 2, S(10) - 1, C.Surface2)
        if s.Mat then
            V.Image(s.Mat, S(10), S(10), w - S(20), h - S(20))
        else
            -- pas de visuel (ou pas encore reçu) : une icône dans un rond, comme sur les cartes
            local rr = S(22)
            UI.RoundRect(w / 2 - rr, h / 2 - rr, rr * 2, rr * 2, rr, C.Surface3)
            UI.DrawIcon("image", w / 2, h / 2, 18, C.Text3)
        end
    end
    if pkg.image then
        B.Images.Get(pkg.image, function(mat) if IsValid(visuel) then visuel.Mat = mat end end)
    end

    local zone = vgui.Create("LimuleUIScroll", fr)
    zone:SetPos(bx + pad + cote + S(20), hautY)
    zone:SetSize(W - 2 * pad - cote - S(20), cote)

    local desc = vgui.Create("LimuleUIText", zone)
    desc:Dock(TOP)
    desc:DockMargin(0, 0, S(12), 0)   -- la barre de défilement ne passe pas sur le texte
    desc:SetFontSpec(14, 500)
    desc:SetText(V.T((isstring(pkg.desc) and pkg.desc ~= "") and pkg.desc or "Aucune description sur la boutique."))
    -- couleur du texte lue au dessin (le composant garde sinon celle qu'on lui donne à la création)
    local peindre = desc.Paint
    desc.Paint = function(s, w, h)
        s.color = UI.Colors.Text
        return peindre(s, w, h)
    end

    fr.Dessiner = function(_, C)
        V.Pastille(UI, V.Prix(pkg.price, pkg.currency), bx + pad, piedY + S(2), C.Accent, C.OnAccent, false, true)
    end

    local acheter = vgui.Create("LimuleUIButton", fr)
    acheter:SetVariant("primary")
    acheter:SetIcon("shopping-cart")
    acheter:SetLabel(V.T("Acheter"))
    acheter:SetTall(S(38))
    acheter:SetPos(bx + W - pad - acheter:GetWide(), piedY)
    acheter.DoClick = function() B.OuvrirAchat(pkg) end
    fr.acheter = acheter

    return fr
end

