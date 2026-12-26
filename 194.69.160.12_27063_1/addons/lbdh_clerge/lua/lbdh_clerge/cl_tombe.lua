-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/cl_tombe.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · gravure d'une tombe (client)
    ---------------------------------------------------------------------------
    Une vue : le style de la pierre (aperçu 3D), puis le texte, avec un
    aperçu du rendu gravé. Le serveur revérifie tout (grade, distance,
    longueurs, style) et nettoie le texte avant de le graver.

    Refaite le 10/11 avec LimuleLib v3 : fenêtre de K.Fenetre (cl_theme.lua),
    champs en LimuleUIEntry, boutons et épitaphes proposées en LimuleUIButton,
    « Graver une croix » en LimuleUIToggle (avant : case dessinée à la main),
    cartes des pierres dessinées par UI.RoundRect, casse normale.
    Même disposition : la pierre, l'inscription, l'aperçu, puis la croix, la
    teinte des lettres et le bouton. L'aperçu reste une pierre gravée (contenu
    d'époque : couleurs K.Pierre, écriture à empattements, nom en capitales
    comme sur la tombe).
-----------------------------------------------------------------------------]]

local L = LBDH_Clerge
local K = L.UI

local EPITAPHES = {
    "Mort pour la France",
    "Tombé au champ d'honneur",
    "Requiescat in pace",
    "Priez pour lui",
    "Il a donné sa vie pour ses amis",
    "In memoriam",
}

local function ouvrir(ent)
    local UI = K.v3()
    if not UI then return K.SansLib() end
    local S = UI.S

    local choix = { style = math.max(1, ent:GetStyle()), croix = true, lettres = math.max(1, ent.GetLettres and ent:GetLettres() or 1) }
    if ent:GetGravee() then choix.croix = ent:GetCroix() end -- `a and false or true` rendrait toujours vrai

    local fr = K.Fenetre(UI, {
        cle = "Tombe", w = 760, h = 740,
        icone = "cross", titre = "Graver la tombe", aide = K.Paroisse(),
        refaire = function() if IsValid(ent) then ouvrir(ent) end end,
        penser = function(s) if not IsValid(ent) then s.Fermer() end end,
    })
    local bx, by, W, H, pad = fr.bx, fr.by, fr.W, fr.H, fr.pad
    local x0, dedans = bx + pad, W - 2 * pad
    local champH = S(38)

    --------------------------------------------------------------------
    -- La pierre : une carte par style, avec la pierre en 3D
    --------------------------------------------------------------------

    local ySectionPierre = fr.hautY
    local yCartes = ySectionPierre + S(26)
    local hCartes = S(170)
    local nStyles = #L.StylesTombe
    local largeurCarte = math.floor((dedans - S(8) * (nStyles - 1)) / nStyles)

    for i, style in ipairs(L.StylesTombe) do
        local carte = vgui.Create("DButton", fr)
        carte:SetText("")
        carte:SetPos(x0 + (i - 1) * (largeurCarte + S(8)), yCartes)
        carte:SetSize(largeurCarte, hCartes)
        carte.Paint = function(s, w, h)
            local Co = UI.Colors
            local actif = choix.style == i
            local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 20)
            UI.RoundRect(0, 0, w, h, S(10), actif and Co.Accent or UI.Mix(Co.Line, Co.Line2, hov))
            UI.RoundRect(1, 1, w - 2, h - 2, S(10) - 1, actif and UI.Mix(Co.Surface2, Co.Accent, 0.10) or Co.Surface2)
            UI.TextMid(style.nom, UI.Font(13, 700), w / 2, h - S(16), actif and Co.Accent or Co.Text2, TEXT_ALIGN_CENTER)
            return true
        end
        carte.DoClick = function()
            choix.style = i
            UI.Sound("pick")
        end

        local variante = L.VarianteTombe(i)
        if variante then
            local mp = vgui.Create("DModelPanel", carte)
            mp:SetPos(S(4), S(4))
            mp:SetSize(largeurCarte - S(8), hCartes - S(34))
            mp:SetModel(variante.m)
            mp:SetMouseInputEnabled(false)
            local ent3d = mp:GetEntity()
            if IsValid(ent3d) then
                local mn, mx = ent3d:GetRenderBounds()
                local taille = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z)
                local centre = (mn + mx) / 2
                -- caméra reculée (avant : 1,5 fois la taille) : la carte est plus large que haute, une
                -- pierre haute dépassait du cadre en haut et en bas
                mp:SetFOV(38)
                mp:SetCamPos(centre + Vector(taille * 2.5, taille * 0.66, taille * 0.33))
                mp:SetLookAt(centre)
            end
            function mp:LayoutEntity(e) e:SetAngles(Angle(0, math.sin(RealTime() * 0.6) * 25, 0)) end
        end
    end

    --------------------------------------------------------------------
    -- L'inscription : nom, dates, épitaphe, épitaphes proposées
    --------------------------------------------------------------------

    local ySectionTexte = yCartes + hCartes + S(10)
    local y = ySectionTexte + S(26)

    local nom = K.Champ(UI, fr, "Nom du défunt (ex. : Sergent Pierre Lemaire)", 48)
    nom:SetPos(x0, y)
    nom:SetWide(dedans)
    nom:SetValue(ent:GetDefunt() or "")
    nom.OnChange = function(s) if s.error then s:SetError(false) end end
    y = y + champH + S(8)

    local aujW = S(150)
    local dates = K.Champ(UI, fr, "Dates (ex. : 1921 – 1944)", 40)
    dates:SetPos(x0, y)
    dates:SetWide(dedans - aujW - S(8))
    dates:SetValue(ent:GetDates() or "")

    local auj = K.Bouton(UI, fr, "† Aujourd'hui", "secondary", nil, aujW, champH)
    auj:SetPos(x0 + dedans - aujW, y)
    auj.DoClick = function() dates:SetValue("† " .. L.DateRP()) end
    y = y + champH + S(8)

    local epitaphe = K.Champ(UI, fr, "Épitaphe", 120)
    epitaphe:SetPos(x0, y)
    epitaphe:SetWide(dedans)
    epitaphe:SetValue(ent:GetEpitaphe() or "")
    y = y + champH + S(8)

    local pastilles = {}
    for _, t in ipairs(EPITAPHES) do
        local b = K.Bouton(UI, fr, t, "secondary", nil, nil, S(28))
        b.DoClick = function() epitaphe:SetValue(t) end
        pastilles[#pastilles + 1] = b
    end
    y = y + K.Flot(UI, pastilles, x0, y, dedans, S(28)) + S(12)

    --------------------------------------------------------------------
    -- Pied : croix gravée, teinte des lettres, bouton
    --------------------------------------------------------------------

    local piedH = S(40)
    local piedY = by + H - pad - piedH
    local piedCY = piedY + math.floor(piedH / 2)

    local croix = vgui.Create("LimuleUIToggle", fr)
    croix:SetPos(x0, piedCY - math.floor(croix:GetTall() / 2))
    croix:SetValue(choix.croix, true)
    croix.OnChange = function(_, v) choix.croix = v end
    local croixTexteX = x0 + croix:GetWide() + S(10)
    local police14 = UI.Font(14, 500)

    -- le libellé bascule aussi l'interrupteur (comme l'ancienne case, cliquable sur toute sa largeur)
    local zoneCroix = vgui.Create("DButton", fr)
    zoneCroix:SetText("")
    zoneCroix:SetPos(croixTexteX, piedY)
    zoneCroix:SetSize(UI.TextW("Graver une croix", police14) + S(8), piedH)
    zoneCroix.Paint = function(_, _, h)
        UI.TextMid("Graver une croix", police14, 0, h / 2, UI.Colors.Text)
        return true
    end
    zoneCroix.DoClick = function() croix:DoClick() end

    -- Lettres : une pastille de pierre par teinte.
    local lettresX = croixTexteX + zoneCroix:GetWide() + S(26)
    local teinteX = lettresX + UI.TextW("Lettres", police14) + S(12)
    for i, lt in ipairs(L.LettresTombe) do
        local b = vgui.Create("DButton", fr)
        b:SetText("")
        b.LimuleTip = lt.nom
        b:SetSize(S(34), S(34))
        b:SetPos(teinteX + (i - 1) * S(40), piedCY - S(17))
        b.Paint = function(s, w, h)
            local Co = UI.Colors
            local actif = choix.lettres == i
            UI.RoundRect(0, 0, w, h, S(8), actif and Co.Accent or (s:IsHovered() and Co.Line2 or Co.Line))
            UI.RoundRect(S(2), S(2), w - S(4), h - S(4), S(6), K.Pierre.pastille)
            UI.Text("A", K.Polices.BibleTitre, w / 2 + 1, h / 2 + 1, lt.o, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            UI.Text("A", K.Polices.BibleTitre, w / 2, h / 2, lt.c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return true
        end
        b.DoClick = function()
            choix.lettres = i
            UI.Sound("pick")
        end
    end

    local graverW = S(240)
    local graver = K.Bouton(UI, fr, "Graver dans la pierre", "primary", "check", graverW, piedH)
    graver:SetPos(x0 + dedans - graverW, piedY)
    graver.DoClick = function()
        local n = string.Trim(nom:GetValue() or "")
        if n == "" then
            nom:SetError(true)
            nom:Focus()
            UI.Sound("error")
            return
        end
        if not IsValid(ent) then fr.Fermer() return end

        net.Start("lbdh_clerge_tombe_graver")
            net.WriteEntity(ent)
            net.WriteUInt(choix.style, 3)
            net.WriteString(n)
            net.WriteString(string.Trim(dates:GetValue() or ""))
            net.WriteString(string.Trim(epitaphe:GetValue() or ""))
            net.WriteBool(choix.croix)
            net.WriteUInt(choix.lettres, 2)
        net.SendToServer()
        fr.Fermer()
    end

    --------------------------------------------------------------------
    -- Aperçu : le texte tel qu'il sera gravé (même mise en capitales)
    --------------------------------------------------------------------

    local apercu = vgui.Create("Panel", fr)
    apercu:SetPos(x0, y)
    apercu:SetSize(dedans, piedY - S(12) - y)
    apercu.Paint = function(_, pw, ph)
        local P = K.Pierre
        UI.RoundRect(0, 0, pw, ph, S(8), P.bord)
        UI.RoundRect(1, 1, pw - 2, ph - 2, S(8) - 1, P.fond)
        local py = S(10)
        local creux = L.LettresDe(choix.lettres).c
        if choix.croix then
            surface.SetDrawColor(creux)
            surface.DrawRect(pw / 2 - S(2), py, S(4), S(22))
            surface.DrawRect(pw / 2 - S(8), py + S(6), S(16), S(4))
            py = py + S(28)
        end
        local n, d, e = nom:GetValue(), dates:GetValue(), epitaphe:GetValue()
        UI.Text(L.Majuscules(n ~= "" and n or K.Tr("Nom du défunt")), K.Polices.BibleTitre, pw / 2, py, creux, TEXT_ALIGN_CENTER)
        py = py + S(38)
        if d ~= "" then
            UI.Text(d, K.Polices.Verset, pw / 2, py, creux, TEXT_ALIGN_CENTER)
            py = py + S(28)
        end
        if e ~= "" then
            UI.Text(L.Couper(e, 70), K.Polices.BibleSous, pw / 2, py, creux, TEXT_ALIGN_CENTER)
        end
    end

    -- titres des sections et libellé « Lettres », sur le fond de la fenêtre
    local peindre = fr.Paint
    fr.Paint = function(s, w, h)
        peindre(s, w, h)
        local Co = UI.Colors
        local f13 = UI.Font(13, 700)
        UI.TextMid("La pierre", f13, x0, ySectionPierre + S(11), Co.Text3)
        UI.TextMid("L'inscription", f13, x0, ySectionTexte + S(11), Co.Text3)
        UI.TextMid("Lettres", police14, lettresX, piedCY, Co.Text)
    end

    return fr
end

net.Receive("lbdh_clerge_tombe_ouvrir", function()
    local ent = net.ReadEntity()
    if IsValid(ent) and ent:GetClass() == "ent_lbdh_tombe" then ouvrir(ent) end
end)

