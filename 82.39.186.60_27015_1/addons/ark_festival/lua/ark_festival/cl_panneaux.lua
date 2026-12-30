-- oink.industries
-- lua source: addons/ark_festival/lua/ark_festival/cl_panneaux.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────


-- Les trois écrans du festival : la carte d'entrée (visiteur), le stand (gérant), la soirée (MJ).
--
-- Une seule fenêtre à la fois, en verre fumé. L'or agit, le cyan glacé informe. Le serveur envoie
-- ce qu'elle montre et la met à jour tant qu'elle reste ouverte ; elle ne décide de rien.

if not CLIENT then return end

local F = ARK_FESTIVAL
local A = F.ACT
local S, COL = F.S, F.COL

local fenetre = nil
local fermeeA = 0                    -- une mise à jour partie avant la fermeture ne rouvre rien

function F.FermerFenetre()
    if IsValid(fenetre) then fenetre:Remove() end
    fenetre = nil
end

-- ── Briques ─────────────────────────────────────────────────────────────────

--- Le verre fumé : flou du jeu, teinte bleu nuit, filet de glace.
function F.Verre(x, y, w, h, k, r)
    local UI = ARK_UI
    r = r or S(14)
    UI.Shadow(r, x, y, w, h, UI.C(COL.NOIR, 110 * k), S(24), S(34))
    UI.Blur(x, y, w, h, nil, r, r, r, r)
    UI.Draw(r, x, y, w, h, UI.C(COL.NUIT, 172 * k))
    UI.Out(r, x, y, w, h, UI.C(COL.GLACE, 46 * k), 1)
end

local function Carte(x, y, w, h, actif, survol)
    local UI = ARK_UI
    UI.Draw(S(10), x, y, w, h, actif and UI.C(COL.OR, 24) or UI.C(COL.GLACE, 11 + 11 * (survol or 0)))
    UI.Out(S(10), x, y, w, h, actif and UI.C(COL.OR, 220) or UI.C(COL.GLACE, 24 + 34 * (survol or 0)), 1)
end

--- o = { w, h, sur, titre, ferme, bas } ; rend la fenêtre, contenu à poser en (fenetre.px, fenetre.py)
local function Fenetre(o)
    local UI = ARK_UI
    if not UI then return nil end
    F.FermerFenetre()
    local f = vgui.Create("DPanel")
    f.Accent = UI.GOLD
    f:SetSize(ScrW(), ScrH())
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    f.Born = SysTime()
    f.sur, f.titre = o.sur, o.titre
    f.W, f.H = o.w, o.h
    f.px, f.py = math.floor((ScrW() - o.w) / 2), math.floor((ScrH() - o.h) / 2 + (o.bas or 0))
    f.Paint = function(self, w, h)
        local k = UI.EaseOut(math.Clamp((SysTime() - self.Born) / 0.22, 0, 1))
        surface.SetDrawColor(5, 7, 11, 70 * k)
        surface.DrawRect(0, 0, w, h)
        F.Verre(self.px, self.py, self.W, self.H, k)
        local x, y = self.px + S(26), self.py + S(22)
        F.Texte(self.sur, "ARK_Fest_Sur", x, y, COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 255 * k)
        F.Texte(self.titre, "ARK_Fest_Titre", x, y + S(17), COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 255 * k)
        if self.Corps then self:Corps(k) end
    end
    function f:Fermer()
        if o.ferme then o.ferme() end
        fermeeA = SysTime()
        F.FermerFenetre()
    end
    -- un clic à côté ferme, comme Échap
    f.OnMousePressed = function(self)
        local mx, my = self:CursorPos()
        if mx < self.px or mx > self.px + self.W or my < self.py or my > self.py + self.H then self:Fermer() end
    end
    UI.PrendreEchap(f, f.Fermer)
    fenetre = f
    return f
end

--- style : "or" (l'action), "verre" (le reste), "rouge" (fermer, renvoyer)
local function Bouton(parent, x, y, w, h, texte, style, fn)
    local UI = ARK_UI
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetPos(x, y)
    b:SetSize(w, h)
    b.Texte, b.Style, b.Hover, b.Actif, b.Pause = texte, style or "verre", 0, true, 0
    b.Paint = function(self, bw, bh)
        local actif = self.Actif and self.Pause <= SysTime()
        self.Hover = UI.Approach(self.Hover, (self:IsHovered() and actif) and 1 or 0, FrameTime(), 14)
        local col = COL.TEXTE
        if self.Style == "or" and actif then
            UI.Draw(S(9), 0, 0, bw, bh, UI.Mix(COL.OR, COL.BLANC, self.Hover * 0.16))
            col = COL.NOIR
        elseif self.Style == "rouge" then
            UI.Draw(S(9), 0, 0, bw, bh, UI.C(COL.ROUGE, 26 + 50 * self.Hover))
            UI.Out(S(9), 0, 0, bw, bh, UI.C(COL.ROUGE, 150), 1)
        else
            UI.Draw(S(9), 0, 0, bw, bh, UI.C(COL.GLACE, 14 + 16 * self.Hover))
            UI.Out(S(9), 0, 0, bw, bh, UI.C(COL.GLACE, 34 + 40 * self.Hover), 1)
        end
        local t = isfunction(self.Texte) and self.Texte() or self.Texte
        local police = self.Police or "ARK_Fest_CorpsB"
        if col == COL.NOIR then draw.SimpleText(t, police, bw / 2, bh / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else F.Texte(t, police, bw / 2, bh / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, actif and 255 or 90) end
    end
    b.DoClick = function(self)
        if not self.Actif or self.Pause > SysTime() then return end
        surface.PlaySound("ui/buttonclickrelease.wav")
        fn(self)
    end
    return b
end
F.Bouton, F.Fenetre, F.CarteVerre = Bouton, Fenetre, Carte

--- Un clic qui ouvre ou ferme : le bouton se tait une seconde, le temps que le serveur réponde.
local PAUSE = 1

--- Une valeur qu'on monte et descend ; un clic sur le nombre ouvre la saisie.
local function Pas(parent, x, y, w, h, titre, o)
    local c = vgui.Create("DPanel", parent)
    c:SetPos(x, y)
    c:SetSize(w, h)
    c.Paint = function(self, cw, ch)
        Carte(0, 0, cw, ch)
        F.Texte(titre, "ARK_Fest_Sur", S(14), S(11), COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    local bh = S(32)
    local by = h - bh - S(12)
    local function Poser(v) v = math.Clamp(math.floor(v), o.min, o.max) if v ~= o.lire() then o.poser(v) end end
    Bouton(c, S(10), by, S(30), bh, "−", "verre", function() Poser(o.lire() - o.pas) end)
    Bouton(c, w - S(40), by, S(30), bh, "+", "verre", function() Poser(o.lire() + o.pas) end)
    local m = vgui.Create("DButton", c)
    m:SetText("")
    m:SetPos(S(42), by)
    m:SetSize(w - S(84), bh)
    m.Paint = function(self, mw, mh)
        F.Texte(o.texte and o.texte() or tostring(o.lire()), "ARK_Fest_Nombre", mw / 2, mh / 2,
            self:IsHovered() and COL.BLANC or COL.TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    m.DoClick = function()
        ARK_UI.Prompt({ title = titre, text = o.aide or "", default = tostring(o.lire()), numeric = true,
            onConfirm = function(v) Poser(tonumber(v) or o.lire()) end })
    end
    return c
end

--- Raccourcit un nom trop long, accents compris.
local function Tenir(txt, police, large)
    surface.SetFont(police)
    if surface.GetTextSize(txt) <= large then return txt end
    for i = (utf8.len(txt) or 1) - 1, 1, -1 do
        local c = utf8.sub(txt, 1, i) .. "…"
        if surface.GetTextSize(c) <= large then return c end
    end
    return txt
end

--- Une liste de noms qui défile ; `boutons` = { { texte, style, largeur, fn(joueur) }, ... }
local function Noms(parent, x, y, w, h, titre, vide, lire, boutons)
    local UI = ARK_UI
    local c = vgui.Create("DPanel", parent)
    c:SetPos(x, y)
    c:SetSize(w, h)
    c.Paint = function(self, cw, ch)
        Carte(0, 0, cw, ch)
        F.Texte(titre(), "ARK_Fest_Sur", S(14), S(11), COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if #lire() == 0 then F.Texte(vide, "ARK_Fest_Corps", S(14), S(34), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end
    end
    local sc = UI.Scroll(c)
    sc:Dock(NODOCK)
    sc:SetPos(S(8), S(32))
    sc:SetSize(w - S(16), h - S(40))
    function c:Refaire()
        sc:Clear()
        for i, p in ipairs(lire()) do
            local l = vgui.Create("DPanel", sc)
            l:SetPos(0, (i - 1) * S(38))
            l:SetSize(w - S(28), S(34))
            local nom = p.nom
            l.Paint = function(self, lw, lh)
                UI.Draw(S(7), 0, 0, lw, lh, UI.C(COL.GLACE, (self:IsHovered() or self:IsChildHovered()) and 20 or 8))
                F.Texte(nom, "ARK_Fest_Corps", S(10), lh / 2, COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            local bx = w - S(28) - S(4)
            for _, d in ipairs(boutons) do
                bx = bx - S(d[3])
                Bouton(l, bx, S(4), S(d[3]), S(26), d[1], d[2], function() d[4](p) end)
                bx = bx - S(5)
            end
            nom = Tenir(p.nom, "ARK_Fest_Corps", bx - S(14))
        end
    end
    c:Refaire()
    return c
end

local function LirePersonnes()
    local l = {}
    for i = 1, net.ReadUInt(6) do l[i] = { idx = net.ReadUInt(8), nom = net.ReadString() } end
    return l
end

-- ── 1. La carte d'entrée ────────────────────────────────────────────────────

net.Receive(F.NET.CARTE, function()
    local d = { rang = net.ReadUInt(4), prix = net.ReadUInt(13), nb = net.ReadUInt(6), max = net.ReadUInt(6),
                file = net.ReadUInt(6), tour = net.ReadBool() }
    local def = F.DEF[F.ORDRE[d.rang] or ""]
    if not def or not ARK_UI then return end
    local place = d.nb < d.max and (d.file == 0 or d.tour)
    local f = Fenetre({ w = S(400), h = S(206), bas = S(150), sur = "ENTRÉE", titre = def.nom })
    if not f then return end
    local prix = d.prix > 0 and (F.Ryos(d.prix) .. " ryos") or "Gratuit"
    local detail = d.nb .. " / " .. d.max .. " à l'intérieur"
    if d.file > 0 then detail = detail .. "  ·  " .. d.file .. " dans la file" end
    f.Corps = function(self, k)
        F.Texte(prix, "ARK_Fest_Nombre", self.px + self.W - S(26), self.py + S(38), COL.TEXTE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 255 * k)
        F.Texte(detail, "ARK_Fest_Corps", self.px + S(26), self.py + S(92), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 255 * k)
    end
    local bw = (f.W - S(52) - S(10))
    local oui = not place and "PRENDRE LA FILE" or d.prix > 0 and "PAYER ET ENTRER" or "ENTRER"
    Bouton(f, f.px + S(26), f.py + f.H - S(62), bw * 0.64, S(40), oui, "or", function()
        F.Agir(A.ENTRER, d.rang)
        F.FermerFenetre()
    end)
    Bouton(f, f.px + S(36) + bw * 0.64, f.py + f.H - S(62), bw * 0.36, S(40), "PLUS TARD", "verre", function() f:Fermer() end)
end)

-- ── 2. Le panneau du gérant ─────────────────────────────────────────────────

local G = nil                        -- ce que montre le panneau du gérant

local function Ferme() F.Agir(A.FERME) end

local function OuvrirGerant()
    local UI = ARK_UI
    local laby = G.id == "labyrinthe"
    local f = Fenetre({ w = S(780), h = S(500), sur = "TON STAND", titre = F.DEF[G.id].nom, ferme = Ferme })
    if not f then return end
    f.genre, f.rang = 1, G.rang
    local x, y, W = f.px + S(26), f.py + S(84), f.W - S(52)
    local n = laby and 4 or 3
    local g = S(10)
    local cw, ch = math.floor((W - g * (n - 1)) / n), S(92)

    -- l'entrée : toute la carte se clique
    local e = vgui.Create("DButton", f)
    e:SetText("")
    e:SetPos(x, y)
    e:SetSize(cw, ch)
    e.Hover, e.Pause = 0, 0
    e.Paint = function(self, w, h)
        self.Hover = UI.Approach(self.Hover, (self:IsHovered() and self.Pause <= SysTime()) and 1 or 0, FrameTime(), 14)
        Carte(0, 0, w, h, not G.ouvert, self.Hover)
        F.Texte("ENTRÉE", "ARK_Fest_Sur", S(14), S(11), COL.GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        F.Texte(G.ouvert and "Ouverte" or "Fermée", "ARK_Fest_CorpsB", w - S(14), S(8), G.ouvert and COL.GLACE or COL.MUET, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        local bx, by, bw, bh = S(12), h - S(44), w - S(24), S(32)
        if G.ouvert then
            UI.Draw(S(9), bx, by, bw, bh, UI.C(COL.GLACE, 14 + 16 * self.Hover))
            UI.Out(S(9), bx, by, bw, bh, UI.C(COL.GLACE, 40), 1)
            F.Texte("FERMER", "ARK_Fest_CorpsB", bx + bw / 2, by + bh / 2, COL.TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            UI.Draw(S(9), bx, by, bw, bh, UI.Mix(COL.OR, COL.BLANC, self.Hover * 0.16))
            draw.SimpleText("OUVRIR", "ARK_Fest_CorpsB", bx + bw / 2, by + bh / 2, COL.NOIR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    e.DoClick = function(self)
        if self.Pause > SysTime() then return end
        self.Pause = SysTime() + PAUSE
        surface.PlaySound("ui/buttonclickrelease.wav")
        local v = not G.ouvert
        G.ouvert = v                                   -- tout de suite à l'écran ; le serveur renvoie le vrai état
        F.Agir(A.OUVRIR, G.rang, function() net.WriteBool(v) end)
    end

    Pas(f, x + (cw + g), y, cw, ch, "PRIX D'ENTRÉE", { min = 0, max = F.PRIX_MAX, pas = 50,
        lire = function() return G.prix end, texte = function() return G.prix == 0 and "Gratuit" or F.Ryos(G.prix) end,
        aide = "De 0 à " .. F.Ryos(F.PRIX_MAX) .. " ryos",
        poser = function(v) G.prix = v F.Agir(A.PRIX, G.rang, function() net.WriteUInt(v, 13) end) end })
    Pas(f, x + (cw + g) * 2, y, cw, ch, "PLACES", { min = 1, max = G.plafond, pas = 1,
        lire = function() return G.max end, aide = "De 1 à " .. G.plafond,
        poser = function(v) G.max = v F.Agir(A.MAX, G.rang, function() net.WriteUInt(v, 6) end) end })
    if laby then
        Pas(f, x + (cw + g) * 3, y, cw, ch, "SORTIE AUTO", { min = F.DELAI[1], max = F.DELAI[2], pas = 1,
            lire = function() return G.delai end, texte = function() return G.delai .. " min" end,
            aide = "De " .. F.DELAI[1] .. " à " .. F.DELAI[2] .. " minutes",
            poser = function(v) G.delai = v F.Agir(A.DELAI, G.rang, function() net.WriteUInt(v, 6) end) end })
    end

    local ly = y + ch + S(12)
    local lh = f.py + f.H - S(54) - ly
    local lw = math.floor((W - g) / 2)
    f.L1 = Noms(f, x, ly, lw, lh, function() return "À L'INTÉRIEUR  " .. #G.dedans .. " / " .. G.max end, "Personne pour l'instant",
        function() return G.dedans end,
        { { "SORTIR", "verre", 72, function(p) F.Agir(A.SORTIR, G.rang, function() net.WriteUInt(p.idx, 8) end) end } })
    f.L2 = Noms(f, x + lw + g, ly, lw, lh, function() return "DANS LA FILE  " .. #G.file end, "Personne n'attend",
        function() return G.file end,
        { { "RETIRER", "verre", 78, function(p) F.Agir(A.SORTIR, G.rang, function() net.WriteUInt(p.idx, 8) end) end },
          { "ENTRER", "or", 74, function(p) F.Agir(A.PASSER, G.rang, function() net.WriteUInt(p.idx, 8) end) end } })
    f.Corps = function(self, k)
        local by = self.py + self.H - S(34)
        local t, col
        if G.anim then t, col = "Perso d'animation : ne touche rien", COL.GLACE
        elseif G.caisse then t, col = F.Ryos(G.recette) .. " ryos encaissés", G.recette > 0 and COL.TEXTE or COL.MUET
        else t, col = "Les entrées ne vont à personne", COL.MUET end
        F.Texte(t, "ARK_Fest_Petit", self.px + S(26), by, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 255 * k)
        if G.gerant ~= "" then F.Texte(G.gerant, "ARK_Fest_Petit", self.px + self.W - S(26), by, COL.MUET, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 255 * k) end
    end
end

-- ── 3. Le panneau du MJ ─────────────────────────────────────────────────────

local P = nil                        -- ce que montre le panneau du MJ
local OuvrirMJ

--- Choisir un joueur : la liste remplace le contenu de la fenêtre.
local function Choisir(titre, aucun, fn)
    local UI = ARK_UI
    local f = Fenetre({ w = S(460), h = S(560), sur = "CHOISIR", titre = titre, ferme = Ferme })
    if not f then return end
    f.genre = 3
    local x, y, W = f.px + S(26), f.py + S(84), f.W - S(52)
    local tous = {}
    for _, p in ipairs(player.GetAll()) do
        local nom = p:GetNWString("CharacterName", "")
        if nom == "" then nom = p:Nick() end
        tous[#tous + 1] = { idx = p:EntIndex(), nom = nom, cle = string.lower(nom .. " " .. p:Nick()), d = p:GetPos():DistToSqr(LocalPlayer():GetPos()) }
    end
    table.sort(tous, function(a, b) return a.d < b.d end)      -- les plus proches d'abord
    local champ = UI.Input(f, "Nom du personnage", { host = f, h = 38 })
    champ:SetFont("ARK_Fest_Corps")
    champ:SetPos(x, y)
    champ:SetWide(W)
    local sc = UI.Scroll(f)
    sc:Dock(NODOCK)
    sc:SetPos(x, y + S(48))
    sc:SetSize(W, f.H - S(84) - S(48) - S(70))
    local function Remplir()
        sc:Clear()
        local q, n = string.lower(string.Trim(champ:GetValue() or "")), 0
        for _, j in ipairs(tous) do
            if q == "" or string.find(j.cle, q, 1, true) then
                local b = Bouton(sc, 0, n * S(40), W - S(16), S(36), j.nom, "verre", function() fn(j.idx) OuvrirMJ() end)
                b:SetMouseInputEnabled(true)
                n = n + 1
            end
        end
    end
    champ.OnChange = Remplir
    Remplir()
    local by = f.py + f.H - S(56)
    if aucun then Bouton(f, x, by, (W - S(10)) / 2, S(36), aucun, "verre", function() fn(0) OuvrirMJ() end) end
    Bouton(f, aucun and x + (W + S(10)) / 2 or x, by, aucun and (W - S(10)) / 2 or W, S(36), "RETOUR", "verre", function() OuvrirMJ() end)
end

function OuvrirMJ()
    local UI = ARK_UI
    if not P then return end
    local lh, g = S(62), S(8)
    local n = #P.stands
    local corps = P.actif and (n * (lh + g)) or S(70)
    local f = Fenetre({ w = S(880), h = S(84) + corps + S(98), sur = "FESTIVAL D'HIVER", titre = "Les stands", ferme = Ferme })
    if not f then return end
    f.genre, f.nb = 2, n
    local x, y, W = f.px + S(26), f.py + S(84), f.W - S(52)

    if P.actif then
        local deux = {}
        local function Tout(oui)
            for _, b in ipairs(deux) do b.Pause = SysTime() + PAUSE end
            for _, st in ipairs(P.stands) do st.ouvert = oui end     -- tout de suite à l'écran
            F.Agir(A.TOUT, 0, function() net.WriteBool(oui) end)
        end
        deux[1] = Bouton(f, x + W - S(290), f.py + S(26), S(140), S(38), "TOUT OUVRIR", "or", function() Tout(true) end)
        deux[2] = Bouton(f, x + W - S(140), f.py + S(26), S(140), S(38), "TOUT FERMER", "verre", function() Tout(false) end)
    else
        f.Corps = function(self, k)
            F.Texte("Le festival est éteint : aucun stand n'est posé.", "ARK_Fest_Corps", self.px + S(26), self.py + S(96), COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 255 * k)
        end
    end

    for i = 1, n do
        local function L() return P.stands[i] or {} end
        -- toute la ligne ouvre le stand en détail
        local r = vgui.Create("DButton", f)
        r:SetText("")
        r:SetPos(x, y + (i - 1) * (lh + g))
        r:SetSize(W, lh)
        r.Hover = 0
        r.Paint = function(self, w, h)
            local st = L()
            self.Hover = UI.Approach(self.Hover, (self:IsHovered() or self:IsChildHovered()) and 1 or 0, FrameTime(), 14)
            Carte(0, 0, w, h, false, self.Hover)
            F.Texte(st.nom or "", "ARK_Fest_CorpsB", S(16), h / 2, COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            F.Texte(st.ouvert and "Ouvert" or "Fermé", "ARK_Fest_Corps", S(176), h / 2, st.ouvert and COL.GLACE or COL.MUET, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            F.Texte(st.places or "", "ARK_Fest_Corps", S(262), h / 2, COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            F.Texte(st.prixTxt or "", "ARK_Fest_Corps", S(352), h / 2, COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        r.DoClick = function() F.Agir(A.PANNEAU, L().rang) end
        Bouton(r, W - S(402), S(13), S(176), S(36), function() local t = L().gerant return t ~= "" and t or "Nommer un gérant" end, "verre", function()
            local rang = L().rang
            Choisir("Gérant : " .. L().nom, "AUCUN", function(idx) F.Agir(A.GERANT, rang, function() net.WriteUInt(idx, 8) end) end)
        end)
        -- un perso d'animation ne gagne pas de ryos : le choix « au gérant » n'a plus de sens
        local c = Bouton(r, W - S(218), S(13), S(108), S(36), function()
            if L().anim then return "Ne touche rien" end
            return L().caisse and "Au gérant" or "À personne"
        end, "verre", function()
            local v = not L().caisse
            F.Agir(A.RECETTE, L().rang, function() net.WriteBool(v) end)
        end)
        c.Think = function(self)
            local anim = L().anim == true
            self.Actif = not anim
            self.Police = anim and "ARK_Fest_PetitB" or nil
        end
        local o = Bouton(r, W - S(102), S(13), S(90), S(36), function() return L().ouvert and "FERMER" or "OUVRIR" end, "or", function(self)
            local st = L()
            local v = not st.ouvert
            st.ouvert = v                              -- tout de suite à l'écran
            self.Pause = SysTime() + PAUSE
            F.Agir(A.OUVRIR, st.rang, function() net.WriteBool(v) end)
        end)
        o.Think = function(self) self.Style = L().ouvert and "verre" or "or" end
    end

    local by = f.py + f.H - S(62)
    local bx = x
    local function Suite(txt, w, style, fn)
        local b = Bouton(f, bx, by, S(w), S(38), txt, style, fn)
        bx = bx + S(w) + S(10)
        return b
    end
    if F.Moi.staff then
        Suite(P.actif and "ÉTEINDRE" or "ALLUMER", 118, P.actif and "rouge" or "or", function()
            local v = not P.actif
            if v then F.Agir(A.ACTIF, 0, function() net.WriteBool(true) end) return end
            UI.Confirm({ title = "Éteindre le festival", text = "Les stands disparaissent et tout le monde revient à l'Oasis.",
                confirm = "ÉTEINDRE", danger = true, onConfirm = function() F.Agir(A.ACTIF, 0, function() net.WriteBool(false) end) end })
        end)
        Suite("NOMMER UN MJ", 142, "verre", function()
            Choisir("MJ du soir", nil, function(idx) F.Agir(A.MJ, 0, function() net.WriteUInt(idx, 8) end) end)
        end)
        Suite("EFFACER LA SOIRÉE", 172, "verre", function()
            UI.Confirm({ title = "Effacer la soirée", text = "Gérants, prix et meilleurs temps repartent de zéro.",
                confirm = "EFFACER", danger = true, onConfirm = function() F.Agir(A.SOIREE) end })
        end)
    end
    if P.actif and P.aSapin then
        Suite(function() return P.sapin and "ÉTEINDRE LE SAPIN" or "ILLUMINER LE SAPIN" end, 192, "or", function()
            local allume = not P.sapin
            F.Agir(A.FETE, 1, function() net.WriteBool(allume) end)
            if allume then f:Fermer() end              -- le MJ regarde aussi
        end)
    end
    if P.actif and P.aArtifice then
        Suite("FEU D'ARTIFICE", 150, "or", function()
            F.Agir(A.FETE, 2, function() net.WriteBool(true) end)
            f:Fermer()
        end)
    end
end

-- ── Réception ───────────────────────────────────────────────────────────────

net.Receive(F.NET.PANNEAU, function()
    local genre = net.ReadUInt(2)
    if genre == 0 then
        if IsValid(fenetre) and (fenetre.genre or 0) > 0 then F.FermerFenetre() end
        return
    end
    if not IsValid(fenetre) and SysTime() - fermeeA < 0.4 then return end
    if genre == 1 then
        local avant = G
        G = { rang = net.ReadUInt(4), ouvert = net.ReadBool(), prix = net.ReadUInt(13), max = net.ReadUInt(6), plafond = net.ReadUInt(6),
              caisse = net.ReadBool(), anim = net.ReadBool(), delai = net.ReadUInt(6), recette = net.ReadUInt(24), gerant = net.ReadString() }
        G.id = F.ORDRE[G.rang]
        G.dedans, G.file = LirePersonnes(), LirePersonnes()
        if IsValid(fenetre) and fenetre.genre == 1 and avant and avant.rang == G.rang then
            fenetre.L1:Refaire()
            fenetre.L2:Refaire()
        else
            OuvrirGerant()
        end
        return
    end
    P = { actif = net.ReadBool(), stands = {} }
    for i = 1, net.ReadUInt(4) do
        local s = { rang = net.ReadUInt(4), ouvert = net.ReadBool(), prix = net.ReadUInt(13), max = net.ReadUInt(6), nb = net.ReadUInt(6),
                    file = net.ReadUInt(6), caisse = net.ReadBool(), anim = net.ReadBool(), gerant = net.ReadString() }
        s.nom = F.DEF[F.ORDRE[s.rang]].nom
        s.places = s.nb .. " / " .. s.max .. (s.file > 0 and ("  +" .. s.file) or "")
        s.prixTxt = s.prix > 0 and (F.Ryos(s.prix) .. " ryos") or "Gratuit"
        P.stands[i] = s
    end
    P.mjs = LirePersonnes()
    P.sapin, P.aSapin, P.aArtifice = net.ReadBool(), net.ReadBool(), net.ReadBool()
    if IsValid(fenetre) and fenetre.genre == 3 then return end              -- il choisit un joueur : on ne le coupe pas
    if IsValid(fenetre) and fenetre.genre == 2 and fenetre.nb == #P.stands and fenetre.actif == P.actif then return end
    OuvrirMJ()
    if IsValid(fenetre) then fenetre.actif = P.actif end
end)

