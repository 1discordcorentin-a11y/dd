-- oink.industries
-- lua source: addons/lp_grattage/lua/lp_grattage/cl_ticket.lua
--[[-------------------------------------------------------------------------
    lp_grattage : le ticket à gratter (client) — 1.1.0 : tickets illustrés
    - La carte est une image (pack Workshop « Liberty Paris - Grattage », materials/lp_grattage/) : machine à sous pour
      le Pactole (3 fenêtres), casino pour le Grand Palais (9 cases). Les symboles sont des images, le tableau des gains
      (3 symboles = montant), le code-barres et le numéro sont écrits par le code d'après la configuration.
    - Pellicule argentée (texture qui se répète) grattée à la souris avec une pièce : elle part par petits morceaux sous
      la pièce, avec des copeaux et un bruit de grattage. Une case grattée à plus de 60 % se dévoile d'elle-même.
    - Fin : cases gagnantes cerclées d'or, ligne du tableau surlignée, confettis ; envoi de LPGrattage.Fini.
      Le résultat vient du serveur (tiré à l'achat) : cette fenêtre ne décide de rien.
    - Échap ou croix avant la fin = tout est dévoilé (le ticket ne peut pas être « jeté » sans être réglé).
    - Sans le pack Workshop (image manquante), la carte est remplacée par un fond uni et des noms de symboles.
    NB : se charge avant lp_hud : LPHud est lu à l'ouverture, jamais au chargement du fichier.
---------------------------------------------------------------------------]]
local G = LPGrattage
local cfg = G.Config

local CW, CH = 440, 660            -- unités de la carte (= image du ticket)
local COLS, LIGNES = 20, 10        -- finesse de la pellicule (morceaux par case)
local SEUIL = 0.6                  -- part grattée qui dévoile la case
local TUILE = 150                  -- la texture de pellicule se répète tous les 150 unités de carte
local ARGENT = { 155, 164, 185 }

---------------------------------------------------------------- images (chargées une fois)
local mats = {}
local function image(chemin)
    if mats[chemin] == nil then
        local m = Material(chemin, "smooth mips")
        mats[chemin] = (m and not m:IsError()) and m or false
    end
    return mats[chemin] or nil
end
local matPellicule
local function pellicule()
    if matPellicule == nil then
        local m = Material(cfg.Pellicule, "noclamp smooth")
        matPellicule = (m and not m:IsError()) and m or false
    end
    return matPellicule or nil
end
local function symbole(nom) return image("lp_grattage/sym_" .. nom .. ".png") end

---------------------------------------------------------------- polices
local P, LH = {}, {}
local policesFaites = false
local function polices()
    local H = LPHud
    if not H then return false end
    P.Montant  = H.Police("LPGratMontant", 900, 15)
    P.Texte    = H.Police("LPGratTexte", 600, 13)
    P.Petit    = H.Police("LPGratPetit", 600, 12)
    P.Label    = H.Police("LPGratLabel", 800, 10)
    P.Resultat = H.Police("LPGratResultat", 900, 24)
    P.Bouton   = H.Police("LPGratBouton", 800, 14)
    P.Piece    = H.Police("LPGratPiece", 900, 14)
    P.Secours  = H.Police("LPGratSecours", 900, 30)
    for k, v in pairs(P) do LH[k] = H.Hauteur(v) end
    policesFaites = true
    return true
end
hook.Add("LPHud_Echelle", "LPGrattage.Polices", function() if policesFaites then polices() end end)

local function couleur(c, a) surface.SetDrawColor(c[1], c[2], c[3], a or 255) end
local function plus(c, d) return { math.Clamp(c[1] + d, 0, 255), math.Clamp(c[2] + d, 0, 255), math.Clamp(c[3] + d, 0, 255) } end
local function col(c, a) return Color(c[1], c[2], c[3], a or 255) end
local NOIR = Color(0, 0, 0, 230)

local function son(chemin)
    if isstring(chemin) and chemin ~= "" and file.Exists("sound/" .. chemin, "GAME") then surface.PlaySound(chemin) end
end

-- code-barres (décor, stable pour un numéro)
local function codeBarres(x, y, w, h, graine)
    local etatAlea = (graine * 1103515245 + 12345) % 2147483648
    local function alea()
        etatAlea = (etatAlea * 1103515245 + 12345) % 2147483648
        return etatAlea / 2147483648
    end
    surface.SetDrawColor(20, 20, 24, 255)
    local cx = x
    while cx < x + w do
        local lw = alea() < 0.5 and 1 or (alea() < 0.6 and 2 or 3)
        if alea() < 0.62 then surface.DrawRect(math.floor(cx), y, lw, h) end
        cx = cx + lw + (alea() < 0.5 and 1 or 2)
    end
end

-- fond de carte : l'image, ou à défaut un fond uni avec le nom
local function dessinerCarte(t, x, y, w, h)
    local m = image(t.fond)
    if m then
        surface.SetMaterial(m)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(x, y, w, h)
        draw.NoTexture()
        return true
    end
    local H = LPHud
    H.Boite(x, y, w, h, math.floor(w * 0.035), t.couleurs.fond, 255)
    draw.SimpleTextOutlined(string.upper(t.nom), P.Secours, x + w / 2, y + h * 0.1, col(t.couleurs.accent), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, NOIR)
    return false
end

-- tableau des gains : 3 symboles = montant
local function dessinerTableau(t, ox, oy, k, gagnant, maintenant, apercu)
    local tb = t.tableau
    if not tb then return end
    local taille = math.floor((tb.ligne - 4) * k)
    for i, g in ipairs(t.gains) do
        local y = oy + (tb.y + (i - 1) * tb.ligne) * k
        if gagnant == i then
            local pulse = 120 + 60 * math.sin(maintenant * 5)
            LPHud.Boite(ox + (tb.x - 6) * k, y - 1 * k, (tb.w + 12) * k, (tb.ligne - 1) * k, 6 * k, t.couleurs.accent, pulse)
        end
        local m = symbole(g[3])
        for s = 0, 2 do
            local sx = ox + (tb.x + s * (tb.ligne - 1)) * k
            if m then
                surface.SetMaterial(m)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawTexturedRect(sx, y + 1 * k, taille, taille)
            end
        end
        draw.NoTexture()
        if not apercu then
            local yt = y + (tb.ligne - 2) * k / 2
            draw.SimpleTextOutlined("=", P.Montant, ox + (tb.x + 3 * (tb.ligne - 1) + 12) * k, yt, col(t.couleurs.texte), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, NOIR)
            draw.SimpleTextOutlined(G.Argent(g[1]), P.Montant, ox + (tb.x + 3 * (tb.ligne - 1) + 28) * k, yt, col(t.couleurs.accent), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, NOIR)
            draw.SimpleTextOutlined(G.UneSur(g[2]) .. "  ·  " .. G.Pourcent(g[2]), P.Label, ox + (tb.x + tb.w) * k, yt, col(t.couleurs.texte, 230), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, NOIR)
        end
    end
end

local fenetre

---------------------------------------------------------------- fermeture
local function fermer()
    if IsValid(fenetre) then
        if fenetre.Boucle then fenetre.Boucle:Stop() end
        fenetre:Remove()
    end
    fenetre = nil
end
G.FermerTicket = fermer

---------------------------------------------------------------- ouverture
function G.OuvrirTicket(d)
    local H = LPHud
    if not H then return end
    if not policesFaites and not polices() then return end
    fermer()
    if LPMagasin and LPMagasin.FermerBoutique then LPMagasin.FermerBoutique() end

    local S = H.S
    local t = d.def
    local c = t.couleurs
    local largeur = math.min(S(420), math.floor(ScrH() * 0.82 * CW / CH))   -- tient dans l'écran
    local k = largeur / CW
    local hauteurCarte = math.floor(CH * k)
    local hBarre = S(58)
    local W, Hh = largeur, hauteurCarte + S(8) + hBarre
    local rayon = math.max(8, math.floor(12 * k))                          -- rayon de la pièce

    local p = vgui.Create("EditablePanel")
    fenetre = p
    p:SetSize(W, Hh)
    p:Center()
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    p.Ouvert = RealTime()
    p.Fin = RealTime() + d.delai

    local etat = { fini = false, finT = 0, envoye = false, dernier = nil, grattageT = 0, copeaux = {}, confettis = {} }
    p.Etat = etat

    -- cases : position (pixels), pellicule (masque), compte gratté
    local cases = {}
    for i, r in ipairs(t.cases) do
        local x, y, w, h = math.floor(r[1] * k), math.floor(r[2] * k), math.floor(r[3] * k), math.floor(r[4] * k)
        local cx, cy, masque = {}, {}, {}
        for n = 0, COLS do cx[n] = x + math.floor(n * w / COLS) end
        for n = 0, LIGNES do cy[n] = y + math.floor(n * h / LIGNES) end
        for n = 1, COLS * LIGNES do masque[n] = true end
        local g = t.gains[d.cases[i]]
        cases[i] = {
            x = x, y = y, w = w, h = h, cx = cx, cy = cy, masque = masque,
            restant = COLS * LIGNES, total = COLS * LIGNES, devoile = false, devoileT = 0,
            symbole = g and g[3], nomSymbole = g and string.upper(g[3]) or "?",
            gagnante = d.gi > 0 and d.cases[i] == d.gi,
        }
    end
    p.Cases = cases

    -- son de grattage en boucle (s'il existe dans le jeu)
    local cheminBoucle = cfg.Sons and cfg.Sons.Gratter
    if isstring(cheminBoucle) and file.Exists("sound/" .. cheminBoucle, "GAME") then
        p.Boucle = CreateSound(LocalPlayer(), cheminBoucle)
    end

    local function envoyerFini()
        if etat.envoye then return end
        etat.envoye = true
        net.Start("LPGrattage.Fini")
        net.WriteUInt(d.n, 32)
        net.SendToServer()
    end

    local function terminer()
        if etat.fini then return end
        etat.fini = true
        etat.finT = RealTime()
        envoyerFini()
        if d.gi > 0 then
            son(cfg.Sons.Gagne)
            local gros = d.gain >= math.max(cfg.Annonce, t.prix * 10)
            if gros then timer.Simple(0.35, function() if IsValid(p) then son(cfg.Sons.Gagne) end end) end
            local n = gros and 160 or 70
            for i = 1, n do
                etat.confettis[i] = {
                    x = math.random(0, W), y = -math.random(0, math.floor(Hh * 0.6)), vx = math.Rand(-30, 30), vy = math.Rand(90, 220),
                    taille = math.random(S(4), S(8)), phase = math.Rand(0, 6.28),
                    col = (i % 3 == 0) and { 255, 255, 255 } or ((i % 3 == 1) and c.accent or plus(c.accent, -45)),
                }
            end
        else
            son(cfg.Sons.Perdu)
        end
    end

    local function devoiler(cs, silencieux)
        if cs.devoile then return end
        cs.devoile = true
        cs.devoileT = RealTime()
        if not silencieux then son(cfg.Sons.Case) end
        for _, autre in ipairs(cases) do if not autre.devoile then return end end
        timer.Simple(0.3, function() if IsValid(p) then terminer() end end)
    end

    local function toutGratter()
        local silence = false
        for _, cs in ipairs(cases) do
            if not cs.devoile then devoiler(cs, silence) silence = true end
        end
    end
    p.ToutGratter = toutGratter

    -- gratte un disque de pellicule autour de (x, y)
    local function gratter(x, y)
        local r = rayon * (0.85 + math.random() * 0.3)
        local r2 = r * r
        local touche = false
        for _, cs in ipairs(cases) do
            if not cs.devoile and x + r >= cs.x and x - r <= cs.x + cs.w and y + r >= cs.y and y - r <= cs.y + cs.h then
                local lc, hc = cs.w / COLS, cs.h / LIGNES
                local c0 = math.max(0, math.floor((x - r - cs.x) / lc))
                local c1 = math.min(COLS - 1, math.floor((x + r - cs.x) / lc))
                local l0 = math.max(0, math.floor((y - r - cs.y) / hc))
                local l1 = math.min(LIGNES - 1, math.floor((y + r - cs.y) / hc))
                for lig = l0, l1 do
                    for cl = c0, c1 do
                        local n = lig * COLS + cl + 1
                        if cs.masque[n] then
                            local mx = cs.x + (cl + 0.5) * lc - x
                            local my = cs.y + (lig + 0.5) * hc - y
                            if mx * mx + my * my <= r2 then
                                cs.masque[n] = false
                                cs.restant = cs.restant - 1
                                touche = true
                                if #etat.copeaux < 140 and math.random() < 0.35 then
                                    etat.copeaux[#etat.copeaux + 1] = {
                                        x = cs.x + (cl + 0.5) * lc, y = cs.y + (lig + 0.5) * hc,
                                        vx = math.Rand(-40, 40), vy = math.Rand(-30, 10), t = RealTime(),
                                        taille = math.random(S(2), S(4)), teinte = math.random(-20, 20),
                                    }
                                end
                            end
                        end
                    end
                end
                if 1 - cs.restant / cs.total >= SEUIL then devoiler(cs) end
            end
        end
        if touche then etat.grattageT = RealTime() end
    end

    local function surUneCase(x, y)
        for _, cs in ipairs(cases) do
            if x >= cs.x - rayon and x <= cs.x + cs.w + rayon and y >= cs.y - rayon and y <= cs.y + cs.h + rayon then return true end
        end
        return false
    end

    local echapAvant = false
    function p:Think()
        -- Échap : tout dévoiler, puis fermer
        local echap = input.IsKeyDown(KEY_ESCAPE)
        if echap and not echapAvant then
            gui.HideGameUI()
            if etat.fini then fermer() return else toutGratter() end
        end
        echapAvant = echap

        -- révélation automatique
        if not etat.fini and RealTime() >= self.Fin then toutGratter() end

        -- grattage à la souris (pas interpolés : aucun trou même en geste rapide)
        local mx, my = self:CursorPos()
        local survol = not etat.fini and surUneCase(mx, my) and vgui.GetHoveredPanel() == self
        self:SetCursor(survol and "blank" or "arrow")
        if survol and input.IsMouseDown(MOUSE_LEFT) then
            if etat.dernier then
                local dx, dy = mx - etat.dernier[1], my - etat.dernier[2]
                local dist = math.sqrt(dx * dx + dy * dy)
                local pas = math.max(1, math.ceil(dist / (rayon * 0.45)))
                for n = 1, pas do gratter(etat.dernier[1] + dx * n / pas, etat.dernier[2] + dy * n / pas) end
            else
                gratter(mx, my)
            end
            etat.dernier = { mx, my }
        else
            etat.dernier = nil
        end

        -- bruit de grattage tant que la pièce enlève de la pellicule
        if self.Boucle then
            local actif = RealTime() - etat.grattageT < 0.09
            if actif and not self.Boucle:IsPlaying() then self.Boucle:PlayEx(0.45, 115) end
            if not actif and self.Boucle:IsPlaying() then self.Boucle:Stop() end
        end
    end

    function p:OnRemove() if self.Boucle then self.Boucle:Stop() end end

    ---------------------------------------------------------------- dessin
    local illustre = image(t.fond) ~= nil

    local function dessinerCase(cs, maintenant)
        -- symbole (sous la pellicule)
        local m = cs.symbole and symbole(cs.symbole)
        local taille = math.floor(math.min(cs.w, cs.h) * 0.94)
        if m then
            surface.SetMaterial(m)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(cs.x + (cs.w - taille) / 2, cs.y + (cs.h - taille) / 2, taille, taille)
            draw.NoTexture()
        else
            H.Boite(cs.x, cs.y, cs.w, cs.h, S(6), { 243, 239, 227 }, 255)
            draw.SimpleText(cs.nomSymbole, P.Label, cs.x + cs.w / 2, cs.y + cs.h / 2, Color(11, 20, 40), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- pellicule argentée (fondu de 0,3 s une fois la case dévoilée)
        local alpha = 255
        if cs.devoile then alpha = 255 * (1 - math.Clamp((maintenant - cs.devoileT) / 0.3, 0, 1)) end
        if alpha > 1 then
            local tex = pellicule()
            if tex then surface.SetMaterial(tex) end
            surface.SetDrawColor(255, 255, 255, alpha)
            local u = 1 / (TUILE * k)
            local n = 0
            for lig = 0, LIGNES - 1 do
                local y0, y1 = cs.cy[lig], cs.cy[lig + 1]
                for cl = 0, COLS - 1 do
                    n = n + 1
                    if cs.masque[n] then
                        local x0, x1 = cs.cx[cl], cs.cx[cl + 1]
                        if tex then
                            surface.DrawTexturedRectUV(x0, y0, x1 - x0, y1 - y0, x0 * u, y0 * u, x1 * u, y1 * u)
                        else
                            surface.SetDrawColor(ARGENT[1], ARGENT[2], ARGENT[3], alpha)
                            surface.DrawRect(x0, y0, x1 - x0, y1 - y0)
                        end
                    end
                end
            end
            draw.NoTexture()
        end

        -- résultat : cases gagnantes cerclées d'or, les autres assombries
        if etat.fini and d.gi > 0 then
            if cs.gagnante then
                local pulse = 170 + 85 * math.sin((maintenant - etat.finT) * 5)
                couleur(c.accent, pulse)
                surface.DrawOutlinedRect(cs.x - S(3), cs.y - S(3), cs.w + S(6), cs.h + S(6), S(4))
            else
                surface.SetDrawColor(0, 0, 0, 120)
                surface.DrawRect(cs.x, cs.y, cs.w, cs.h)
            end
        end
    end

    function p:Paint(w, h)
        local maintenant = RealTime()
        self:SetAlpha(255 * math.Clamp((maintenant - self.Ouvert) / 0.2, 0, 1))

        -- carte
        dessinerCarte(t, 0, 0, w, hauteurCarte)
        for _, cs in ipairs(cases) do dessinerCase(cs, maintenant) end
        dessinerTableau(t, 0, 0, k, etat.fini and d.gi > 0 and d.gi or nil, maintenant)
        if t.code then
            codeBarres(t.code.x * k, t.code.y * k, t.code.w * k * 0.5, t.code.h * k, d.n)
            draw.SimpleText(d.numero .. (d.test and "  ·  TEST" or ""), P.Label, (t.code.x + t.code.w) * k, (t.code.y + t.code.h / 2) * k,
                Color(11, 20, 40), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        if not illustre then
            draw.SimpleText("Pack « Liberty Paris - Grattage » non installé", P.Label, w / 2, hauteurCarte - S(14), col(c.texte, 160), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- barre sous la carte : consigne / compte à rebours, ou résultat
        local yb = hauteurCarte + S(8)
        H.Boite(0, yb, w, hBarre, S(14), c.barre, 245)
        local xt = S(16)
        if etat.fini then
            local f = math.Clamp((maintenant - etat.finT) / 0.25, 0, 1)
            local titre, sous, cl
            if d.gi > 0 and d.gain <= t.prix then
                titre, sous, cl = "REMBOURSÉ  " .. G.Argent(d.gain), "Votre mise vous est rendue.", c.texte
            elseif d.gi > 0 then
                titre, sous, cl = "GAGNÉ !  " .. G.Argent(d.gain), d.test and "Ticket de test : rien n'est versé." or
                    (d.gain >= cfg.BanqueDes and "Versé sur votre compte bancaire." or "Versé en liquide."), c.accent
            else
                titre, sous, cl = "PERDU", "Pas de chance cette fois.", c.texte
            end
            H.Texte(titre, P.Resultat, xt, yb + S(6), cl, 255 * f)
            H.Texte(sous, P.Petit, xt + S(1), yb + S(6) + LH.Resultat, c.texte, 190 * f)
        else
            local reste = math.max(0, math.ceil(self.Fin - maintenant))
            H.Texte("Clic gauche maintenu : grattez avec la pièce.", P.Texte, xt, yb + S(11), c.texte, 235)
            H.Texte(string.format("Dévoilé automatiquement dans %d:%02d", math.floor(reste / 60), reste % 60), P.Petit,
                xt, yb + S(13) + LH.Texte, c.texte, 150)
        end

        -- copeaux de pellicule
        local dt = FrameTime()
        for i = #etat.copeaux, 1, -1 do
            local cp = etat.copeaux[i]
            local age = maintenant - cp.t
            if age > 0.8 then
                table.remove(etat.copeaux, i)
            else
                cp.vy = cp.vy + 420 * dt
                cp.x, cp.y = cp.x + cp.vx * dt, cp.y + cp.vy * dt
                surface.SetDrawColor(ARGENT[1] + cp.teinte, ARGENT[2] + cp.teinte, ARGENT[3] + cp.teinte, 255 * (1 - age / 0.8))
                surface.DrawRect(cp.x, cp.y, cp.taille, cp.taille)
            end
        end

        -- confettis
        for i = #etat.confettis, 1, -1 do
            local cf = etat.confettis[i]
            cf.y = cf.y + cf.vy * dt
            cf.x = cf.x + (cf.vx + 40 * math.sin(maintenant * 3 + cf.phase)) * dt
            if cf.y > h + S(10) then
                table.remove(etat.confettis, i)
            else
                couleur(cf.col, 235)
                surface.DrawRect(cf.x, cf.y, math.max(1, cf.taille * math.abs(math.sin(maintenant * 6 + cf.phase))), cf.taille)
            end
        end

        -- pièce qui sert à gratter (à la place du curseur, au-dessus des cases)
        local mx, my = self:CursorPos()
        if not etat.fini and surUneCase(mx, my) then
            local appui = input.IsMouseDown(MOUSE_LEFT) and S(1) or 0
            H.Rond(mx + S(2), my + S(3), rayon, { 0, 0, 0 }, 90)
            H.Rond(mx, my + appui, rayon, { 198, 163, 94 }, 255)
            H.Rond(mx, my + appui, rayon - S(3), { 201, 163, 69 }, 255)
            H.Texte("€", P.Piece, mx, my + appui - LH.Piece / 2, { 255, 228, 134 }, 255, TEXT_ALIGN_CENTER)
        end
    end

    -- croix (coin de la carte)
    local x = vgui.Create("DButton", p)
    x:SetText("")
    x:SetSize(S(26), S(26))
    x:SetPos(W - S(26) - S(6), S(6))
    x.Paint = function(s, w, h)
        H.Rond(w / 2, h / 2, w / 2, s:IsHovered() and { 60, 60, 66 } or { 11, 20, 40 }, 230)
        H.Icone("cross", w / 2, h / 2, S(12), { 255, 255, 255 }, s:IsHovered() and 255 or 190)
    end
    x.DoClick = function()
        if etat.fini then fermer() else toutGratter() end
    end

    -- bouton « Tout gratter » / « Fermer » (dans la barre)
    local b = vgui.Create("DButton", p)
    b:SetText("")
    b:SetSize(S(130), S(38))
    b:SetPos(W - S(130) - S(10), hauteurCarte + S(8) + (hBarre - S(38)) / 2)
    b.Paint = function(s, w, h)
        local survol = s:IsHovered()
        if etat.fini then
            H.Boite(0, 0, w, h, S(12), survol and plus(c.accent, 20) or c.accent, 255)
            H.Texte("Fermer", P.Bouton, w / 2, (h - LH.Bouton) / 2, c.barre, 255, TEXT_ALIGN_CENTER)
        else
            H.Boite(0, 0, w, h, S(12), survol and plus(c.barre, 30) or plus(c.barre, 14), 255)
            couleur(c.accent, survol and 255 or 170)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            H.Texte("Tout gratter", P.Bouton, w / 2, (h - LH.Bouton) / 2, c.accent, 255, TEXT_ALIGN_CENTER)
        end
    end
    b.DoClick = function()
        surface.PlaySound("ui/buttonclick.wav")
        if etat.fini then fermer() else toutGratter() end
    end
end

---------------------------------------------------------------- aperçu dans la boutique de la Supérette (lp_magasin 1.0.3)
function G.Apercu(id, x, y, w, h)
    local H = LPHud
    if not H then return end
    if not policesFaites and not polices() then return end
    local t = G.Ticket(id)
    if not t then return end
    local th = h
    local tw = th * CW / CH
    local tx = x + (w - tw) / 2
    local illustre = dessinerCarte(t, tx, y, tw, th)
    local k = tw / CW
    if illustre then
        local tex = pellicule()
        for _, r in ipairs(t.cases) do
            if tex then
                surface.SetMaterial(tex)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawTexturedRect(tx + r[1] * k, y + r[2] * k, r[3] * k, r[4] * k)
            else
                couleur(ARGENT)
                surface.DrawRect(tx + r[1] * k, y + r[2] * k, r[3] * k, r[4] * k)
            end
        end
        draw.NoTexture()
        dessinerTableau(t, tx, y, k, nil, RealTime(), true)
    end
end

---------------------------------------------------------------- réseau
net.Receive("LPGrattage.Ticket", function()
    local d = { n = net.ReadUInt(32) }
    local index = net.ReadUInt(8)
    d.gi = net.ReadUInt(8)
    local nb = net.ReadUInt(8)
    d.cases = {}
    for i = 1, math.min(nb, 16) do d.cases[i] = net.ReadUInt(8) end
    d.delai = net.ReadUInt(16)
    d.test = net.ReadBool()
    d.numero = net.ReadString()
    d.def = G.TicketN(index)
    if not d.def or not d.def.cases or nb ~= #d.def.cases then return end
    for i = 1, nb do if not d.def.gains[d.cases[i]] then return end end
    d.gain = d.gi > 0 and d.def.gains[d.gi] and d.def.gains[d.gi][1] or 0
    G.OuvrirTicket(d)
end)

net.Receive("LPGrattage.Annonce", function()
    local nom = net.ReadString()
    local t = G.TicketN(net.ReadUInt(8))
    local gain = net.ReadUInt(32)
    if not t then return end
    local a = t.couleurs.accent
    chat.AddText(Color(a[1], a[2], a[3]), "[Grattage] ", Color(243, 239, 227), nom .. " vient de gagner ",
        Color(a[1], a[2], a[3]), G.Argent(gain), Color(243, 239, 227), " au « " .. t.nom .. " » !")
end)

