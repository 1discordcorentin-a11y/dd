-- oink.industries
-- lua source: addons/lbdh_extras/lua/lbdh_extras/cl_menu.lua
--[[
    LBDH - Extras : menu du joueur (!extras). Une seule vue : deux cartes (titre RP, tenue d'apparat).

    Refait le 10/11 avec LimuleLib v3 seulement (sa demande : « il faut les refaire avec la lib v3 ») :
      - boutons LimuleUIButton, croix LimuleUIIconButton ;
      - cadre, cartes et pastilles en UI.RoundRect, icônes Phosphor (UI.DrawIcon), textes en UI.Text / UI.TextMid
        avec UI.Font aux tailles sûres (13, 14, 20, 24), sans capitales ;
      - couleurs lues dans UI.Colors au dessin, tailles en UI.S (repère 1920x1080).
    Avant : palette, polices (LimuleLib v2 ou Montserrat), flou et boutons peints à la main.
    Sans la lib v3, la commande répond dans le chat.
]]

local C = LBDH_Extras.Config

local function UIv3()
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.RoundRect and UI.Font and UI.DrawIcon and UI.S
        and UI.Text and UI.TextMid and UI.Wrap and UI.Mix and UI.Sound) then
        return nil
    end
    if not (vgui.GetControlTable("LimuleUIButton") and vgui.GetControlTable("LimuleUIIconButton")) then return nil end
    return UI
end

-- Paragraphe coupé à la largeur ; renvoie le y suivant. La version anglaise traduit le bloc avant de le couper.
local function Paragraphe(UI, texte, police, x, y, col, largeur, interligne)
    if LBDH_Langue and LBDH_Langue.T then texte = LBDH_Langue.T(texte) end
    for _, ligne in ipairs(UI.Wrap(texte, police, largeur)) do
        UI.Text(ligne, police, x, y, col)
        y = y + interligne
    end
    return y
end

local function OuvrirBoutique()
    -- Le menu boutique en jeu (addon lbdh_boutique) s'il est chargé, sinon le site.
    if concommand.GetTable()["lbdh_boutique"] then
        RunConsoleCommand("lbdh_boutique")
    else
        gui.OpenURL("https://la-bataille-des-haies.tebex.io/category/extras")
    end
end

function LBDH_Extras.OpenMenu()
    if IsValid(LBDH_Extras.Menu) then LBDH_Extras.Menu:Remove() end

    local UI = UIv3()
    if not UI then
        chat.AddText(Color(210, 160, 50), "[Extras] ", color_white, "Le menu demande LimuleLib v3.")
        return
    end

    local S = UI.S
    local E = LBDH_Extras.Self
    local W = S(800)
    local pad = S(20)
    local carteH = S(142)
    local H = S(84) + (carteH + S(12)) * 2 + S(44)
    local carteW = W - pad * 2
    local gaucheW = S(300)

    -- plein écran : voile sur le jeu, boîte centrée
    local fr = vgui.Create("EditablePanel")
    LBDH_Extras.Menu = fr
    fr:SetPos(0, 0)
    fr:SetSize(ScrW(), ScrH())
    fr:MakePopup()
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)

    fr.Paint = function(_, w, h)
        local Co = UI.Colors
        surface.SetDrawColor(0, 0, 0, 110)
        surface.DrawRect(0, 0, w, h)
        UI.RoundRect(bx, by, W, H, S(12), Co.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, Co.Surface1)
        -- en-tête
        local r = S(18)
        UI.RoundRect(bx + pad, by + pad, r * 2, r * 2, r, UI.Mix(Co.Surface1, Co.Accent, 0.16))
        UI.DrawIcon("medal", bx + pad + r, by + pad + r, 18, Co.Accent)
        local tx = bx + pad + r * 2 + S(12)
        UI.TextMid("Mes extras", UI.Font(20, 700), tx, by + pad + S(8), Co.Text)
        UI.TextMid("Titre RP et tenue d'apparat", UI.Font(13, 500), tx, by + pad + S(29), Co.Text2)
        -- pied
        UI.TextMid("Les extras s’achètent sur la boutique (!boutique). Aucun avantage en jeu : c’est de l’immersion.",
            UI.Font(13, 500), bx + pad, by + H - S(24), Co.Text3)
    end
    fr.Think = function()
        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            fr:Remove()
        end
    end

    local croix = vgui.Create("LimuleUIIconButton", fr)
    croix:SetIcon("x", 16)
    croix:SetPos(bx + W - pad - croix:GetWide(), by + pad + S(4))
    croix.DoClick = function() fr:Remove() end

    local y = by + S(84)

    -- Une carte : nom, état et description à gauche ; à droite le détail (acheté) ou le renvoi vers la boutique.
    local function Carte(info, icone, possede, droite)
        local carte = vgui.Create("Panel", fr)
        carte:SetPos(bx + pad, y)
        carte:SetSize(carteW, carteH)
        carte.Paint = function(_, w, h)
            local Co = UI.Colors
            UI.RoundRect(0, 0, w, h, S(10), possede and UI.Mix(Co.Line, Co.Accent, 0.45) or Co.Line)
            UI.RoundRect(1, 1, w - 2, h - 2, S(10) - 1, Co.Surface2)
            UI.DrawIcon(icone, S(26), S(26), 16, possede and Co.Accent or Co.Text3)
            UI.TextMid(info.label, UI.Font(14, 700), S(44), S(26), Co.Text)
            UI.TextMid(possede and "Acheté" or "Disponible sur la boutique", UI.Font(13, 500), S(16), S(50),
                possede and Co.Accent or Co.Text3)
            Paragraphe(UI, info.desc, UI.Font(13, 500), S(16), S(64), Co.Text2, gaucheW - S(32), S(18))
            -- filet entre la description et le détail
            surface.SetDrawColor(Co.Line)
            surface.DrawRect(gaucheW, S(14), 1, h - S(28))
        end
        local zone = vgui.Create("Panel", carte)
        zone:SetPos(gaucheW + 1, 0)
        zone:SetSize(carteW - gaucheW - 1, carteH)
        if possede then
            droite(zone, carteW - gaucheW - 1, carteH)
        else
            local b = vgui.Create("LimuleUIButton", zone)
            b:SetVariant("secondary")
            b:SetIcon("storefront")
            b:SetLabel("Voir sur la boutique")
            b:SetSize(S(220), S(38))
            b:SetPos(zone:GetWide() - S(220) - S(16), math.floor(carteH / 2 - S(19)))
            b.DoClick = OuvrirBoutique
        end
        y = y + carteH + S(12)
    end

    -- 1. Titre RP
    Carte(LBDH_Extras.ExtraInfo("titre"), "crown", E.owned.titre, function(p, w)
        p.Paint = function()
            local Co = UI.Colors
            if E.titre and E.titre ~= "" then
                UI.TextMid("Ton titre", UI.Font(13, 500), S(16), S(26), Co.Text3)
                UI.TextMid(C.TitreSep .. " " .. E.titre, UI.Font(24, 700), S(16), S(56), Co.Accent)
                UI.TextMid("Affiché dans le Tab et le chat, à côté de ton pseudo.", UI.Font(13, 500), S(16), S(92), Co.Text2)
            else
                UI.TextMid("En attente", UI.Font(13, 500), S(16), S(26), Co.Text3)
                local yy = Paragraphe(UI, "Ouvre un ticket sur le Discord pour choisir ton titre.", UI.Font(14, 600),
                    S(16), S(42), Co.Text, w - S(32), S(20))
                Paragraphe(UI, "Le staff le pose en jeu ; " .. C.TitreMax .. " caractères maximum, dans l’esprit du serveur.",
                    UI.Font(13, 500), S(16), yy + S(4), Co.Text2, w - S(32), S(18))
            end
        end
    end)

    -- 2. Tenue d'apparat : le bouton occupe la droite, les textes se coupent avant lui
    local boutonW = S(170)
    Carte(LBDH_Extras.ExtraInfo("tenue"), "coat-hanger", E.owned.tenue, function(p, w, h)
        local texteW = w - boutonW - S(16) * 3
        p.Paint = function()
            local Co = UI.Colors
            UI.TextMid(E.tenue and "Tenue portée" or "Tenue rangée", UI.Font(13, 500), S(16), S(26),
                E.tenue and Co.Accent or Co.Text3)
            local titre, detail
            if E.tenueDispo then
                titre = E.tenue and "Tenue de cérémonie portée." or "Tenue de cérémonie prête."
                detail = "Posée au spawn et en direct ; un clic pour la retirer."
            else
                titre = "Pas de tenue de parade pour ce poste."
                detail = "Infanterie seulement : soldat, sous-officier, officier US."
            end
            local yy = Paragraphe(UI, titre, UI.Font(14, 600), S(16), S(42), Co.Text, texteW, S(20))
            Paragraphe(UI, detail, UI.Font(13, 500), S(16), yy + S(4), Co.Text2, texteW, S(18))
        end
        local b = vgui.Create("LimuleUIButton", p)
        b:SetVariant(E.tenue and "secondary" or "primary")
        b:SetLabel(E.tenue and "Retirer la tenue" or "Porter la tenue")
        b:SetSize(boutonW, S(38))
        b:SetPos(w - boutonW - S(16), math.floor(h / 2 - S(19)))
        b.DoClick = function()
            E.tenue = not E.tenue
            LBDH_Extras.SendChoice("tenue", E.tenue and "1" or "0")
            timer.Simple(0.2, function() if IsValid(fr) then LBDH_Extras.OpenMenu() end end)
        end
    end)

    UI.Sound("open")
end

-- Le menu se rafraîchit si la fiche change pendant qu'il est ouvert.
hook.Add("lbdh_extras_self_changed", "lbdh_extras_menu_refresh", function()
    if IsValid(LBDH_Extras.Menu) and not LBDH_Extras._refreshing then
        LBDH_Extras._refreshing = true
        timer.Simple(0, function()
            LBDH_Extras._refreshing = nil
            if IsValid(LBDH_Extras.Menu) then LBDH_Extras.OpenMenu() end
        end)
    end
end)

