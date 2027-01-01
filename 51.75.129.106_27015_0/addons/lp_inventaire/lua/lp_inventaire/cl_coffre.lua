-- oink.industries
-- lua source: addons/lp_inventaire/lua/lp_inventaire/cl_coffre.lua
--[[-------------------------------------------------------------------------
    lp_inventaire : fenêtre du coffre de la banque (client) — 1.6.0
    En haut : le coffre (20 cases affichées ; celles du statut VIP / VIP+ verrouillées sont marquées).
    Au milieu : le sac à dos. En bas : ce que l'on porte en main (bouton « Déposer »).
    Clic sur une case du coffre : la reprendre dans le sac. Clic sur une case du sac : la déposer au coffre.
    Le serveur décide de tout ; la fenêtre se ferme si on s'éloigne du casier.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local cfg = LPInv.Config
local OPC = LPInv.OPC
local Inv = LPInv.C
local HC = H.Config
local C = HC.Couleurs
local S = H.S
local floor, max, min = math.floor, math.max, math.min
local AMBRE = C.Faim
local OR = { 198, 163, 94 }

LPInv.CoffreC = LPInv.CoffreC or nil

local P, L = {}, {}
local function polices()
    P.Num    = H.Police("InvNum", 700, 10)
    P.Qte    = H.Police("InvQte", 800, 11)
    P.Aide   = H.Police("InvAide", 600, 12)
    P.Titre  = H.Police("InvTitre", 800, 15)
    P.Sous   = H.Police("InvSous", 600, 11)
    P.Bouton = H.Police("InvBouton", 700, 13)
    P.Badge  = H.Police("InvBadge", 800, 9)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()

local function icone(...) return LPInv.Icone(...) end
local function iconeObjet(it) local d = LPInv.Def(it) return d and d.icone or "boite" end

---------------------------------------------------------------- réseau
local function action(op, a)
    net.Start("LPInv.CoffreAction")
        net.WriteUInt(op, 3)
        if op == OPC.DEPOSER then net.WriteUInt(a, 3)
        elseif op == OPC.RETIRER then net.WriteUInt(a, 5)
        elseif op == OPC.DEPOSER_MAIN then net.WriteString(a) end
    net.SendToServer()
end

local fenetre
local function fermer(envoyer)
    if IsValid(fenetre) then fenetre:Remove() end
    fenetre = nil
    LPInv.CoffreC = nil
    if envoyer then action(OPC.FERMER) end
end
LPInv.FermerCoffre = fermer

---------------------------------------------------------------- une case
local function dessinerCase(it, x, y, t, survol, verrou, badge, a, panneau)
    a = (a or 255) * (verrou and 0.55 or 1)
    H.BoiteBord(x, y, t, t, S(10), survol and C.Survol or C.Fond, survol and AMBRE or C.Bord, a)
    if verrou and not it then
        icone("cadenas", x + t / 2, y + t / 2 - S(4), S(13), C.TexteDoux, a)
        if badge then H.Texte(badge, P.Badge, x + t / 2, y + t / 2 + S(8), OR, a, 1) end
        return
    end
    if not it then return end
    local def = LPInv.Def(it)
    local kev, kmax = LPInv.KevlarObjet(it)
    local ci = def and def.couleur and { 90 + def.couleur[1] * 0.65, 90 + def.couleur[2] * 0.65, 90 + def.couleur[3] * 0.65 } or C.Texte
    -- 1.9.0 : aperçu 3D du modèle (gilets : icône à leur couleur)
    local m3d = not (def and def.couleur) and LPInv.Apercu3D
        and LPInv.Apercu3D(it, x + S(4), y + S(4), t - S(8), t - S(8) - (kev and S(5) or 0), a, panneau)
    if not m3d then icone(iconeObjet(it), x + t / 2, y + t / 2 - (kev and S(3) or 0), S(19), ci, a) end
    if kev then
        local bw = t - S(16)
        H.Boite(x + S(8), y + t - S(8), bw, S(3), S(1), C.Champ, a)
        H.Boite(x + S(8), y + t - S(8), max(S(2), bw * kev / kmax), S(3), S(1), C.Texte, a)
    end
    if it.n > 1 then H.Texte(tostring(it.n), P.Qte, x + t - S(5), y + t - S(3) - L.Qte, C.Texte, a, 2) end
    if verrou then icone("cadenas", x + t - S(9), y + S(9), S(9), C.TexteDoux, a) end
    if LPInv.EstIllegal(it) then H.Boite(x + S(8), y + t - S(3), t - S(16), S(2), S(1), C.Rouge, a) end
end

local function decrire(it)
    local s = LPInv.NomObjet(it) .. (it.n > 1 and (" ×" .. it.n) or "")
    if it.o == "arme" and it.d and it.d.serie then s = s .. " · n° " .. it.d.serie end
    if it.o == "entite" and it.d and it.d.serie then s = s .. " · " .. it.d.serie end    -- 1.7.3
    local kev, kmax = LPInv.KevlarObjet(it)
    if kev then s = s .. " · kevlar " .. kev .. " / " .. kmax end
    return s
end

local function nomArme(w)
    local n = w:GetPrintName()
    if string.sub(n, 1, 1) == "#" then n = language.GetPhrase(string.sub(n, 2)) end
    return n
end

-- armes / objets portés que l'on peut déposer (pas les armes de service)
local function deposables()
    local ply = LocalPlayer()
    local l = {}
    for _, w in ipairs(ply:GetWeapons()) do
        local id, service = LPInv.RangeableSac(ply, w:GetClass())
        if id and not (service and not cfg.Coffre.ArmesDeService) then l[#l + 1] = w end
    end
    table.sort(l, function(a, b) return a:GetClass() < b:GetClass() end)
    return l
end

---------------------------------------------------------------- fenêtre
local function ouvrir()
    local d = LPInv.CoffreC
    if not d then return fermer(false) end
    local reouvrir = IsValid(fenetre)
    if reouvrir then fenetre:Remove() end
    local pad, t, gap = S(18), S(52), S(8)
    local COLS = 5
    local nC = LPInv.MAX_COFFRE
    local lignesC = math.ceil(nC / COLS)
    local nS = Inv.visibles
    local armes = deposables()
    local W = pad * 2 + COLS * t + (COLS - 1) * gap
    local puceH = S(34)
    local yCoffre = S(52)
    local yAideC = yCoffre + lignesC * (t + gap) - gap + S(10)
    local ySac = yAideC + L.Aide + S(26)
    local ySacCases = ySac + L.Sous + S(8)
    local yMain = ySacCases + t + S(20)
    local yPuces = yMain + L.Sous + S(8)
    local Ht = yPuces + max(1, #armes) * (puceH + S(6)) + S(6) + S(36) + pad

    local f = vgui.Create("EditablePanel")
    fenetre = f
    f:SetSize(W, Ht)
    f:Center()
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    f.t0 = reouvrir and 0 or RealTime()
    local xS = floor(W / 2 - (nS * t + (nS - 1) * gap) / 2)

    local function caseCoffre(mx, my)
        for k = 1, nC do
            local x = pad + ((k - 1) % COLS) * (t + gap)
            local y = yCoffre + floor((k - 1) / COLS) * (t + gap)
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
        local dd = LPInv.CoffreC
        if not dd then return end
        H.BoiteBord(0, 0, w, h, S(14), C.Fond, C.Bord, a)
        icone("cadenas", pad + S(8), S(26), S(16), OR, a)
        H.Texte(cfg.Coffre.Nom or "Coffre", P.Titre, pad + S(24), S(26) - L.Titre / 2, C.Texte, a)
        local occ = 0
        for _ in pairs(dd.cases) do occ = occ + 1 end
        H.Texte(occ .. " / " .. dd.ouvertes, P.Sous, w - pad, S(26) - L.Sous / 2, C.TexteGris, a, 2)
        local mx, my = self:CursorPos()
        local sc, ss = caseCoffre(mx, my), caseSac(mx, my)
        for k = 1, nC do
            local x = pad + ((k - 1) % COLS) * (t + gap)
            local y = yCoffre + floor((k - 1) / COLS) * (t + gap)
            local it = dd.cases[k]
            local verrou = k > dd.ouvertes
            dessinerCase(it, x, y, t, sc == k and it ~= nil, verrou, verrou and LPInv.StatutCaseCoffre(k), a, self)
        end
        local aideC = "Clic sur une case du coffre : la reprendre dans ton sac"
        local itC = sc and dd.cases[sc]
        if itC then aideC = decrire(itC) .. " · clic : reprendre"
        elseif sc and sc > dd.ouvertes then aideC = "Case " .. (LPInv.StatutCaseCoffre(sc) or "VIP") .. " · " .. cfg.Coffre.Cases .. " cases, "
            .. cfg.Coffre.CasesVIP .. " VIP, " .. cfg.Coffre.CasesVIPPlus .. " VIP+" end
        H.Texte(H.Couper(aideC, P.Aide, w - pad * 2), P.Aide, w / 2, yAideC, itC and C.Texte or C.TexteDoux, a, 1)

        H.Rect(pad, ySac - S(12), w - pad * 2, 1, C.Separateur)
        H.Texte("SAC À DOS · clic : déposer au coffre", P.Sous, pad, ySac, C.TexteDoux, a)
        for k = 1, nS do
            local it = Inv.cases[k]
            dessinerCase(it, xS + (k - 1) * (t + gap), ySacCases, t, ss == k and it ~= nil, k > Inv.ouvertes, nil, a, self)
        end
        local itS = ss and Inv.cases[ss]
        if itS then H.Texte(H.Couper(decrire(itS), P.Aide, w - pad * 2), P.Aide, w / 2, ySacCases + t + S(4), C.Texte, a, 1) end

        H.Texte("EN MAIN", P.Sous, pad, yMain, C.TexteDoux, a)
        if #armes == 0 then H.Texte("Rien à déposer (armes du métier et équipement restent sur toi).", P.Aide, pad, yPuces + S(8), C.TexteDoux, a) end
    end
    f.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        local mx, my = self:CursorPos()
        local dd = LPInv.CoffreC
        if not dd then return end
        local k = caseCoffre(mx, my)
        if k and dd.cases[k] then surface.PlaySound("ui/buttonclickrelease.wav") return action(OPC.RETIRER, k) end
        local s = caseSac(mx, my)
        if s and Inv.cases[s] then surface.PlaySound("ui/buttonclickrelease.wav") return action(OPC.DEPOSER, s) end
    end
    for i, w in ipairs(armes) do
        local b = vgui.Create("DButton", f)
        b:SetText("")
        b:SetPos(pad, yPuces + (i - 1) * (puceH + S(6)))
        b:SetSize(W - pad * 2, puceH)
        local classe, nom = w:GetClass(), nomArme(w)
        local id = LPInv.RangeableSac(LocalPlayer(), classe)
        local ico = id == "arme" and "cible" or (LPInv.Objets[id] and LPInv.Objets[id].icone or "boite")
        b.Paint = function(self, bw, bh)
            H.Boite(0, 0, bw, bh, S(9), self:IsHovered() and C.Actif or C.Champ)
            icone(ico, S(18), bh / 2, S(14), C.Texte)
            H.Texte(H.Couper(nom, P.Bouton, bw - S(110)), P.Bouton, S(34), (bh - L.Bouton) / 2, C.Texte)
            H.Texte("Déposer", P.Aide, bw - S(12), (bh - L.Aide) / 2, self:IsHovered() and AMBRE or C.TexteGris, 255, 2)
        end
        b.DoClick = function() if IsValid(w) then action(OPC.DEPOSER_MAIN, classe) end end
    end
    local fb = vgui.Create("DButton", f)
    fb:SetText("")
    fb:SetSize(W - pad * 2, S(34))
    fb:SetPos(pad, Ht - pad - S(34))
    fb.Paint = function(self, bw, bh)
        H.Boite(0, 0, bw, bh, bh / 2, self:IsHovered() and C.ActifBord or C.Champ)
        H.Texte("Fermer", P.Bouton, bw / 2, (bh - L.Bouton) / 2, C.Texte, 255, 1)
    end
    fb.DoClick = function() fermer(true) end
    f.LPArmes = #armes
    f.LPSac = nS
    f.Think = function(self)
        local ply = LocalPlayer()
        local dd = LPInv.CoffreC
        local e = dd and Entity(dd.ent)
        if gui.IsGameUIVisible() then gui.HideGameUI() return fermer(true) end
        if not dd or not IsValid(e) or not ply:Alive() or ply:InVehicle()
            or ply:GetPos():DistToSqr(e:GetPos()) > ((cfg.Coffre.Distance or 140) + 20) ^ 2 then return fermer(true) end
        -- armes portées ou taille du sac changées : on refait la fenêtre
        if #deposables() ~= self.LPArmes or Inv.visibles ~= self.LPSac then ouvrir() end
    end
end

LPInv.AfficherCoffre = ouvrir

net.Receive("LPInv.Coffre", function()
    if not net.ReadBool() then return fermer(false) end
    local d = { ent = net.ReadUInt(16), visibles = net.ReadUInt(5), ouvertes = net.ReadUInt(5), cases = {} }
    for k = 1, d.visibles do
        if net.ReadBool() then
            local it = { o = net.ReadString(), n = net.ReadUInt(16) }
            local c, serie, kevlar = net.ReadString(), net.ReadString(), net.ReadUInt(8)
            if c ~= "" then it.c = c end
            if serie ~= "" then it.d = { serie = serie } end
            if LPInv.GiletParObjet and LPInv.GiletParObjet[it.o] then it.d = { k = kevlar } end
            d.cases[k] = it
        end
    end
    LPInv.CoffreC = d
    if not IsValid(fenetre) then ouvrir() end
end)

hook.Add("LPHud_Echelle", "LPInv.Coffre", function() polices() if IsValid(fenetre) then ouvrir() end end)

