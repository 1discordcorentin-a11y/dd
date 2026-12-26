-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/artillerie/10_fenetres.lua
-- client/artillerie/10_fenetres.lua : la fenêtre de la batterie (message lbdh_entr.artillerie.poste), sur le kit de
-- la base (LBDH_ENTR.UI). Un seul écran : la pièce et son état, trois niveaux, « comment faire » en quatre étapes,
-- Commencer. Pas de choix de pièce ni d'observateur, pas d'ordre d'exercice à lire : le carnet de tir (20_carnet.lua)
-- dit tout pendant l'exercice. Pour le staff : remonter la batterie, montrer les cibles, retirer.
-- Le client ne décide de rien : il demande un niveau, le serveur revérifie et choisit la cible.
local E = LBDH_ENTR
local K = E.UI
local UI = Limule.UI
local A = E.A
local AR = E.Arti
local S = UI.S

AR.Cl = AR.Cl or {}
local memo = AR.Cl.memo or { niveau = 1 }
AR.Cl.memo = memo

local function T(k, v) return Limule.L("lbdh_entr.artillerie." .. k, v) end
AR.T = T

-- === Briques ====================================================================

-- Titre de section (capitales écrites dans les textes, jamais string.upper).
local function section(parent, texte)
    local p = vgui.Create("Panel", parent)
    p:SetTall(S(28))
    p.Paint = function(_, w, h) K.TexteMid(texte, 15, 700, 0, h / 2, UI.Colors.Text3) end
    return p
end

-- Carte cliquable : fond Surface1, contour qui passe à l'or quand elle est choisie, survol doux.
-- peindre(self, w, h, C, actif) dessine le contenu ; self.choisi, self:SetEnabled().
local function carte(parent, peindre, onClick)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Paint = function(s, w, h)
        local C = UI.Colors
        local actif = s:IsEnabled()
        local hov = UI.Anim(s, "h", (actif and s:IsHovered()) and 1 or 0, 16)
        local sel = UI.Anim(s, "s", s.choisi and 1 or 0, 14)
        local fond = UI.Mix(C.Surface1, C.Accent, 0.07 * sel + 0.03 * hov)
        local bord = UI.LerpColor(UI.PC(s, "b"), math.max(sel, hov * 0.35), C.Line, C.Accent)
        K.Cadre(0, 0, w, h, S(10), fond, bord)
        peindre(s, w, h, C, actif)
        return true
    end
    b.DoClick = function(s)
        if not s:IsEnabled() then return K.Son("refus") end
        K.Son("choix")
        onClick(s)
    end
    return b
end

-- Pastille d'état (texte court sur fond teinté), alignée à droite sur cy. Renvoie sa largeur.
local function etiquette(texte, xDroite, cy, col)
    local C = UI.Colors
    local f = K.Font(15, 700)
    local w = UI.TextW(texte, f) + S(20)
    local h = S(26)
    UI.Pill(xDroite - w, cy - h / 2, w, h, UI.Mix(C.Surface2, col, 0.16))
    UI.TextMid(texte, f, xDroite - w / 2, cy, col, TEXT_ALIGN_CENTER)
    return w
end

-- Bloc de texte replié qui prend la hauteur de son contenu (Dock TOP). lignes = { { texte, px, poids, coul, marge } }.
local function bloc(parent, lignes)
    local p = vgui.Create("Panel", parent)
    p.lignes = lignes
    p.Mesurer = function(s, w)
        local pad = S(16)
        local y = pad
        for _, l in ipairs(s.lignes) do
            y = y + (l[5] and S(l[5]) or 0)
            y = y + K.Paragraphe(l[1], l[2], l[3], 0, 0, math.max(w - pad * 2, S(40)), nil, false)
        end
        s:SetTall(y + pad)
    end
    p.PerformLayout = function(s, w) s:Mesurer(w) end
    p.Paint = function(s, w, h)
        local C = UI.Colors
        local pad = S(16)
        K.Carte(0, 0, w, h)
        local y = pad
        for _, l in ipairs(s.lignes) do
            y = y + (l[5] and S(l[5]) or 0)
            local col = isstring(l[4]) and C[l[4]] or l[4] or C.Text
            y = y + K.Paragraphe(l[1], l[2], l[3], pad, y, w - pad * 2, col)
        end
    end
    return p
end

-- === Fenêtre de la batterie ========================================================

-- d = données de artillerie.poste. etat : 0 libre, 1 tu es dessus, 2 occupée, 3 pas de pièce.
function AR.OuvrirBatterie(d)
    local allemand = d.camp == 2
    local aPiece = d.etat ~= 3 and d.piece ~= ""
    local function dispo(n) return aPiece and d.etat ~= 2 and d.niveaux[n] and d.niveaux[n].ok end
    if not dispo(memo.niveau) then
        for n = 1, 3 do if dispo(n) then memo.niveau = n break end end
    end

    local f = K.Fenetre({
        titre = T("poste.titre"),
        sousTitre = T(allemand and "poste.sous_de" or "poste.sous_us"),
        icone = "crosshair", largeur = 820, hauteur = d.staff and 760 or 640,
    })
    local corps = f:Corps()

    -- pied : staff à gauche, Fermer + Commencer à droite
    local pied = vgui.Create("Panel", corps)
    pied:Dock(BOTTOM)
    pied:SetTall(d.staff and S(136) or S(44))
    pied:DockMargin(0, S(14), 0, 0)
    local lancer = K.Bouton(pied, T("poste.commencer"), function(b)
        if not IsValid(d.poste) then return end
        b:SetBusy(true)
        A.Net.SendToServer("artillerie.lancer", { poste = d.poste, niveau = memo.niveau })
        f:Fermer()
    end, { variant = "primary", icone = "play" })
    local fermer = K.Bouton(pied, T("poste.fermer"), function() f:Fermer() end, { variant = "ghost" })
    local staffB = {}
    if d.staff then
        local function reglage(action)
            if IsValid(d.poste) then A.Net.SendToServer("artillerie.reglage", { poste = d.poste, action = action }) end
        end
        -- remonter : le serveur renvoie la fenêtre à jour
        staffB[1] = K.Bouton(pied, T("staff.remonter"), function(b)
            b:SetBusy(true)
            reglage(1)
        end, { variant = "secondary", icone = "arrows-clockwise", petit = true })
        staffB[2] = K.Bouton(pied, T("staff.montrer"), function() reglage(2) end,
            { variant = "secondary", icone = "eye", petit = true })
        -- retirer : un second clic dans les 4 s confirme
        local confirme = 0
        staffB[3] = K.Bouton(pied, T("staff.retirer"), function(b)
            if CurTime() > confirme then
                confirme = CurTime() + 4
                b:SetLabel(T("staff.retirer_confirmer"))
                pied:InvalidateLayout()
                timer.Simple(4, function()
                    if IsValid(b) then
                        b:SetLabel(T("staff.retirer"))
                        if IsValid(pied) then pied:InvalidateLayout() end
                    end
                end)
                return
            end
            reglage(3)
            f:Fermer()
        end, { variant = "danger", icone = "trash", petit = true })
    end
    pied.PerformLayout = function(_, w, h)
        lancer:SetPos(w - lancer:GetWide(), h - lancer:GetTall())
        fermer:SetPos(w - lancer:GetWide() - S(10) - fermer:GetWide(), h - fermer:GetTall())
        local x = S(16)
        for _, b in ipairs(staffB) do
            b:SetPos(x, h - b:GetTall() - S(12))
            x = x + b:GetWide() + S(8)
        end
    end
    pied.Paint = function(_, w, h)
        if not d.staff then return end
        local C = UI.Colors
        local lw = w - lancer:GetWide() - fermer:GetWide() - S(40)
        K.Carte(0, 0, lw, h, UI.Mix(C.Surface1, C.Info, 0.05))
        K.Texte(T("staff.titre"), 15, 700, S(16), S(10), C.Info)
        K.Paragraphe(T("staff.aide"), 15, 500, S(16), S(32), lw - S(32), C.Text2)
    end

    -- la pièce de la batterie et son état
    local piece = vgui.Create("Panel", corps)
    piece:Dock(TOP)
    piece:SetTall(S(84))
    piece.Paint = function(_, w, h)
        local C = UI.Colors
        K.Carte(0, 0, w, h)
        local col = (aPiece and d.etat ~= 2) and C.Accent or C.Warn
        UI.Dot(S(42), h / 2, S(48), UI.Mix(C.Surface2, col, 0.18))
        UI.DrawIcon(aPiece and "crosshair" or "warning", S(42), h / 2, 24, col, "bold")
        if not aPiece then
            K.Texte(T("poste.sans_piece"), 20, 700, S(80), S(16), C.Text)
            K.Paragraphe(T("poste.sans_piece_aide"), 15, 500, S(80), S(44), w - S(100), C.Text2)
            return
        end
        K.Texte(d.piece, 20, 700, S(80), S(16), C.Text)
        local detail = Limule.L(AR.CleFamille(d.famille)) .. " · " .. T("poste.portee", { m = d.portee })
        if not d.propre then detail = detail .. " · " .. T("poste.repli") end
        K.Texte(detail, 15, 500, S(80), S(46), C.Text2)
        if d.etat == 2 then
            etiquette(T("poste.occupee", { nom = d.occupant or "?" }), w - S(16), h / 2, C.Warn)
        elseif d.etat == 1 then
            etiquette(T("poste.sienne"), w - S(16), h / 2, C.Ok)
        else
            etiquette(T("poste.libre"), w - S(16), h / 2, C.Ok)
        end
    end

    -- niveaux
    local tNiv = section(corps, T("poste.niveau"))
    tNiv:Dock(TOP)
    tNiv:DockMargin(0, S(12), 0, 0)
    local rangee = vgui.Create("Panel", corps)
    rangee:Dock(TOP)
    rangee:SetTall(S(138))
    local cartes = {}
    local etapes
    for n = 1, 3 do
        local c = carte(rangee, function(s, w, h, C, actif)
            local on = s.choisi
            K.Texte(tostring(n), 33, 700, S(16), S(8), on and C.Accent or (actif and C.Text2 or C.Text3))
            K.Texte(T("niveau.n" .. n .. ".titre"), 20, 700, S(46), S(16), actif and C.Text or C.Text3)
            K.Paragraphe(T("niveau.n" .. n .. ".desc"), 15, 500, S(16), S(52), w - S(32), actif and C.Text2 or C.Text3)
            local nv = d.niveaux[n]
            if nv and nv.ok then
                K.TexteMid(T("niveau.dist", { a = nv.a, b = nv.b }), 15, 700, S(16), h - S(20), actif and C.Accent or C.Text3)
            else
                K.TexteMid(T("niveau.aucune"), 15, 700, S(16), h - S(20), C.Warn)
            end
        end, function(s)
            memo.niveau = n
            for _, x in ipairs(cartes) do x.choisi = x.niveau == n end
            lancer:SetEnabled(true)
            if etapes then etapes:Maj() end
        end)
        c.niveau = n
        c.choisi = memo.niveau == n and dispo(n)
        c:SetEnabled(dispo(n) == true)
        cartes[n] = c
    end
    rangee.PerformLayout = function(_, w, h)
        local gap = S(10)
        local cw = math.floor((w - gap * 2) / 3)
        for i, c in ipairs(cartes) do
            c:SetPos((i - 1) * (cw + gap), 0)
            c:SetSize(i == 3 and (w - 2 * (cw + gap)) or cw, h)
        end
    end

    -- comment faire : quatre étapes, la dernière avec l'objectif du niveau choisi
    local tEtapes = section(corps, T("poste.deroule"))
    tEtapes:Dock(TOP)
    tEtapes:DockMargin(0, S(12), 0, 0)
    local function lignes()
        local par = (AR.Config.Niveaux[memo.niveau] or AR.Config.Niveaux[1]).par
        return {
            { "1.  " .. T("poste.etape1"), 19, 500, "Text" },
            { "2.  " .. T("poste.etape2"), 19, 500, "Text", 8 },
            { "3.  " .. T("poste.etape3"), 19, 500, "Text", 8 },
            { "4.  " .. T("poste.etape4", { par = par, max = AR.Config.MaxCoups }), 19, 500, "Text", 8 },
            { T("poste.regle"), 15, 500, "Text3", 12 },
        }
    end
    etapes = bloc(corps, lignes())
    etapes:Dock(TOP)
    etapes.Maj = function(s)
        s.lignes = lignes()
        s:InvalidateLayout()
    end

    lancer:SetEnabled(dispo(memo.niveau) == true)
    return f
end

A.Net.Receive("artillerie.poste", function(d) AR.OuvrirBatterie(d) end)

