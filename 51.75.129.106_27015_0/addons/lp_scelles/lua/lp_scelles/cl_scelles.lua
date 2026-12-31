-- oink.industries
-- lua source: addons/lp_scelles/lua/lp_scelles/cl_scelles.lua
--[[-------------------------------------------------------------------------
    lp_scelles : fenêtre du coffre des scellés (client)
    En haut : les saisies (grille ; survol : objet, qui l'a déposée, quand).
      Police judiciaire : clic gauche = reprendre dans le sac ; clic droit deux fois = détruire.
      Autres agents : consultation seulement.
    Au milieu : le sac à dos (clic = déposer). En bas : ce que l'on tient en main (« Déposer »).
    À droite : les derniers mouvements du registre.
    Le serveur décide de tout ; la fenêtre se ferme si l'on s'éloigne du coffre.
---------------------------------------------------------------------------]]
local H = LPHud
if not (H and LPInv and LPInv.C) then return end
local S = LPScelles
local cfg = S.Config
local OP = S.OP
local Inv = LPInv.C
local C = H.Config.Couleurs
local Sc = H.S
local floor, max = math.floor, math.max
local AMBRE = C.Faim
local BLEU = { 110, 160, 235 }

local P, L = {}, {}
local function polices()
    P.Qte    = H.Police("ScelQte", 800, 11)
    P.Aide   = H.Police("ScelAide", 600, 12)
    P.Titre  = H.Police("ScelTitre", 800, 15)
    P.Sous   = H.Police("ScelSous", 600, 11)
    P.Bouton = H.Police("ScelBouton", 700, 13)
    P.Reg    = H.Police("ScelReg", 600, 11)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()

local function icone(...) return LPInv.Icone(...) end

---------------------------------------------------------------- réseau
local function action(op, a)
    net.Start("LPScelles.Action")
        net.WriteUInt(op, 3)
        if op == OP.DEPOSER then net.WriteUInt(a, 3)
        elseif op == OP.DEPOSER_MAIN then net.WriteString(a)
        elseif op == OP.RETIRER or op == OP.DETRUIRE then net.WriteUInt(a, 7) end
    net.SendToServer()
end

local D          -- dernier état reçu
local fenetre
local function fermer(envoyer)
    if IsValid(fenetre) then fenetre:Remove() end
    fenetre, D = nil, nil
    if envoyer then action(OP.FERMER) end
end
S.Fermer = fermer

---------------------------------------------------------------- textes
local function decrire(it)
    local s = LPInv.NomObjet(it) .. (it.n > 1 and (" ×" .. it.n) or "")
    if it.d and it.d.serie then s = s .. (it.o == "arme" and " · n° " or " · ") .. it.d.serie end
    return s
end

local ACTIONS = { depot = "Dépôt", retrait = "Retrait", destruction = "Destruction" }

local function nomArme(w)
    local n = w:GetPrintName()
    if string.sub(n, 1, 1) == "#" then n = language.GetPhrase(string.sub(n, 2)) end
    return n
end

-- armes / objets tenus que l'on peut déposer (pas les armes de service)
local function deposables()
    local ply = LocalPlayer()
    local l = {}
    for _, w in ipairs(ply:GetWeapons()) do
        local id, service = LPInv.RangeableSac(ply, w:GetClass())
        if id and not (service and not cfg.ArmesDeService) then l[#l + 1] = w end
    end
    table.sort(l, function(a, b) return a:GetClass() < b:GetClass() end)
    return l
end

---------------------------------------------------------------- une case
local function dessinerCase(it, x, y, t, survol, a, panneau, marque)
    H.BoiteBord(x, y, t, t, Sc(9), survol and C.Survol or C.Fond, marque and C.Rouge or (survol and AMBRE or C.Bord), a)
    if not it then return end
    local m3d = LPInv.Apercu3D and LPInv.Apercu3D(it, x + Sc(4), y + Sc(4), t - Sc(8), t - Sc(8), a, panneau)
    if not m3d then
        local def = LPInv.Def(it)
        icone(def and def.icone or "boite", x + t / 2, y + t / 2, Sc(17), C.Texte, a)
    end
    if it.n > 1 then H.Texte(tostring(it.n), P.Qte, x + t - Sc(4), y + t - Sc(3) - L.Qte, C.Texte, a, 2) end
    if LPInv.EstIllegal(it) then H.Boite(x + Sc(7), y + t - Sc(3), t - Sc(14), Sc(2), Sc(1), C.Rouge, a) end
end

---------------------------------------------------------------- fenêtre
local function ouvrir()
    if not D then return fermer(false) end
    local reouvrir = IsValid(fenetre)
    local t0 = reouvrir and fenetre.t0 or RealTime()
    if reouvrir then fenetre:Remove() end
    local pad, t, gap = Sc(18), Sc(46), Sc(6)
    local COLS = 10
    local nC = D.total
    local lignesC = math.ceil(nC / COLS)
    local nS = Inv.visibles
    local armes = deposables()
    local wGrille = COLS * t + (COLS - 1) * gap
    local wReg = Sc(250)
    local W = pad * 3 + wGrille + wReg
    local puceH = Sc(32)
    local yGrille = Sc(56)
    local yAide = yGrille + lignesC * (t + gap) - gap + Sc(8)
    local ySac = yAide + L.Aide * 2 + Sc(22)
    local ySacCases = ySac + L.Sous + Sc(8)
    local yMain = ySacCases + t + Sc(18)
    local yPuces = yMain + L.Sous + Sc(8)
    local Ht = yPuces + max(1, #armes) * (puceH + Sc(5)) + Sc(6) + Sc(34) + pad
    local xReg = pad * 2 + wGrille

    local f = vgui.Create("EditablePanel")
    fenetre = f
    f:SetSize(W, Ht)
    f:Center()
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    f.t0 = t0
    local xS = pad + floor(wGrille / 2 - (nS * t + (nS - 1) * gap) / 2)
    local confirme = nil   -- { k, jusqu } : destruction demandée une fois

    local function caseScelles(mx, my)
        for k = 1, nC do
            local x = pad + ((k - 1) % COLS) * (t + gap)
            local y = yGrille + floor((k - 1) / COLS) * (t + gap)
            if mx >= x and mx <= x + t and my >= y and my <= y + t then return k end
        end
    end
    local function caseSac(mx, my)
        if my < ySacCases or my > ySacCases + t then return nil end
        for k = 1, nS do
            local x = xS + (k - 1) * (t + gap)
            if mx >= x and mx <= x + t then return k end
        end
    end

    f.Paint = function(self, w, h)
        local a = 255 * math.Clamp((RealTime() - self.t0) / 0.15, 0, 1)
        local dd = D
        if not dd then return end
        H.BoiteBord(0, 0, w, h, Sc(14), C.Fond, C.Bord, a)
        icone("cadenas", pad + Sc(8), Sc(24), Sc(16), BLEU, a)
        H.Texte(cfg.Nom or "Scellés", P.Titre, pad + Sc(24), Sc(24) - L.Titre / 2, C.Texte, a)
        H.Texte(dd.pj and "Police judiciaire · retrait et destruction autorisés" or "Dépôt seulement · retrait réservé à la Police judiciaire",
            P.Sous, pad + Sc(24), Sc(24) + L.Titre / 2 + Sc(2), dd.pj and BLEU or C.TexteDoux, a)
        H.Texte(dd.n .. " / " .. nC, P.Sous, pad + wGrille, Sc(24) - L.Sous / 2, C.TexteGris, a, 2)

        local mx, my = self:CursorPos()
        local sc, ss = caseScelles(mx, my), caseSac(mx, my)
        if confirme and RealTime() > confirme.jusqu then confirme = nil end
        for k = 1, nC do
            local x = pad + ((k - 1) % COLS) * (t + gap)
            local y = yGrille + floor((k - 1) / COLS) * (t + gap)
            local c = dd.cases[k]
            dessinerCase(c and c.it, x, y, t, sc == k and c ~= nil, a, self, confirme and confirme.k == k)
        end
        -- aide sous la grille (2 lignes)
        local c = sc and dd.cases[sc]
        local l1, l2, coul = "Survole une saisie pour voir qui l'a déposée.", "", C.TexteDoux
        if c then
            l1, coul = decrire(c.it), C.Texte
            l2 = "Déposé par " .. c.par .. " le " .. os.date("%d/%m à %H:%M", c.q)
            if dd.pj then
                l2 = l2 .. (confirme and confirme.k == sc and " · clic droit encore : DÉTRUIRE" or " · clic : reprendre · clic droit : détruire")
            end
        end
        H.Texte(H.Couper(l1, P.Aide, wGrille), P.Aide, pad + wGrille / 2, yAide, coul, a, 1)
        if l2 ~= "" then H.Texte(H.Couper(l2, P.Aide, wGrille), P.Aide, pad + wGrille / 2, yAide + L.Aide + Sc(2),
            confirme and confirme.k == sc and C.Rouge or C.TexteGris, a, 1) end

        H.Rect(pad, ySac - Sc(12), wGrille, 1, C.Separateur)
        H.Texte("SAC À DOS · clic : déposer aux scellés", P.Sous, pad, ySac, C.TexteDoux, a)
        for k = 1, nS do
            local it = Inv.cases[k]
            dessinerCase(it, xS + (k - 1) * (t + gap), ySacCases, t, ss == k and it ~= nil, a * (k > Inv.ouvertes and 0.55 or 1), self)
        end
        local itS = ss and Inv.cases[ss]
        if itS then H.Texte(H.Couper(decrire(itS), P.Aide, wGrille), P.Aide, pad + wGrille / 2, ySacCases + t + Sc(3), C.Texte, a, 1) end

        H.Texte("EN MAIN", P.Sous, pad, yMain, C.TexteDoux, a)
        if #armes == 0 then H.Texte("Rien à déposer (armes de service et équipement restent sur toi).", P.Aide, pad, yPuces + Sc(8), C.TexteDoux, a) end

        -- registre
        H.Boite(xReg, yGrille, wReg, h - yGrille - pad, Sc(10), C.Champ, a)
        H.Texte("REGISTRE", P.Sous, xReg + Sc(12), yGrille + Sc(10), C.TexteDoux, a)
        local y = yGrille + Sc(10) + L.Sous + Sc(10)
        if #dd.registre == 0 then H.Texte("Aucun mouvement.", P.Reg, xReg + Sc(12), y, C.TexteDoux, a) end
        for _, r in ipairs(dd.registre) do
            if y + L.Reg * 3 > h - pad then break end
            local col = r.a == "destruction" and C.Rouge or (r.a == "retrait" and BLEU or AMBRE)
            H.Texte((ACTIONS[r.a] or r.a) .. " · " .. os.date("%d/%m %H:%M", r.q), P.Reg, xReg + Sc(12), y, col, a)
            H.Texte(H.Couper(r.objet, P.Reg, wReg - Sc(24)), P.Reg, xReg + Sc(12), y + L.Reg + Sc(1), C.Texte, a)
            H.Texte(H.Couper(r.par, P.Reg, wReg - Sc(24)), P.Reg, xReg + Sc(12), y + (L.Reg + Sc(1)) * 2, C.TexteGris, a)
            y = y + (L.Reg + Sc(1)) * 3 + Sc(9)
        end
    end
    f.OnMousePressed = function(self, code)
        local mx, my = self:CursorPos()
        local dd = D
        if not dd then return end
        local k = caseScelles(mx, my)
        if k and dd.cases[k] then
            if not dd.pj then return end
            if code == MOUSE_LEFT then
                surface.PlaySound("ui/buttonclickrelease.wav")
                return action(OP.RETIRER, k)
            elseif code == MOUSE_RIGHT then
                if confirme and confirme.k == k then
                    confirme = nil
                    return action(OP.DETRUIRE, k)
                end
                confirme = { k = k, jusqu = RealTime() + 3 }
                surface.PlaySound("buttons/button16.wav")
            end
            return
        end
        if code ~= MOUSE_LEFT then return end
        local s = caseSac(mx, my)
        if s and Inv.cases[s] then surface.PlaySound("ui/buttonclickrelease.wav") return action(OP.DEPOSER, s) end
    end
    for i, w in ipairs(armes) do
        local b = vgui.Create("DButton", f)
        b:SetText("")
        b:SetPos(pad, yPuces + (i - 1) * (puceH + Sc(5)))
        b:SetSize(wGrille, puceH)
        local classe, nom = w:GetClass(), nomArme(w)
        local id = LPInv.RangeableSac(LocalPlayer(), classe)
        local ico = id == "arme" and "cible" or (LPInv.Objets[id] and LPInv.Objets[id].icone or "boite")
        b.Paint = function(self, bw, bh)
            H.Boite(0, 0, bw, bh, Sc(9), self:IsHovered() and C.Actif or C.Champ)
            icone(ico, Sc(18), bh / 2, Sc(14), C.Texte)
            H.Texte(H.Couper(nom, P.Bouton, bw - Sc(140)), P.Bouton, Sc(34), (bh - L.Bouton) / 2, C.Texte)
            H.Texte("Déposer aux scellés", P.Aide, bw - Sc(12), (bh - L.Aide) / 2, self:IsHovered() and AMBRE or C.TexteGris, 255, 2)
        end
        b.DoClick = function() if IsValid(w) then action(OP.DEPOSER_MAIN, classe) end end
    end
    local fb = vgui.Create("DButton", f)
    fb:SetText("")
    fb:SetSize(wGrille, Sc(34))
    fb:SetPos(pad, Ht - pad - Sc(34))
    fb.Paint = function(self, bw, bh)
        H.Boite(0, 0, bw, bh, bh / 2, self:IsHovered() and C.ActifBord or C.Champ)
        H.Texte("Fermer", P.Bouton, bw / 2, (bh - L.Bouton) / 2, C.Texte, 255, 1)
    end
    fb.DoClick = function() fermer(true) end
    f.LPArmes = #armes
    f.LPSac = nS
    f.Think = function(self)
        local ply = LocalPlayer()
        local e = D and Entity(D.ent)
        if gui.IsGameUIVisible() then gui.HideGameUI() return fermer(true) end
        if not D or not IsValid(e) or not ply:Alive() or ply:InVehicle()
            or ply:GetPos():DistToSqr(e:GetPos()) > ((cfg.Distance or 120) + 20) ^ 2 then return fermer(true) end
        if #deposables() ~= self.LPArmes or Inv.visibles ~= self.LPSac then ouvrir() end
    end
end

net.Receive("LPScelles.Etat", function()
    if not net.ReadBool() then return fermer(false) end
    local d = { ent = net.ReadUInt(16), pj = net.ReadBool(), total = net.ReadUInt(7), cases = {}, registre = {} }
    d.n = net.ReadUInt(7)
    for _ = 1, d.n do
        local k = net.ReadUInt(7)
        local it = { o = net.ReadString(), n = net.ReadUInt(16) }
        local c, serie = net.ReadString(), net.ReadString()
        if c ~= "" then it.c = c end
        if serie ~= "" then it.d = { serie = serie } end
        d.cases[k] = { it = it, par = net.ReadString(), q = net.ReadUInt(32) }
    end
    for i = 1, net.ReadUInt(4) do
        d.registre[i] = { q = net.ReadUInt(32), a = net.ReadString(), par = net.ReadString(), objet = net.ReadString() }
    end
    local nouveau = not IsValid(fenetre)
    D = d
    if nouveau then ouvrir() end   -- sinon : Paint lit D à chaque image (mises à jour en direct)
end)

hook.Add("LPHud_Echelle", "LPScelles", function() polices() if IsValid(fenetre) then ouvrir() end end)

