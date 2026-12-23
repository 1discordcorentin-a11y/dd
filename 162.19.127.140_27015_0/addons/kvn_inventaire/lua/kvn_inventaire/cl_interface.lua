-- oink.industries
-- lua source: addons/kvn_inventaire/lua/kvn_inventaire/cl_interface.lua










local I = KvnInv
local cfg = I.Config
local E = I.Etat
local ACT, MSG = I.ACT, I.MSG
local COL = I.Couleurs
local S = I.S


local D = {
    case = 100, ecart = 10, marge = 10, rayonCase = 19,
    padX = 30, padHaut = 20, entete = 40, logo = 36, ecartV = 16, pied = 16, padBas = 18, rayon = 26,
    fermer = 30,
    popW = 196, popPad = 10, popTitre = 18, popEcart = 7, btn1 = 36, btn = 34, rayonBtn = 12, rayonPop = 18,
    rangerW = 236, ligne = 44, iconeLigne = 34,
}

local P = {
    fond = Color(15, 42, 51, 235), bord = Color(127, 232, 220, 66), ombre = Color(8, 24, 32, 30),
    caseVide = Color(13, 36, 45), caseVideSurvol = Color(17, 47, 57),
    case = Color(19, 53, 64), bordSurvol = Color(60, 118, 119),
    caseChoisie = Color(19, 74, 79), halo = Color(34, 201, 190, 40),
    pop = Color(18, 52, 63), popBord = Color(51, 106, 110),
    btn = Color(84, 218, 206), btnSurvol = Color(127, 232, 220),
    sec = Color(63, 91, 99), secSurvol = Color(120, 140, 144),
    orBord = Color(113, 115, 79), orSurvol = Color(255, 209, 102),
    ligneSurvol = Color(20, 73, 81),
    fermer = Color(33, 58, 66), fermerSurvol = Color(240, 106, 90),
}

local AIDE = "Clic gauche sur un objet pour le ramasser · Glisse une case dehors pour la poser"

local logo = Material("kaven/logo.png", "smooth mips")
local degradeHaut = Material("gui/gradient_down")
local degradeBas = Material("gui/gradient_up")
local degradeCote = Material("gui/gradient")

local panneau
local G = { n = 0, cases = {} }



local function boite(r, x, y, w, h, fond, bord, e)
    draw.RoundedBox(r, x, y, w, h, bord)
    draw.RoundedBox(math.max(0, r - e), x + e, y + e, w - 2 * e, h - 2 * e, fond)
end

local function dans(x, y, rx, ry, rw, rh)
    return x >= rx and y >= ry and x < rx + rw and y < ry + rh
end

local function couper(texte, police, largeur)
    surface.SetFont(police)
    if surface.GetTextSize(texte) <= largeur then return texte end
    local n = utf8.len(texte) or #texte
    while n > 1 do
        n = n - 1
        local t = utf8.sub and utf8.sub(texte, 1, n) or texte:sub(1, n)
        t = string.TrimRight(t) .. "…"
        if surface.GetTextSize(t) <= largeur then return t end
    end
    return texte
end

local function initiale(nom)
    local ok, cp = pcall(utf8.codepoint, nom, 1)
    return ok and cp and string.upper(utf8.char(cp)) or "?"
end

local function dessinerIcone(c, x, y, t, alpha)
    local mat = I.Icone(c.m, c.t, c.s)
    if mat then
        surface.SetMaterial(mat)
        surface.SetDrawColor(255, 255, 255, alpha or 255)
        surface.DrawTexturedRect(x, y, t, t)
    else

        c.init = c.init or initiale(c.n or "?")
        draw.SimpleText(c.init, "KvnInv_T26", x + t / 2, y + t / 2, COL.craie30, 1, 1)
    end
end

local function armesRangeables(juste1)
    local ply = LocalPlayer()
    local r = {}
    for _, w in ipairs(ply:GetWeapons()) do
        if I.ArmeRangeable(ply, w) then
            if juste1 then return true end
            local classe = w:GetClass()
            local m = w:GetWeaponWorldModel()
            if not m or m == "" then m = w:GetModel() end
            r[#r + 1] = { classe = classe, nom = I.NomArme(classe), icone = { m = m, t = "arme", s = 0, n = classe } }
        end
    end
    if juste1 then return false end
    return r
end

local function joueurEnFace()
    local moi = LocalPlayer()
    local pos, dir = moi:EyePos(), moi:GetAimVector()
    local meilleur, score = nil, 0.6
    local max2 = cfg.DistanceDonner ^ 2

    for _, p in ipairs(player.GetAll()) do
        if p ~= moi and not p:IsBot() and p:Alive() then
            local d = p:EyePos() - pos
            if d:LengthSqr() < max2 then
                d:Normalize()
                local s = d:Dot(dir)
                if s > score then meilleur, score = p, s end
            end
        end
    end
    return meilleur
end



local function mesurer()
    I.Polices()
    local n = math.max(E.n, E.cap)
    local cols = 5
    local rangs = math.max(1, math.ceil(n / cols))
    G.n, G.cols, G.rangs = n, cols, rangs
    G.case, G.ecart, G.padX = S(D.case), S(D.ecart), S(D.padX)
    local grilleW = cols * G.case + (cols - 1) * G.ecart
    local grilleH = rangs * G.case + (rangs - 1) * G.ecart
    G.w = grilleW + 2 * G.padX
    G.h = S(D.padHaut) + S(D.entete) + S(D.ecartV) + grilleH + S(D.ecartV) + S(D.pied) + S(D.padBas)
    G.x = math.floor((ScrW() - G.w) / 2)
    G.y = math.floor((ScrH() - G.h) / 2)
    G.entete = G.y + S(D.padHaut)
    local gx, gy = G.x + G.padX, G.entete + S(D.entete) + S(D.ecartV)
    G.pied = gy + grilleH + S(D.ecartV)
    G.cases = {}
    for i = 1, n do
        local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
        G.cases[i] = { x = gx + c * (G.case + G.ecart), y = gy + r * (G.case + G.ecart) }
    end

    local f = S(D.fermer)
    G.fermer = { x = G.x + G.w - G.padX - f, y = G.entete + math.floor((S(D.entete) - f) / 2), t = f }
    surface.SetFont("KvnInv_T17")
    G.totalW = surface.GetTextSize(E.total or "")
end

local function caseSous(x, y)
    for i = 1, G.n do
        local r = G.cases[i]
        if dans(x, y, r.x, r.y, G.case, G.case) then return i end
    end
end

local function dansSac(x, y)
    return dans(x, y, G.x, G.y, G.w, G.h)
end

local function surFermer(x, y)
    local f = G.fermer
    return f and dans(x, y, f.x, f.y, f.t, f.t)
end



local rtFlou, matFlou, flouPret
local matEcran = CreateMaterial("kvn_inv_ecran", "UnlitGeneric", { ["$basetexture"] = "_rt_FullFrameFB" })

local function preparerFlou()
    local w, h = math.max(64, math.floor(ScrW() / 4)), math.max(64, math.floor(ScrH() / 4))
    local nom = "kvn_inv_flou_" .. w .. "x" .. h
    rtFlou = GetRenderTargetEx(nom, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 2, 0, IMAGE_FORMAT_RGB888)
    matFlou = CreateMaterial(nom .. "_mat", "UnlitGeneric", { ["$basetexture"] = nom, ["$vertexalpha"] = 1,
        ["$vertexcolor"] = 1 })
end

local function flouter()
    render.UpdateScreenEffectTexture()
    render.PushRenderTarget(rtFlou)
        render.SetMaterial(matEcran)
        render.DrawScreenQuad()
    render.PopRenderTarget()
    render.BlurRenderTarget(rtFlou, 3, 3, 2)
    flouPret = true
end



local PANEL = {}

function PANEL:Init()
    self.a0 = RealTime()
    self.mx, self.my = gui.MousePos()
    self.prochainScan = 0
    self.curseur = "arrow"
    self:SetCursor("arrow")
end


local function placerMenu(i, w, h)
    local r = G.cases[i]
    local px = math.Clamp(math.floor(r.x + G.case / 2 - w / 2), G.x + S(10), G.x + G.w - w - S(10))
    px = math.Clamp(px, S(8), ScrW() - w - S(8))
    local py = r.y + G.case + S(8)
    if py + h > ScrH() - S(8) then py = r.y - S(8) - h end
    return px, py
end

function PANEL:OuvrirMenu(i)
    local c = E.cases[i]
    if not c then self.pop = nil return end
    local actions = I.Actions[c.t] or I.Actions.objet
    local w, pad, ecart = S(D.popW), S(D.popPad), S(D.popEcart)
    local boutons = {}
    local y = pad + S(D.popTitre) + ecart
    local function ajouter(texte, style, act, h)
        boutons[#boutons + 1] = { dx = pad, dy = y, w = w - 2 * pad, h = h, texte = texte, style = style, act = act }
        y = y + h + ecart
    end
    ajouter(actions[1], "primaire", c.t == "objet" and ACT.POSER or ACT.UTILISER, S(D.btn1))
    if actions[2] then ajouter(actions[2], "secondaire", ACT.POSER, S(D.btn)) end
    ajouter("Donner", "or", ACT.DONNER, S(D.btn))

    local reprise = c.t == "arme" and I.Reprise(c.c) or 0
    ajouter(reprise > 0 and ("Détruire · +" .. DarkRP.formatMoney(reprise)) or "Détruire", "detruire", ACT.DETRUIRE, S(D.btn))
    local h = y - ecart + pad
    local px, py = placerMenu(i, w, h)

    local qte = c.q > 1 and c.qte or nil
    local qteW = 0
    if qte then surface.SetFont("KvnInv_T12") qteW = surface.GetTextSize(qte) + S(7) end
    local titre = couper(c.n, "KvnInv_G15", w - 2 * S(14) - qteW)
    surface.SetFont("KvnInv_G15")
    self.pop = { genre = "objet", i = i, c = c, x = px, y = py, w = w, h = h, boutons = boutons, titre = titre,
        titreW = surface.GetTextSize(titre), qte = qte }
    self.cible = joueurEnFace()
    self:MajDonner()
end

function PANEL:MajDonner()
    local p = self.pop
    if not p or p.genre ~= "objet" then return end
    local b
    for _, x in ipairs(p.boutons) do if x.act == ACT.DONNER then b = x end end
    if not b then return end
    b.actif = IsValid(self.cible)
    b.texte = b.actif and couper("Donner à " .. self.cible:Nick(), "KvnInv_G13", b.w - S(14)) or "Donner"
end

function PANEL:OuvrirRanger(i)
    local armes = armesRangeables()
    if #armes == 0 then
        self.pop = nil
        I.MessagePanneau("Tu ne portes aucune arme à ranger.", MSG.INFO)
        return
    end
    local w, pad, ligne = S(D.rangerW), S(D.popPad), S(D.ligne)
    local boutons = {}
    local y = pad + S(D.popTitre) + S(5)
    for k, a in ipairs(armes) do
        if k > 6 then break end
        boutons[#boutons + 1] = { dx = pad, dy = y, w = w - 2 * pad, h = ligne, style = "ligne", act = ACT.RANGER,
            arg = a.classe, icone = a.icone, texte = couper(a.nom, "KvnInv_G13", w - 2 * pad - S(56)) }
        y = y + ligne + S(2)
    end
    local h = y - S(2) + pad
    local px, py = placerMenu(i, w, h)
    self.pop = { genre = "ranger", i = i, x = px, y = py, w = w, h = h, boutons = boutons, titre = "Ranger une arme" }
end

function PANEL:BoutonSous(x, y)
    local p = self.pop
    if not p then return end
    for _, b in ipairs(p.boutons) do
        if dans(x, y, p.x + b.dx, p.y + b.dy, b.w, b.h) then return b end
    end
end

function PANEL:DansPop(x, y)
    local p = self.pop
    return p and dans(x, y, p.x, p.y, p.w, p.h)
end

function PANEL:Activer(b)
    local p = self.pop
    if not p then return end
    if b.style == "or" and not b.actif then
        I.MessagePanneau("Personne en face de toi.", MSG.ERREUR)
        return
    end
    surface.PlaySound("garrysmod/ui_click.wav")
    if b.act == ACT.DETRUIRE and not b.confirme then
        b.confirme = true
        b.texte = "Sûr ? Clique encore"
        return
    end
    if b.act == ACT.RANGER then
        I.Demander(ACT.RANGER, p.i, b.arg)
    elseif b.act == ACT.DONNER then
        I.Demander(ACT.DONNER, p.i, self.cible)
    else
        I.Demander(b.act, p.i)
    end
    if b.act == ACT.RANGER or b.act == ACT.DONNER or b.act == ACT.DETRUIRE then self.pop = nil end
end

function PANEL:ActionPrincipale(i)
    local c = E.cases[i]
    if not c then return end
    surface.PlaySound("garrysmod/ui_click.wav")
    I.Demander(c.t == "objet" and ACT.POSER or ACT.UTILISER, i)
end



function PANEL:Survoler(x, y)
    self.mx, self.my = x, y
    self.bouton = self:BoutonSous(x, y)

    local sousMenu = self:DansPop(x, y)
    self.survol = not sousMenu and caseSous(x, y) or nil
    self.surFermer = not sousMenu and surFermer(x, y)

    local main = self.bouton or self.surFermer or (self.survol and (E.cases[self.survol] or self.peutRanger))
    local curseur = self.glisse and "sizeall" or (main and "hand" or "arrow")
    if curseur ~= self.curseur then
        self.curseur = curseur
        self:SetCursor(curseur)
    end
end

function PANEL:OnCursorMoved(x, y)
    self:Survoler(x, y)
    local p = self.presse
    if p and not self.glisse and E.cases[p.i] and math.abs(x - p.x) + math.abs(y - p.y) > S(6) then
        self.glisse = p.i
        self.pop = nil
        self:Survoler(x, y)
    end
end

function PANEL:OnMousePressed(code)
    local x, y = self:CursorPos()
    self:Survoler(x, y)
    if code == MOUSE_LEFT then
        if self.surFermer then
            I.Fermer()
            return
        end
        local b = self.bouton
        if b then self:Activer(b) return end
        if self:DansPop(x, y) then return end
        local i = self.survol
        if i then
            self.presse = { i = i, x = x, y = y }
            self:MouseCapture(true)
            return
        end
        if dansSac(x, y) then self.pop = nil return end
        if self.pop then self.pop = nil else I.Fermer() end
    elseif code == MOUSE_RIGHT then
        local i = self.survol
        if i and E.cases[i] then
            self:OuvrirMenu(i)
        elseif not dansSac(x, y) and not self:DansPop(x, y) then
            I.Fermer()
        else
            self.pop = nil
        end
    end
end

function PANEL:OnMouseReleased(code)
    if code ~= MOUSE_LEFT then return end
    self:MouseCapture(false)
    local x, y = self:CursorPos()
    local p = self.presse
    self.presse = nil
    if self.glisse then
        local src = self.glisse
        self.glisse = nil
        self:Survoler(x, y)
        local dest = self.survol
        if dest then
            if dest ~= src then
                surface.PlaySound("garrysmod/ui_click.wav")
                E.cases[src], E.cases[dest] = E.cases[dest], E.cases[src]
                I.Demander(ACT.DEPLACER, src, dest)
            end
        elseif not dansSac(x, y) then
            I.Demander(ACT.POSER, src)
        end
        return
    end
    self:Survoler(x, y)
    if not p then return end
    local i = p.i
    local t = RealTime()
    if E.cases[i] then
        local d = self.dernier
        if d and d.i == i and t - d.t < 0.32 then
            self.dernier = nil
            self.pop = nil
            self:ActionPrincipale(i)
        else
            self.dernier = { i = i, t = t }
            if self.pop and self.pop.i == i and self.pop.genre == "objet" then self.pop = nil else self:OuvrirMenu(i) end
        end
    elseif self.pop and self.pop.i == i then
        self.pop = nil
    else
        self:OuvrirRanger(i)
    end
end

function PANEL:OnMouseWheeled()
    return true
end



function PANEL:Think()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or not I.SacEnMain() then I.Fermer() return end
    if gui.IsGameUIVisible() then
        gui.HideGameUI()
        I.Fermer()
        return
    end
    local t = RealTime()
    if t >= self.prochainScan then
        self.prochainScan = t + 0.3
        self.peutRanger = armesRangeables(true)
        if self.pop and self.pop.genre == "objet" then
            local cible = joueurEnFace()
            if cible ~= self.cible then
                self.cible = cible
                self:MajDonner()
            end
        end
    end
end

function PANEL:Pied()
    local m = self.msg
    if m then
        if RealTime() < m.fin then return m.texte, m.couleur end
        self.msg = nil
    end
    if self.glisse then
        if self.survol then return "Relâche pour déplacer", COL.craie50 end
        if not dansSac(self.mx, self.my) then return "Relâche pour poser au sol", COL.or_ end
        return "", COL.craie50
    end
    if self.surFermer then return "Fermer le sac", COL.craie50 end
    local i = self.survol
    if i then
        local c = E.cases[i]
        if c then
            c.pied = c.pied or (c.q > 1 and (c.n .. "  " .. c.qte) or c.n)
            return c.pied, COL.craie70
        end
        if self.peutRanger then return "Clique pour ranger une arme que tu portes", COL.craie50 end
    end
    return AIDE, COL.craie50
end



local function dessinerCases(self, dy)
    local taille, rayon, bord = G.case, S(D.rayonCase), S(2)
    local marge = S(D.marge)
    local icone = taille - 2 * marge
    for i = 1, G.n do
        local r = G.cases[i]
        local x, y = r.x, r.y + dy
        local c = E.cases[i]
        local survol = self.survol == i
        if not c or self.glisse == i then
            if survol and (self.glisse or self.peutRanger) and not c then
                boite(rayon, x, y, taille, taille, P.caseVideSurvol, P.bordSurvol, bord)
                if not self.glisse then draw.SimpleText("+", "KvnInv_T26", x + taille / 2, y + taille / 2, COL.craie42, 1, 1) end
            elseif self.pop and self.pop.i == i and self.pop.genre == "ranger" then
                boite(rayon, x, y, taille, taille, P.caseVideSurvol, COL.lagonClair, bord)
            else
                draw.RoundedBox(rayon, x, y, taille, taille, P.caseVide)
            end
            if c then dessinerIcone(c, x + marge, y + marge, icone, 70) end
        else
            local choisie = self.pop and self.pop.i == i and self.pop.genre == "objet"
            if choisie then
                draw.RoundedBox(rayon + S(4), x - S(4), y - S(4), taille + S(8), taille + S(8), P.halo)
                boite(rayon, x, y, taille, taille, P.caseChoisie, COL.lagonClair, bord)
            elseif survol then
                y = y - S(2)
                boite(rayon, x, y, taille, taille, P.case, P.bordSurvol, bord)
            else
                draw.RoundedBox(rayon, x, y, taille, taille, P.case)
            end
            dessinerIcone(c, x + marge, y + marge, icone)
            if c.q > 1 then
                draw.SimpleText(c.qte, "KvnInv_T14", x + taille - S(9), y + taille - S(6), COL.encre, 2, 4)
                draw.SimpleText(c.qte, "KvnInv_T14", x + taille - S(9), y + taille - S(8), COL.or_, 2, 4)
            end
        end
    end
end

local function dessinerSac(self, dy)
    local x, y, w, h = G.x, G.y + dy, G.w, G.h
    for k = 1, 4 do
        local e = S(6) * k
        draw.RoundedBox(S(D.rayon) + e, x - e, y - e + S(18), w + 2 * e, h + 2 * e, P.ombre)
    end
    boite(S(D.rayon), x, y, w, h, P.fond, P.bord, S(2))


    local hx, hy = x + G.padX, G.entete + dy
    local lt = S(D.logo)
    local ly = hy + math.floor((S(D.entete) - lt) / 2)
    local milieu = hy + math.floor(S(D.entete) / 2)
    draw.RoundedBox(math.floor(lt / 2) + S(2), hx - S(2), ly - S(2), lt + S(4), lt + S(4), COL.lagon)
    if logo:IsError() then
        draw.RoundedBox(math.floor(lt / 2), hx, ly, lt, lt, COL.encre)
        draw.SimpleText("K", "KvnInv_T17", hx + lt / 2, ly + lt / 2, COL.craie, 1, 1)
    else
        surface.SetMaterial(logo)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(hx, ly, lt, lt)
    end
    draw.SimpleText("Inventaire", "KvnInv_T22", hx + lt + S(10), milieu, COL.craie, 0, 1)

    local f = G.fermer
    local fy = f.y + dy
    draw.RoundedBox(math.floor(f.t / 2), f.x, fy, f.t, f.t, self.surFermer and P.fermerSurvol or P.fermer)
    draw.SimpleText("×", "KvnInv_G20", f.x + f.t / 2, fy + f.t / 2 - S(1), self.surFermer and COL.craie or COL.craie70, 1, 1)

    local droite = f.x - S(12)
    draw.SimpleText(E.total, "KvnInv_T17", droite, milieu, COL.craie42, 2, 1)
    draw.SimpleText(E.compte, "KvnInv_T17", droite - G.totalW, milieu, COL.craie, 2, 1)

    dessinerCases(self, dy)

    local texte, couleur = self:Pied()
    draw.SimpleText(texte, "KvnInv_M12", x + w / 2, G.pied + dy + math.floor(S(D.pied) / 2), couleur, 1, 1)
end

local ROUGE, ROUGE_VIF = Color(150, 62, 62), Color(236, 96, 96)
local function dessinerPop(self, dy)
    local p = self.pop
    if not p then return end
    local x, y = p.x, p.y + dy
    draw.RoundedBox(S(D.rayonPop) + S(4), x - S(4), y + S(6), p.w + S(8), p.h + S(8), P.ombre)
    boite(S(D.rayonPop), x, y, p.w, p.h, P.pop, P.popBord, S(2))
    local ty = y + S(D.popPad) + math.floor(S(D.popTitre) / 2)
    draw.SimpleText(p.titre, "KvnInv_G15", x + S(14), ty, COL.craie, 0, 1)
    if p.qte then draw.SimpleText(p.qte, "KvnInv_T12", x + S(14) + p.titreW + S(7), ty + S(1), COL.or_, 0, 1) end
    local r = S(D.rayonBtn)
    for _, b in ipairs(p.boutons) do
        local bx, by = x + b.dx, y + b.dy
        local survol = self.bouton == b
        if b.style == "primaire" then
            draw.RoundedBox(r, bx, by + S(3), b.w, b.h, COL.encre)
            draw.RoundedBox(r, bx, by, b.w, b.h, survol and P.btnSurvol or P.btn)
            draw.SimpleText(b.texte, "KvnInv_T14", bx + b.w / 2, by + b.h / 2, COL.encre, 1, 1)
        elseif b.style == "secondaire" then
            boite(r, bx, by, b.w, b.h, P.pop, survol and P.secSurvol or P.sec, S(2))
            draw.SimpleText(b.texte, "KvnInv_G13", bx + b.w / 2, by + b.h / 2, COL.craie, 1, 1)
        elseif b.style == "or" then
            local bordure = b.actif and (survol and P.orSurvol or P.orBord) or P.sec
            boite(r, bx, by, b.w, b.h, P.pop, bordure, S(2))
            draw.SimpleText(b.texte, "KvnInv_G13", bx + b.w / 2, by + b.h / 2, b.actif and COL.or_ or COL.craie30, 1, 1)
        elseif b.style == "detruire" then
            boite(r, bx, by, b.w, b.h, P.pop, (survol or b.confirme) and ROUGE_VIF or ROUGE, S(2))
            draw.SimpleText(b.texte, "KvnInv_G13", bx + b.w / 2, by + b.h / 2, b.confirme and ROUGE_VIF or COL.craie, 1, 1)
        else
            if survol then draw.RoundedBox(S(11), bx, by, b.w, b.h, P.ligneSurvol) end
            local t = S(D.iconeLigne)
            dessinerIcone(b.icone, bx + S(6), by + math.floor((b.h - t) / 2), t)
            draw.SimpleText(b.texte, "KvnInv_G13", bx + S(50), by + b.h / 2, COL.craie, 0, 1)
        end
    end
end


local function decor(w, h)
    if flouPret then
        surface.SetMaterial(matFlou)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, w, h)
    end
    surface.SetDrawColor(8, 24, 32, flouPret and 105 or 150)
    surface.DrawRect(0, 0, w, h)
    local bande = math.floor(h * 0.3)
    surface.SetDrawColor(8, 24, 32, 120)
    surface.SetMaterial(degradeHaut)
    surface.DrawTexturedRect(0, 0, w, bande)
    surface.SetMaterial(degradeBas)
    surface.DrawTexturedRect(0, h - bande, w, bande)
    surface.SetMaterial(degradeCote)
    surface.DrawTexturedRect(0, 0, bande, h)
    surface.DrawTexturedRectUV(w - bande, 0, bande, h, 1, 0, 0, 1)
end

function PANEL:Paint(w, h)
    local a = math.min(1, (RealTime() - self.a0) / 0.16)
    local e = 1 - (1 - a) ^ 3
    surface.SetAlphaMultiplier(e)

    decor(w, h)

    local dy = math.floor((1 - e) * S(16))
    dessinerSac(self, dy)
    dessinerPop(self, dy)

    if self.glisse then
        local c = E.cases[self.glisse]
        if c then
            local t = S(D.case - 2 * D.marge + 6)
            dessinerIcone(c, self.mx - t / 2, self.my - t / 2, t, 240)
            if c.q > 1 then
                draw.SimpleText(c.qte, "KvnInv_T14", self.mx + t / 2 - S(4), self.my + t / 2 + S(2), COL.encre, 2, 4)
                draw.SimpleText(c.qte, "KvnInv_T14", self.mx + t / 2 - S(4), self.my + t / 2, COL.or_, 2, 4)
            end
        end
    end
    surface.SetAlphaMultiplier(1)
    return true
end

function PANEL:OnRemove()
    hook.Remove("RenderScreenspaceEffects", "KvnInv_Flou")
end

vgui.Register("KvnInvSac", PANEL, "EditablePanel")



function I.PanneauOuvert()
    return IsValid(panneau)
end

function I.Ouvrir()
    if IsValid(panneau) then I.Fermer() return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if not E.recu then I.DemanderSynchro() end
    mesurer()
    flouPret = false
    if cfg.FlouFond then
        if not rtFlou then preparerFlou() end
        hook.Add("RenderScreenspaceEffects", "KvnInv_Flou", flouter)
    end
    panneau = vgui.Create("KvnInvSac")
    panneau:SetPos(0, 0)
    panneau:SetSize(ScrW(), ScrH())
    panneau:MakePopup()
    panneau:SetKeyboardInputEnabled(false)
    panneau:Survoler(panneau:CursorPos())
    surface.PlaySound("garrysmod/ui_return.wav")
end

function I.Fermer()
    hook.Remove("RenderScreenspaceEffects", "KvnInv_Flou")
    if IsValid(panneau) then panneau:Remove() end
    panneau = nil
end

function I.MessagePanneau(texte, genre)
    if I.MessageCoffre and I.MessageCoffre(texte, genre) then return true end
    if not IsValid(panneau) then return false end
    local couleur = genre == MSG.ERREUR and COL.corailClair or (genre == MSG.OK and COL.lagonClair or COL.craie70)
    panneau.msg = { texte = texte, couleur = couleur, fin = RealTime() + 2.6 }
    return true
end

function I.Rafraichir()
    if not IsValid(panneau) then return end
    if math.max(E.n, E.cap) ~= G.n then mesurer() end
    surface.SetFont("KvnInv_T17")
    G.totalW = surface.GetTextSize(E.total)
    local p = panneau.pop
    if p and p.genre == "objet" then
        local c = E.cases[p.i]
        if not c then panneau.pop = nil elseif c ~= p.c then panneau:OuvrirMenu(p.i) end
    elseif p and p.genre == "ranger" and E.cases[p.i] then
        panneau.pop = nil
    end
end

function I.Relayout()
    rtFlou = nil
    if not IsValid(panneau) then return end
    I.Fermer()
end


function I.PanneauActif()
    return panneau
end
I.Geometrie = G




I.Dessin = {
    D = D, P = P, boite = boite, dans = dans, couper = couper, icone = dessinerIcone, decor = decor, logo = logo,
    flouAllumer = function(nom)
        flouPret = false
        if not cfg.FlouFond then return end
        if not rtFlou then preparerFlou() end
        hook.Add("RenderScreenspaceEffects", nom, flouter)
    end,
}

