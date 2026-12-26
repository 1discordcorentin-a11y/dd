-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/40_debrief.lua
-- client/40_debrief.lua : débriefing de fin d'exercice (message lbdh_entr.debrief) : note sur 100 dans un anneau,
-- titre réussi / raté (couleur selon le booléen reussi, jamais selon le texte), lignes du bilan, récompenses ou
-- « plafond atteint », bouton Fermer. Reste ouvert tant que le joueur ne le ferme pas (pas de minuterie, pas de
-- fermeture à la mort). Le dernier débriefing se rouvre par lbdh_entr_debrief.
local E = LBDH_ENTR
local K = E.UI
local UI = Limule.UI
local A = E.A
local S = UI.S

local GAUCHE = 230   -- colonne de la note, px 1080p

-- Lignes de récompense (texte, couleur clé, icône).
local function recompenses(d)
    local out = {}
    if d.xpSpe > 0 then out[#out + 1] = { Limule.L("lbdh_entr.debrief.xp_spe", { n = d.xpSpe }), "Accent", "star" } end
    if d.xp > 0 then out[#out + 1] = { Limule.L("lbdh_entr.debrief.xp", { n = d.xp }), "Accent", "trend-up" } end
    if d.points > 0 then out[#out + 1] = { Limule.Plural("lbdh_entr.debrief.points", d.points), "Accent", "gift" } end
    if d.plafonne then
        out[#out + 1] = { Limule.L("lbdh_entr.debrief.plafond", { n = d.parHeure }), "Warn", "hourglass" }
    elseif d.sousSeuil then
        out[#out + 1] = { Limule.L("lbdh_entr.debrief.sous_seuil", { n = d.seuil }), "Text3", "info" }
    elseif d.plafondPoints then
        out[#out + 1] = { Limule.L("lbdh_entr.debrief.plafond_points"), "Warn", "hourglass" }
    end
    if #out == 0 then out[1] = { Limule.L("lbdh_entr.debrief.rien"), "Text3", "info" } end
    return out
end

-- Panneau des lignes du bilan : hauteur calculée à la largeur (repli des textes), dessin d'un bloc.
local function panneauLignes(parent, lignes)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP)
    p.lignes = lignes
    p.Mesurer = function(s, w)
        if s._w == w then return end
        s._w = w
        local fTexte, fEntete = K.Font(19, 500), K.Font(15, 700)
        local y = 0
        s.blocs = {}
        local colPts = S(64)
        for i, l in ipairs(s.lignes) do
            local font = l.entete and fEntete or fTexte
            local x = l.entete and 0 or S(30)
            local maxW = w - x - (l.points and colPts or 0) - S(8)
            if l.entete and i > 1 then y = y + S(10) end
            local lignesTxt = UI.Wrap(l.texte, font, math.max(maxW, S(40)))
            local lh = UI.LineH(font)
            s.blocs[i] = { y = y, x = x, font = font, txt = lignesTxt, lh = lh }
            y = y + #lignesTxt * lh + S(l.entete and 6 or 8)
        end
        s:SetTall(math.max(y, S(10)))
    end
    p.PerformLayout = function(s, w) s:Mesurer(w) end
    p.Paint = function(s, w)
        if not s.blocs then return end
        local C = UI.Colors
        for i, l in ipairs(s.lignes) do
            local b = s.blocs[i]
            if b then
                if not l.entete then
                    local icy = b.y + b.lh / 2
                    if l.ok == true then
                        UI.DrawIcon("check-circle", S(11), icy, 18, C.Ok, "fill")
                    elseif l.ok == false then
                        UI.DrawIcon("x-circle", S(11), icy, 18, C.Bad, "fill")
                    else
                        UI.Dot(S(11), icy, S(6), C.Text3)
                    end
                end
                local col = l.entete and C.Text3 or C.Text
                for k, t in ipairs(b.txt) do
                    draw.SimpleText(t, b.font, b.x, b.y + (k - 1) * b.lh, col)
                end
                if l.points then
                    local txt = (l.points > 0 and "+" or l.points < 0 and "-" or "") .. math.abs(l.points)
                    local pc = l.points > 0 and C.Ok or l.points < 0 and C.Bad or C.Text3
                    draw.SimpleText(txt, K.Font(19, 700), w, b.y, pc, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                end
            end
        end
        return true
    end
    return p
end

function K.OuvrirDebrief(d)
    local def = E.Jeux[d.jeu]
    local f = K.Fenetre({
        titre = def and K.T(def.nom) or d.jeu,
        sousTitre = Limule.L("lbdh_entr.debrief.titre"),
        icone = def and def.icone or "target",
        largeur = 860, hauteur = 620,
        fermerSiMort = false,
    })
    local corps = f:Corps()
    local gains = recompenses(d)

    -- colonne gauche : anneau de la note, titre, durée
    local gauche = vgui.Create("Panel", corps)
    gauche:Dock(LEFT)
    gauche:SetWide(S(GAUCHE))
    gauche:DockMargin(0, S(8), S(24), 0)
    UI.AnimSet(gauche, "n", 0)   -- la note monte de 0 à sa valeur à l'ouverture
    gauche.Paint = function(s, w)
        local C = UI.Colors
        local col = d.reussi and C.Ok or C.Bad
        local cx, cy, r = w / 2, S(96), S(84)
        local t = UI.Anim(s, "n", d.note / 100, 6)
        K.Anneau(cx, cy, r, S(10), t, col, UI.PanelAlpha(s))
        K.TexteMid(tostring(math.Round(t * 100)), 46, 700, cx, cy - S(8), C.Text, TEXT_ALIGN_CENTER)
        K.TexteMid(Limule.L("lbdh_entr.debrief.sur"), 15, 500, cx, cy + S(30), C.Text3, TEXT_ALIGN_CENTER)
        -- titre (réussi / raté : couleur selon le booléen), centré ligne à ligne, puis la durée
        local font = K.Font(20, 700)
        local lh = UI.LineH(font)
        local y = cy + r + S(22)
        for _, l in ipairs(UI.Wrap(d.titre, font, w)) do
            draw.SimpleText(l, font, cx, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + lh
        end
        K.Texte(Limule.L("lbdh_entr.debrief.duree", { t = K.Duree(d.duree) }), 15, 500, cx, y + S(10), C.Text2, TEXT_ALIGN_CENTER)
    end

    -- pied : récompenses + Fermer
    local pied = vgui.Create("Panel", corps)
    pied:Dock(BOTTOM)
    pied:SetTall(S(26) + #gains * S(30) + S(16))
    pied:DockMargin(0, S(14), 0, 0)
    local fermer = K.Bouton(pied, Limule.L("lbdh_entr.fermer"), function() f:Fermer() end, { variant = "primary", icone = "check" })
    pied.PerformLayout = function(s, w, h)
        fermer:SetPos(w - fermer:GetWide(), h - fermer:GetTall())
    end
    pied.Paint = function(s, w, h)
        local C = UI.Colors
        local largeur = w - fermer:GetWide() - S(20)
        K.Carte(0, 0, largeur, h)
        K.Texte(Limule.L("lbdh_entr.debrief.recompenses"), 15, 700, S(16), S(10), C.Text3)
        for i, g in ipairs(gains) do
            local y = S(26) + S(8) + (i - 1) * S(30) + S(12)
            local col = C[g[2]] or C.Text
            UI.DrawIcon(g[3], S(28), y, 18, col, "bold")
            UI.TextMidFit(s, g[1], K.Font(19, 600), S(46), y, largeur - S(62), g[2] == "Text3" and C.Text2 or C.Text)
        end
    end

    -- droite : bilan qui défile
    local defile = vgui.Create("LimuleUIScroll", corps)
    defile:Dock(FILL)
    defile:DockMargin(0, S(8), 0, 0)
    local titreBilan = vgui.Create("Panel", defile)
    titreBilan:Dock(TOP)
    titreBilan:SetTall(S(30))
    titreBilan.Paint = function()
        K.Texte(Limule.L("lbdh_entr.debrief.bilan"), 15, 700, 0, 0, UI.Colors.Text3)
    end
    if #d.lignes == 0 then
        local vide = vgui.Create("Panel", defile)
        vide:Dock(TOP)
        vide:SetTall(S(30))
        vide.Paint = function() K.Texte(Limule.L("lbdh_entr.debrief.vide"), 19, 500, 0, 0, UI.Colors.Text2) end
    else
        panneauLignes(defile, d.lignes)
    end

    K.Son(d.reussi and "succes" or "echec")
    return f
end

A.Net.Receive("debrief", function(d)
    K.DernierDebrief = d
    K.OuvrirDebrief(d)
end)

concommand.Add("lbdh_entr_debrief", function()
    if K.DernierDebrief then K.OuvrirDebrief(K.DernierDebrief) end
end)

